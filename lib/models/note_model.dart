class NoteModel {
  String type;
  String title;
  String content;
  bool isBookmarked;

  NoteModel({
    required this.type,
    required this.title,
    required this.content,
    this.isBookmarked = false,
  });
}
