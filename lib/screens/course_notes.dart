import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/screens/add_note.dart';
import 'package:course_notes/services/note_service.dart';
import 'package:course_notes/widgets/course_info.dart';
import 'package:course_notes/widgets/note_card.dart';
import 'package:course_notes/widgets/note_filter_bar.dart';
import 'package:flutter/material.dart';

class CourseDetailsPage extends StatefulWidget {
  final Course course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  final _noteService = NoteService();
  String _searchText = '';
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Database error: $e')));
    }
  }

  Future<void> _loadNotes() => _run(() async {
    final notes = await _noteService.fetchNotes(widget.course.id!);
    if (!mounted) return;
    setState(() {
      widget.course.notes
        ..clear()
        ..addAll(notes);
    });
  });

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
    final note = await _openForm();
    if (!mounted || note == null) return;

    await _run(() async {
      final saved = await _noteService.addNote(widget.course.id!, note);
      if (!mounted) return;
      setState(() => widget.course.notes.add(saved));
    });
  }

  Future<void> _editNote(Note note) async {
    final updated = await _openForm(note);
    if (!mounted || updated == null) return;

    await _saveNote(note, updated);
  }

  Future<void> _toggleBookmark(Note note) => _saveNote(
    note,
    Note(
      id: note.id,
      type: note.type,
      title: note.title,
      content: note.content,
      category: note.category,
      isBookmarked: !note.isBookmarked,
    ),
  );

  Future<void> _saveNote(Note oldNote, Note newNote) => _run(() async {
    final saved = await _noteService.updateNote(oldNote, newNote);
    if (!mounted) return;
    setState(() {
      final index = widget.course.notes.indexOf(oldNote);
      if (index != -1) widget.course.notes[index] = saved;
    });
  });

  Future<void> _deleteNote(Note note) => _run(() async {
    await _noteService.deleteNote(note);
    if (!mounted) return;
    setState(() => widget.course.notes.remove(note));
  });

  bool _matches(Note note) {
    final search = _searchText.toLowerCase();
    final matchesSearch =
        note.title.toLowerCase().contains(search) ||
        (note.type != 'General note' &&
            note.content.toLowerCase().contains(search));

    if (_filter == 'All') return matchesSearch;
    if (_filter == 'Bookmarked') return matchesSearch && note.isBookmarked;
    return matchesSearch && note.type == _filter;
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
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
            onSearchChanged: (value) => setState(() => _searchText = value),
            onFilterChanged: (value) => setState(() => _filter = value),
          ),
          if (notes.isEmpty)
            const Center(child: Text('No notes to show.'))
          else
            for (final note in notes)
              NoteCard(
                key: ValueKey(note.id),
                note: note,
                imageUrl: note.type == 'General note'
                    ? _noteService.imageUrl(note.content)
                    : null,
                onBookmark: () => _toggleBookmark(note),
                onEdit: () => _editNote(note),
                onDelete: () => _deleteNote(note),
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