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
    if (oldNote.imagePath != null && oldNote.imagePath != saved.imagePath) {
      await _removeImage(oldNote.imagePath!);
    }
    return saved;
  }

  Future<void> deleteNote(Note note) async {
    await _supabase.from('notes').delete().eq('id', note.id!);
    if (note.imagePath != null) await _removeImage(note.imagePath!);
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
    createdAt: DateTime.parse(row['created_at']).toLocal(),
    eventDate: row['event_date'] == null
        ? null
        : DateTime.parse(row['event_date']),
    imagePath: row['image_path'],
  );

  Future<Map<String, dynamic>> _toRow(Note note) async => {
    'type': note.type,
    'title': note.title,
    'content': note.content,
    'category': note.category,
    'is_bookmarked': note.isBookmarked,
    'event_date': note.eventDate?.toIso8601String().split('T').first,
    'image_path': await _imageToSave(note.imagePath),
  };

  Future<String?> _imageToSave(String? image) async {
    if (image == null) return null;
    final userId = _supabase.auth.currentUser!.id;
    if (image.startsWith('$userId/')) return image; // already uploaded

    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await _supabase.storage
        .from('note-images')
        .uploadBinary(
          path,
          await XFile(image).readAsBytes(),
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return path;
  }

  Future<void> _removeImage(String path) async {
    await _supabase.storage.from('note-images').remove([path]);
  }
}