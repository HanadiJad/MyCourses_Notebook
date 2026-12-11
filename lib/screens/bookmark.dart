// screens/bookmarks_screen.dart
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/screens/course_notes.dart';
import 'package:course_notes/screens/home.dart' show courses;

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final List<(CourseModel, NoteModel)> bookmarked = [];
    for (final course in courses) {
      for (final note in course.notes) {
        if (note.isBookmarked) bookmarked.add((course, note));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: bookmarked.isEmpty
          ? const _EmptyBookmarks()
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: bookmarked.length,
              itemBuilder: (context, index) {
                final (course, note) = bookmarked[index];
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
                    subtitle: Text(
                      '${course.courseName}  •  ${note.type}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove bookmark',
                      icon: const Icon(Icons.bookmark, color: Colors.amber),
                      onPressed: () {
                        setState(() => note.isBookmarked = false);
                      },
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseDetailsScreen(course: course),
                        ),
                      );
                      setState(() {});
                    },
                  ),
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
