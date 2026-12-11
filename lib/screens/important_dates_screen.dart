import 'package:flutter/material.dart';
import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/screens/home.dart' show courses;
import 'package:course_notes/screens/course_notes.dart';

class ImportantDatesScreen extends StatelessWidget {
  const ImportantDatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // all important dates across all courses
    final List<(CourseModel, NoteModel)> importantDates = [];
    for (final course in courses) {
      for (final note in course.notes) {
        if (note.type == "Important date") {
          importantDates.add((course, note));
        }
      }
    }

    // Sort them chronologically (assuming the content is "DD/MM/YYYY")
    importantDates.sort((a, b) {
      try {
        final partsA = a.$2.content.split('/');
        final dateA = DateTime(
          int.parse(partsA[2]),
          int.parse(partsA[1]),
          int.parse(partsA[0]),
        );

        final partsB = b.$2.content.split('/');
        final dateB = DateTime(
          int.parse(partsB[2]),
          int.parse(partsB[1]),
          int.parse(partsB[0]),
        );

        return dateA.compareTo(dateB);
      } catch (e) {
        return 0;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Important Dates'),
        backgroundColor: Colors.grey,
      ),
      body: importantDates.isEmpty
          ? const Center(child: Text("No important dates added yet."))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: importantDates.length,
              itemBuilder: (context, index) {
                final course = importantDates[index].$1;
                final note = importantDates[index].$2;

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
                      '${course.courseName}  •  ${note.content}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseDetailsScreen(course: course),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
