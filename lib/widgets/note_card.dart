import 'package:course_notes/models/note_model.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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

  Future<void> _openLink(BuildContext context) async {
    var link = note.content.trim();
    if (!link.contains('://')) link = 'https://$link';

    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // invalid link: the message below is shown
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the link')));
    }
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note.type == 'Resource')
          InkWell(
            onTap: () => _openLink(context),
            child: Text(
              note.content,
              style: const TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
          )
        else if (note.content.isNotEmpty)
          Text(note.content),
        if (note.eventDate != null)
          Text('Date: ${formatDate(note.eventDate!)}'),
        if (note.createdAt != null)
          Text('Added: ${formatDate(note.createdAt!)}'),
        if (imageUrl != null)
          FutureBuilder<String>(
            future: imageUrl,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('Image unavailable');
              if (!snapshot.hasData) return const LinearProgressIndicator();
              return Image.network(snapshot.data!, height: 120);
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${note.title} (${note.type})'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(note.category), _buildContent(context)],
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