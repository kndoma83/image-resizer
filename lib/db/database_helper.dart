import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/page_entry.dart';
import '../models/block.dart';
import '../models/book_meta.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'galpi.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT UNIQUE NOT NULL,
        page_number INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE blocks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        page_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        content TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        FOREIGN KEY (page_id) REFERENCES pages(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE book_meta (
        year INTEGER PRIMARY KEY,
        author_name TEXT NOT NULL,
        total_pages INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ── Pages ──────────────────────────────────────────────

  Future<PageEntry?> getPageByDate(DateTime date) async {
    final d = await db;
    final dateStr = date.toIso8601String().substring(0, 10);
    final rows = await d.query('pages', where: 'date = ?', whereArgs: [dateStr]);
    if (rows.isEmpty) return null;
    final blocks = await getBlocksByPageId(rows.first['id'] as int);
    return PageEntry.fromMap(rows.first, blocks: blocks);
  }

  Future<List<PageEntry>> getAllPages() async {
    final d = await db;
    final rows = await d.query('pages', orderBy: 'page_number ASC');
    final pages = <PageEntry>[];
    for (final row in rows) {
      final blocks = await getBlocksByPageId(row['id'] as int);
      pages.add(PageEntry.fromMap(row, blocks: blocks));
    }
    return pages;
  }

  Future<PageEntry> upsertPage(PageEntry page) async {
    final d = await db;
    final dateStr = page.date.toIso8601String().substring(0, 10);
    final existing = await d.query('pages', where: 'date = ?', whereArgs: [dateStr]);
    int id;
    if (existing.isEmpty) {
      final count = Sqflite.firstIntValue(
            await d.rawQuery('SELECT COUNT(*) FROM pages'),
          ) ??
          0;
      id = await d.insert('pages', {
        'date': dateStr,
        'page_number': count + 1,
      });
      await _updateTotalPages(d, page.date.year);
    } else {
      id = existing.first['id'] as int;
    }
    return PageEntry.fromMap(
      {'id': id, 'date': dateStr, 'page_number': page.pageNumber == 0 ? (existing.isEmpty ? 1 : existing.first['page_number']) : page.pageNumber},
      blocks: page.blocks,
    );
  }

  // ── Blocks ─────────────────────────────────────────────

  Future<List<Block>> getBlocksByPageId(int pageId) async {
    final d = await db;
    final rows = await d.query('blocks',
        where: 'page_id = ?', whereArgs: [pageId], orderBy: 'sort_order ASC');
    return rows.map(Block.fromMap).toList();
  }

  Future<Block> insertBlock(Block block) async {
    final d = await db;
    final id = await d.insert('blocks', block.toMap());
    return block.copyWith(id: id);
  }

  Future<void> updateBlock(Block block) async {
    final d = await db;
    await d.update('blocks', block.toMap(), where: 'id = ?', whereArgs: [block.id]);
  }

  Future<void> deleteBlock(int id) async {
    final d = await db;
    await d.delete('blocks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> replaceBlocks(int pageId, List<Block> blocks) async {
    final d = await db;
    await d.delete('blocks', where: 'page_id = ?', whereArgs: [pageId]);
    for (final b in blocks) {
      await d.insert('blocks', {...b.toMap(), 'page_id': pageId});
    }
  }

  // ── BookMeta ───────────────────────────────────────────

  Future<BookMeta> getOrCreateMeta(int year, String authorName) async {
    final d = await db;
    final rows = await d.query('book_meta', where: 'year = ?', whereArgs: [year]);
    if (rows.isNotEmpty) return BookMeta.fromMap(rows.first);
    final count = Sqflite.firstIntValue(
          await d.rawQuery('SELECT COUNT(*) FROM pages WHERE date LIKE ?', ['$year%']),
        ) ??
        0;
    final meta = BookMeta(year: year, authorName: authorName, totalPages: count);
    await d.insert('book_meta', meta.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    return meta;
  }

  Future<void> _updateTotalPages(Database d, int year) async {
    final count = Sqflite.firstIntValue(
          await d.rawQuery('SELECT COUNT(*) FROM pages WHERE date LIKE ?', ['$year%']),
        ) ??
        0;
    await d.rawUpdate(
        'UPDATE book_meta SET total_pages = ? WHERE year = ?', [count, year]);
  }
}
