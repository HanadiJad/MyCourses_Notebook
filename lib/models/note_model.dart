class Note {
  final String? id;
  final String type;
  final String title;
  final String content;
  final String category;
  final bool isBookmarked;

  const Note({
    this.id,
    required this.type,
    required this.title,
    required this.content,
    required this.category,
    this.isBookmarked = false,
  });
}
