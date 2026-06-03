enum BlockType { text, photo }

class Block {
  final int? id;
  final int pageId;
  final BlockType type;
  final String content; // text: 내용, photo: 파일 경로
  final int sortOrder;

  const Block({
    this.id,
    required this.pageId,
    required this.type,
    required this.content,
    required this.sortOrder,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'page_id': pageId,
        'type': type.name,
        'content': content,
        'sort_order': sortOrder,
      };

  factory Block.fromMap(Map<String, dynamic> m) => Block(
        id: m['id'] as int?,
        pageId: m['page_id'] as int,
        type: BlockType.values.byName(m['type'] as String),
        content: m['content'] as String,
        sortOrder: m['sort_order'] as int,
      );

  Block copyWith({int? id, String? content, int? sortOrder}) => Block(
        id: id ?? this.id,
        pageId: pageId,
        type: type,
        content: content ?? this.content,
        sortOrder: sortOrder ?? this.sortOrder,
      );
}
