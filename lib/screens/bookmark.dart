import 'package:course_notes/providers/providers.dart';
import 'package:course_notes/screens/course_notes.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: Consumer<CourseNotesModel>(
        builder: (context, model, child) {
          final items = model.bookmarks;
          if (items.isEmpty) {
            return const _EmptyBookmarks();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final (course, note) = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: course.backgroundColor,
                    child: const Icon(Icons.bookmark, color: Colors.white),
                  ),
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${course.name}  •  ${note.type}'),
                  trailing: IconButton(
                    tooltip: 'Remove bookmark',
                    icon: const Icon(Icons.bookmark, color: Colors.amber),
                    onPressed: () => model.toggleBookmark(course, note),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseDetailsPage(course: course),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bookmark_border, size: 72, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            'No bookmarks yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[700]),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the bookmark icon on any entry to save it here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}