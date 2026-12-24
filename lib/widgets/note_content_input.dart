import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class NoteContentInput extends StatefulWidget {
  final String type;
  final TextEditingController controller;

  const NoteContentInput({
    super.key,
    required this.type,
    required this.controller,
  });

  @override
  State<NoteContentInput> createState() => _NoteContentInputState();
}

class _NoteContentInputState extends State<NoteContentInput> {
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030, 12, 31),
    );

    if (!mounted || date == null) return;

    setState(() {
      widget.controller.text = '${date.day}/${date.month}/${date.year}';
    });
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (!mounted || image == null) return;

    setState(() => widget.controller.text = image.path);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;

    if (widget.type == 'Important date') {
      return OutlinedButton(
        onPressed: _pickDate,
        child: Text(text.isEmpty ? 'Select Date' : text),
      );
    }

    if (widget.type == 'General note') {
      return OutlinedButton(
        onPressed: _pickImage,
        child: Text(text.isEmpty ? 'Pick Image' : 'Image Selected'),
      );
    }

    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: widget.type == 'Resource' ? 'Link' : 'Content',
      ),
      maxLines: widget.type == 'Resource' ? 1 : 5,
      validator: (value) => (value == null || value.trim().isEmpty)
          ? 'Enter note content'
          : null,
    );
  }
}