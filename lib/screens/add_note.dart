import 'package:course_notes/models/note_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030, 12, 31),
    );

    if (!mounted || date == null) return;

    setState(() {
      _contentController.text = '${date.day}/${date.month}/${date.year}';
    });
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (!mounted || image == null) return;

    setState(() => _contentController.text = image.path);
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

  Widget _buildContentInput() {
    if (_type == 'Important date') {
      return OutlinedButton(
        onPressed: _pickDate,
        child: Text(
          _contentController.text.isEmpty
              ? 'Select Date'
              : _contentController.text,
        ),
      );
    }

    if (_type == 'General note') {
      return OutlinedButton(
        onPressed: _pickImage,
        child: Text(
          _contentController.text.isEmpty ? 'Pick Image' : 'Image Selected',
        ),
      );
    }

    return TextFormField(
      controller: _contentController,
      decoration: InputDecoration(
        labelText: _type == 'Resource' ? 'Link' : 'Content',
      ),
      maxLines: _type == 'Resource' ? 1 : 5,
      validator: (value) => (value == null || value.trim().isEmpty)
          ? 'Enter note content'
          : null,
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
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Note type'),
                initialValue: _type,
                items: [
                  for (final type in _types)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                    _contentController.clear();
                  });
                },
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
              _buildContentInput(),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Category'),
                initialValue: _categories.contains(category) ? category : null,
                items: [
                  for (final item in _categories)
                    DropdownMenuItem(value: item, child: Text(item)),
                ],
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