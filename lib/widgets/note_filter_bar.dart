import 'package:flutter/material.dart';

class NoteFilterBar extends StatelessWidget {
  static const _filters = [
    'All',
    'Lecture note',
    'Important date',
    'Announcement',
    'Resource',
    'General note',
    'Bookmarked',
  ];

  final String filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterChanged;

  const NoteFilterBar({
    super.key,
    required this.filter,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'Search notes',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: onSearchChanged,
        ),
        DropdownButton<String>(
          value: filter,
          isExpanded: true,
          items: [
            for (final item in _filters)
              DropdownMenuItem(value: item, child: Text(item)),
          ],
          onChanged: (value) => onFilterChanged(value!),
        ),
      ],
    );
  }
}