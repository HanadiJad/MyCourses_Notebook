// ignore_for_file: no_logic_in_create_state
import 'dart:io';

import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/screens/add_note.dart';
import 'package:flutter/material.dart';

class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState(course);
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  final CourseModel course;
  _CourseDetailsScreenState(this.course);
  

  void changeBookMark(int index){
    setState(() {
     course.notes[index].isBookmarked = !course.notes[index].isBookmarked;
    });
  }

  void removeNote(int index) {
    setState(() {
      course.notes.removeAt(index);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(course.courseName),
        backgroundColor: course.backgroundColor,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: course.backgroundColor,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddNoteScreen(course: course),
            ),
          );
          setState(() {});
        },
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Course Code: ${course.courseCode}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Instructor: ${course.instructorName}",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 15),
            const Text(
              "Description:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(course.description, style: const TextStyle(fontSize: 16)),
            const Divider(height: 30),
            const Text(
              "My Notes:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: course.notes.isEmpty
                  ? Center(child: Text("No notes yet."))
                  : ListView.builder(
                      itemCount: course.notes.length,
                      itemBuilder: (context, index) {
                      final note = course.notes[index];

                        return Card(
                          margin: EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(
                              "${note.title} (${note.type})",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: note.type == "General note"
                                ? Image.file(
                                    File(note.content),
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                : note.type == "Resource"
                                ? Text(
                                    note.content,
                                    style: TextStyle(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                    ),
                                  )
                                : Text(note.content),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    note.isBookmarked
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () {
                                    return changeBookMark(index);
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddNoteScreen(
                                          course: course,
                                          existingNote: note,
                                        ),),);
                                    setState(() {});
                                  },),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    removeNote(index);
                                  },),
                              ],),
                          ),
                        );
                      },),
            ),
          ],
        ),
      ),
    );
  }
}
