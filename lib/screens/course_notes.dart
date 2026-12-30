import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/providers/providers.dart';
import 'package:course_notes/screens/add_note.dart';
import 'package:course_notes/widgets/course_info.dart';
import 'package:course_notes/widgets/note_card.dart';
import 'package:course_notes/widgets/note_filter_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CourseDetailsPage extends StatefulWidget {
  final Course course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  String _searchText = '';
  String _filter = 'All';
  bool _bookmarkedOnly = false;

  Future<Note?> _openForm([Note? note]) {
    return Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (_) => AddNotePage(
          existingNote: note,
          color: widget.course.backgroundColor,
        ),
      ),
    );
  }

  Future<void> _addNote() async {
    final model = context.read<CourseNotesModel>();
    final note = await _openForm();
    if (note != null) {
      await model.addNote(widget.course, note);
    }
  }

  Future<void> _editNote(Note note) async {
    final model = context.read<CourseNotesModel>();
    final updated = await _openForm(note);
    if (updated != null) {
      await model.updateNote(widget.course, note, updated);
    }
  }

  bool _matches(Note note) {
    final search = _searchText.trim().toLowerCase();
    final matchesSearch =
    note.title.toLowerCase().contains(search) ||
    note.content.toLowerCase().contains(search);

    final matchesType = _filter == 'All' || note.type == _filter;
    final matchesBookmark = !_bookmarkedOnly || note.isBookmarked;

    return matchesSearch && matchesType && matchesBookmark;
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final model = context.watch<CourseNotesModel>();
    final notes = course.notes.where(_matches).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(course.name),
        backgroundColor: course.backgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CourseInfo(course: course),
          NoteFilterBar(
            filter: _filter,
            bookmarkedOnly: _bookmarkedOnly,
            onSearchChanged: (value) => setState(() => _searchText = value),
            onFilterChanged: (value) => setState(() => _filter = value),
            onBookmarkedChanged: (value) =>
                setState(() => _bookmarkedOnly = value),
          ),
          if (notes.isEmpty)
            const Center(child: Text('No notes to show.'))
          else
            for (final note in notes)
              NoteCard(
                key: ValueKey(note.id),
                note: note,
                imageUrl: note.imagePath == null
    ? null
    : model.imageUrl(note.imagePath!),
                onBookmark: () => model.toggleBookmark(course, note),
                onEdit: () => _editNote(note),
                onDelete: () => model.removeNote(course, note),
              ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: course.backgroundColor,
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
