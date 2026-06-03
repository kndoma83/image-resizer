import 'block.dart';

class PageEntry {
  final int? id;
  final DateTime date;
  final int pageNumber; // 전체 누적 페이지 번호
  final List<Block> blocks;

  const PageEntry({
    this.id,
    required this.date,
    required this.pageNumber,
    this.blocks = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String().substring(0, 10),
        'page_number': pageNumber,
      };

  factory PageEntry.fromMap(Map<String, dynamic> m, {List<Block> blocks = const []}) =>
      PageEntry(
        id: m['id'] as int?,
        date: DateTime.parse(m['date'] as String),
        pageNumber: m['page_number'] as int,
        blocks: blocks,
      );

  PageEntry copyWith({List<Block>? blocks}) => PageEntry(
        id: id,
        date: date,
        pageNumber: pageNumber,
        blocks: blocks ?? this.blocks,
      );
}
