class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.publishedAt,
  });

  final int id;
  final String title;
  final String category;
  final String summary;
  final DateTime publishedAt;
}
