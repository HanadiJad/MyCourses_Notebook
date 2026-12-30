import 'package:flutter/material.dart';

class NoteFilterBar extends StatelessWidget {
  static const _filters = [
    'All',
    'Lecture note',
    'Important date',
    'Announcement',
    'Resource',
    'General note',
  ];

  final String filter;
  final bool bookmarkedOnly;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<bool> onBookmarkedChanged;

  const NoteFilterBar({
    super.key,
    required this.filter,
    required this.bookmarkedOnly,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onBookmarkedChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Search notes',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: onSearchChanged,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Filter',
              icon: Badge(
                isLabelVisible: filter != 'All' || bookmarkedOnly,
                child: const Icon(Icons.filter_list),
              ),
              onSelected: (value) {
                if (value == 'Bookmarked') {
                  onBookmarkedChanged(!bookmarkedOnly);
                } else {
                  onFilterChanged(value);
                }
              },
              itemBuilder: (context) => [
                for (final item in _filters)
                  CheckedPopupMenuItem(
                    value: item,
                    checked: filter == item,
                    child: Text(item == 'All' ? 'All types' : item),
                  ),
                const PopupMenuDivider(),
                CheckedPopupMenuItem(
                  value: 'Bookmarked',
                  checked: bookmarkedOnly,
                  child: const Text('Bookmarked only'),
                ),
              ],
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            if (filter != 'All')
              InputChip(
                label: Text(filter),
                onDeleted: () => onFilterChanged('All'),
              ),
            if (bookmarkedOnly)
              InputChip(
                label: const Text('Bookmarked'),
                onDeleted: () => onBookmarkedChanged(false),
              ),
          ],
        ),
      ],
    );
  }
}