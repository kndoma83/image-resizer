import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/block.dart';
import '../models/page_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/page_grid_background.dart';
import 'toc_screen.dart';

class DailyPageScreen extends StatefulWidget {
  final DateTime date;
  const DailyPageScreen({super.key, required this.date});

  @override
  State<DailyPageScreen> createState() => _DailyPageScreenState();
}

class _DailyPageScreenState extends State<DailyPageScreen> {
  final _db = DatabaseHelper();
  final _controller = TextEditingController();
  PageEntry? _page;
  bool _loading = true;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final page = await _db.getPageByDate(widget.date);
    final text = page?.blocks
            .where((b) => b.type == BlockType.text)
            .map((b) => b.content)
            .join('\n') ??
        '';
    _controller.text = text;
    setState(() {
      _page = page;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_dirty) return;
    final text = _controller.text;
    PageEntry page;
    if (_page == null) {
      page = await _db.upsertPage(PageEntry(
        date: widget.date,
        pageNumber: 0,
        blocks: [],
      ));
    } else {
      page = _page!;
    }
    final block = Block(
      pageId: page.id!,
      type: BlockType.text,
      content: text,
      sortOrder: 0,
    );
    await _db.replaceBlocks(page.id!, [block]);
    if (mounted) setState(() => _dirty = false);
  }

  @override
  void dispose() {
    _save();
    _controller.dispose();
    super.dispose();
  }

  String get _dateHeader {
    final d = widget.date;
    final weekday = DateFormat('EEEE').format(d).toUpperCase();
    final dateStr = DateFormat('MMMM d, yyyy').format(d).toUpperCase();
    return '$weekday  ·  $dateStr';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_book_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TocScreen()),
          ),
        ),
        title: const Text('갈  피'),
        centerTitle: true,
        actions: [
          if (_dirty)
            TextButton(
              onPressed: _save,
              child: const Text('저장',
                  style: TextStyle(color: GalpiColors.accent, fontSize: 13)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: GalpiColors.accent))
          : _buildPage(),
    );
  }

  Widget _buildPage() {
    final pageNum = _page?.pageNumber;
    return Container(
      color: GalpiColors.paper,
      child: Column(
        children: [
          // ── 헤더 ──────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: GalpiColors.gridLine, width: 1.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_dateHeader, style: GalpiTextStyles.pageDate),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: GalpiColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          // ── 본문 ──────────────────────────────
          Expanded(
            child: Stack(
              children: [
                const PageGridBackground(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    expands: true,
                    style: GalpiTextStyles.body,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '오늘의 이야기를 시작하세요...',
                      hintStyle: TextStyle(
                        color: GalpiColors.gridLine,
                        fontSize: 15,
                        height: 1.85,
                      ),
                    ),
                    onChanged: (_) => setState(() => _dirty = true),
                  ),
                ),
              ],
            ),
          ),
          // ── 푸터 (페이지 번호) ──────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: GalpiColors.gridLine, width: 1.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  pageNum != null ? '— $pageNum —' : '—',
                  style: GalpiTextStyles.pageNumber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
