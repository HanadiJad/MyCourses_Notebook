import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/providers/providers.dart';
import 'package:course_notes/screens/course_notes.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ImportantDatesScreen extends StatelessWidget {
  const ImportantDatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Important Dates'),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: Consumer<CourseNotesModel>(
        builder: (context, model, child) {
          final items = model.importantDates;
          if (items.isEmpty) {
            return const Center(child: Text('No important dates added yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final (course, note) = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: course.backgroundColor,
                    child: const Icon(Icons.event, color: Colors.white),
                  ),
                  title: Text(
                    note.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${course.name}  •  ${formatDate(note.eventDate!)}',
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseDetailsPage(course: course),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
