import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/services/note_service.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CourseNotesModel extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final _noteService = NoteService();

  List<Course> _courses = [];
  bool _isLoading = true;
  String? _error;

  bool get isLoading {
    return _isLoading;
  }

  String? get error => _error;

  int get numCourses {
    return _courses.length;
  }

  int get numNotes {
    int total = 0;
    for (var course in _courses) {
      total += course.notes.length;
    }
    return total;
  }

  Course getCourse(int index) {
    return _courses[index];
  }

  List<(Course, Note)> get bookmarks {
    List<(Course, Note)> items = [];
    for (var course in _courses) {
      for (var note in course.notes) {
        if (note.isBookmarked) {
          items.add((course, note));
        }
      }
    }
    return items;
  }

  List<(Course, Note)> get importantDates {
    List<(Course, Note)> items = [];
    for (var course in _courses) {
      for (var note in course.notes) {
        if (note.type == 'Important date') {
          items.add((course, note));
        }
      }
    }
    items.sort(
      (a, b) => _parseDate(a.$2.content).compareTo(_parseDate(b.$2.content)),
    );
    return items;
  }

  DateTime _parseDate(String text) {
    var parts = text.split('/');
    if (parts.length != 3) {
      return DateTime(9999);
    }
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  Future<String> imageUrl(String path) {
    return _noteService.imageUrl(path);
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('courses')
          .select()
          .order('created_at');
      final courses = response.map((json) => Course.fromJson(json)).toList();
      for (var course in courses) {
        course.notes.addAll(await _noteService.fetchNotes(course.id!));
      }
      _courses = courses;
    } catch (e) {
      _error = 'Failed to load courses. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCourse(Course course) async {
    await _supabase.from('courses').insert(course.toJson());
    await load();
  }

  Future<void> updateCourse(String id, Course course) async {
    await _supabase.from('courses').update(course.toJson()).eq('id', id);
    await load();
  }

  Future<void> removeCourse(Course course) async {
    await _supabase.from('courses').delete().eq('id', course.id!);
    await load();
  }

  Future<void> addNote(Course course, Note note) async {
    final saved = await _noteService.addNote(course.id!, note);
    course.notes.add(saved);
    notifyListeners();
  }

  Future<void> updateNote(Course course, Note oldNote, Note newNote) async {
    final saved = await _noteService.updateNote(oldNote, newNote);
    course.notes[course.notes.indexOf(oldNote)] = saved;
    notifyListeners();
  }

  Future<void> toggleBookmark(Course course, Note note) async {
    await updateNote(
      course,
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
  }

  Future<void> removeNote(Course course, Note note) async {
    await _noteService.deleteNote(note);
    course.notes.remove(note);
    notifyListeners();
  }
}
