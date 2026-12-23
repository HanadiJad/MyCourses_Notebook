import 'package:course_notes/models/note_model.dart';
import 'package:flutter/material.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final Future<String>? imageUrl;
  final VoidCallback onBookmark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.imageUrl,
    required this.onBookmark,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildContent() {
    if (note.type == 'General note') {
      return FutureBuilder<String>(
        future: imageUrl,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Image unavailable');
          if (!snapshot.hasData) return const LinearProgressIndicator();
          return Image.network(snapshot.data!, height: 120);
        },
      );
    }

    if (note.type == 'Resource') {
      return Text(
        note.content,
        style: const TextStyle(
          color: Colors.blue,
          decoration: TextDecoration.underline,
        ),
      );
    }

    return Text(note.content);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${note.title} (${note.type})'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(note.category), _buildContent()],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                note.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.amber,
              ),
              onPressed: onBookmark,
            ),
            IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}