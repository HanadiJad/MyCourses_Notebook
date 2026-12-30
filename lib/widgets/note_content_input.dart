import 'package:course_notes/models/note_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class NoteContentInput extends StatelessWidget {
  final String type;
  final TextEditingController controller;
  final DateTime? eventDate;
  final String? imagePath;
  final ValueChanged<DateTime?> onDateChanged;
  final ValueChanged<String?> onImageChanged;

  const NoteContentInput({
    super.key,
    required this.type,
    required this.controller,
    required this.eventDate,
    required this.imagePath,
    required this.onDateChanged,
    required this.onImageChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: eventDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030, 12, 31),
    );
    if (context.mounted && date != null) onDateChanged(date);
  }

  Future<void> _pickImage(BuildContext context) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (context.mounted && image != null) onImageChanged(image.path);
  }

@override
Widget build(BuildContext context) {
  final isDate = type == 'Important date';
  final isResource = type == 'Resource';
  final showDate = isDate || type == 'Announcement';
  final textOptional = isDate || (!isResource && imagePath != null);

  final label = switch (type) {
    'Important date' => 'Details (optional)',
    'Announcement' => 'Message',
    'Resource' => 'Link',
    _ => 'Content',
  };

  return Column(
    children: [
      if (showDate) ...[
        OutlinedButton.icon(
          onPressed: () => _pickDate(context),
          icon: const Icon(Icons.event),
          label: Text(
            eventDate != null
                ? formatDate(eventDate!)
                : isDate
                ? 'Select date'
                : 'Add date (optional)',
          ),
        ),
        if (!isDate && eventDate != null)
          TextButton(
            onPressed: () => onDateChanged(null),
            child: const Text('Remove date'),
          ),
      ],
      TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: isResource ? TextInputType.url : TextInputType.multiline,
        maxLines: isResource ? 1 : 5,
        validator: (value) =>
            !textOptional && (value == null || value.trim().isEmpty)
            ? 'Enter the ${label.toLowerCase()}'
            : null,
      ),
      if (!isDate) ...[
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _pickImage(context),
          icon: const Icon(Icons.image),
          label: Text(
            imagePath == null ? 'Add image (optional)' : 'Change image',
          ),
        ),
        if (imagePath != null)
          TextButton(
            onPressed: () => onImageChanged(null),
            child: const Text('Remove image'),
          ),
      ],
    ],
  );
}
}