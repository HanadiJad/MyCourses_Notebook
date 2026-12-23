import 'package:course_notes/models/note_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NoteService {
  final _supabase = Supabase.instance.client;
  final Map<String, Future<String>> _imageUrls = {};

  Future<List<Note>> fetchNotes(String courseId) async {
    final rows = await _supabase
        .from('notes')
        .select()
        .eq('course_id', courseId)
        .order('created_at', ascending: true);
    return rows.map(_fromRow).toList();
  }

  Future<Note> addNote(String courseId, Note note) async {
    final row = await _supabase
        .from('notes')
        .insert({...await _toRow(note), 'course_id': courseId})
        .select()
        .single();
    return _fromRow(row);
  }

  Future<Note> updateNote(Note oldNote, Note newNote) async {
    final row = await _supabase
        .from('notes')
        .update(await _toRow(newNote))
        .eq('id', newNote.id!)
        .select()
        .single();
    final saved = _fromRow(row);
    if (oldNote.type == 'General note' && oldNote.content != saved.content) {
      await _removeImage(oldNote.content);
    }
    return saved;
  }

  Future<void> deleteNote(Note note) async {
    await _supabase.from('notes').delete().eq('id', note.id!);
    if (note.type == 'General note') await _removeImage(note.content);
  }

  Future<String> imageUrl(String path) => _imageUrls.putIfAbsent(
    path,
    () => _supabase.storage.from('note-images').createSignedUrl(path, 3600),
  );

  Note _fromRow(Map<String, dynamic> row) => Note(
    id: row['id'],
    type: row['type'],
    title: row['title'],
    content: row['content'],
    category: row['category'],
    isBookmarked: row['is_bookmarked'],
  );

  Future<Map<String, dynamic>> _toRow(Note note) async => {
    'type': note.type,
    'title': note.title,
    'content': await _contentToSave(note),
    'category': note.category,
    'is_bookmarked': note.isBookmarked,
  };

  Future<String> _contentToSave(Note note) async {
    if (note.type != 'General note') return note.content;
    final userId = _supabase.auth.currentUser!.id;
    if (note.content.startsWith('$userId/')) return note.content;

    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await _supabase.storage
        .from('note-images')
        .uploadBinary(
          path,
          await XFile(note.content).readAsBytes(),
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return path;
  }

  Future<void> _removeImage(String path) async {
    await _supabase.storage.from('note-images').remove([path]);
  }
}