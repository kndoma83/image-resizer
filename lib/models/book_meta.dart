class BookMeta {
  final int year;
  final String authorName;
  final int totalPages;

  const BookMeta({
    required this.year,
    required this.authorName,
    required this.totalPages,
  });

  Map<String, dynamic> toMap() => {
        'year': year,
        'author_name': authorName,
        'total_pages': totalPages,
      };

  factory BookMeta.fromMap(Map<String, dynamic> m) => BookMeta(
        year: m['year'] as int,
        authorName: m['author_name'] as String,
        totalPages: m['total_pages'] as int,
      );
}
