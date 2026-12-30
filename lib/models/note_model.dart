class Note {
  final String? id;
  final String type;
  final String title;
  final String content;
  final String category;
  final bool isBookmarked;
  final DateTime? createdAt;
  final DateTime? eventDate;
  final String? imagePath;

  const Note({
    this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.category,
    this.isBookmarked = false,
    this.createdAt,
    this.eventDate,
    this.imagePath,
  });
}

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';