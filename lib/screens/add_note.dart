import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/widgets/note_content_input.dart';
import 'package:flutter/material.dart';

class AddNotePage extends StatefulWidget {
  final Note? existingNote;
  final Color? color;

  const AddNotePage({super.key, this.existingNote, this.color});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  String _title = '';
  String _type = 'Lecture note';
  String _category = '';

  final List<String> _types = [
    'Lecture note',
    'Important date',
    'Announcement',
    'Resource',
    'General note',
  ];

  final List<String> _categories = ['Lecture', 'Important', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _loadNote() {
    final type = widget.existingNote?.type;
    _type = _types.contains(type) ? type! : 'Lecture note';
    _contentController.text = widget.existingNote?.content ?? '';
  }

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();

    if (_contentController.text.trim().isEmpty) {
      final message = _type == 'Important date'
          ? 'Select a date'
          : 'Pick an image';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    Navigator.pop(
      context,
      Note(
        id: widget.existingNote?.id,
        type: _type,
        title: _title,
        content: _contentController.text.trim(),
        category: _category,
        isBookmarked: widget.existingNote?.isBookmarked ?? false,
      ),
    );
  }

  void _reset() {
    _formKey.currentState!.reset();
    setState(_loadNote);
  }

  DropdownButtonFormField<String> _dropdown({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    FormFieldValidator<String>? validator,
    FormFieldSetter<String>? onSaved,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      initialValue: value,
      items: [
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: onChanged,
      validator: validator,
      onSaved: onSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingNote != null;
    final category = widget.existingNote?.category;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'Add Note'),
        backgroundColor: widget.color,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _dropdown(
                label: 'Note type',
                value: _type,
                options: _types,
                onChanged: (value) => setState(() {
                  _type = value!;
                  _contentController.clear();
                }),
              ),
              TextFormField(
                initialValue: widget.existingNote?.title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a title'
                    : null,
                onSaved: (value) => _title = value!.trim(),
              ),
              const SizedBox(height: 10),
              NoteContentInput(type: _type, controller: _contentController),
              _dropdown(
                label: 'Category',
                value: _categories.contains(category) ? category : null,
                options: _categories,
                onChanged: (_) {},
                validator: (value) =>
                    value == null ? 'Select a category' : null,
                onSaved: (value) => _category = value!,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isEditing ? 'Save' : 'Add Note'),
              ),
              TextButton(onPressed: _reset, child: const Text('Reset')),
            ],
          ),
        ),
      ),
    );
  }
}