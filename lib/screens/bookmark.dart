import 'package:course_notes/screens/course_notes.dart';
import 'package:course_notes/screens/home.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final _supabase = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _bookmarks = _fetchBookmarks();

  Future<List<Map<String, dynamic>>> _fetchBookmarks() async {
    return await _supabase
        .from('notes')
        .select('id, title, type, course_id')
        .eq('is_bookmarked', true)
        .order('created_at', ascending: true);
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _bookmarks = _fetchBookmarks();
    });
  }

  Future<void> _removeBookmark(String noteId) async {
    try {
      await _supabase
          .from('notes')
          .update({'is_bookmarked': false})
          .eq('id', noteId);
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Database error: $e')));
    }
  }

  Widget _buildBookmark(Map<String, dynamic> note) {
    final matches = courses.where((c) => c.id == note['course_id']);
    if (matches.isEmpty) return const SizedBox.shrink();
    final course = matches.first;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: course.backgroundColor,
          child: const Icon(Icons.bookmark, color: Colors.white),
        ),
        title: Text(
          note['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${course.name}  •  ${note['type']}'),
        trailing: IconButton(
          tooltip: 'Remove bookmark',
          icon: const Icon(Icons.bookmark, color: Colors.amber),
          onPressed: () => _removeBookmark(note['id']),
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailsPage(course: course),
            ),
          );
          _reload();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder(
        future: _bookmarks,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Database error: ${snapshot.error}'));
          }
          final notes = snapshot.data!;
          if (notes.isEmpty) return const _EmptyBookmarks();
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final note in notes) _buildBookmark(note)],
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