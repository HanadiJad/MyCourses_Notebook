// ignore_for_file: no_logic_in_create_state
import 'dart:io';

import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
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

  String searchText = "";
  String selectedFilter = "All";

  void changeBookMark(int index) {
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
    List<NoteModel> displayedNotes = course.notes.where((note) {
      // Search logic
      bool matchesSearch =
          note.title.toLowerCase().contains(searchText.toLowerCase()) ||
          note.content.toLowerCase().contains(searchText.toLowerCase());

      // Filter logic
      bool matchesFilter = true;
      if (selectedFilter == "Bookmarked") {
        matchesFilter = note.isBookmarked;
      } else if (selectedFilter != "All") {
        matchesFilter = note.type == selectedFilter;
      }

      return matchesSearch && matchesFilter;
    }).toList();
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
            // NEW: Search Bar
            TextField(
              onChanged: (text) {
                setState(() {
                  searchText = text;
                });
              },
              decoration: InputDecoration(
                hintText: "Search notes...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 0,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // NEW: Filter Dropdown
            DropdownButton<String>(
              value: selectedFilter,
              isExpanded: true,
              items:
                  [
                    "All",
                    "Lecture note",
                    "Important date",
                    "Announcement",
                    "Resource",
                    "General note",
                    "Bookmarked",
                  ].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
              onChanged: (newValue) {
                setState(() {
                  selectedFilter = newValue!;
                });
              },
            ),
            const SizedBox(height: 10),

            Expanded(
              child: displayedNotes.isEmpty
                  ? Center(child: Text("No notes yet."))
                  : ListView.builder(
                      itemCount: displayedNotes.length,
                      itemBuilder: (context, index) {
                        final note = displayedNotes[index];
                        final originalIndex = course.notes.indexOf(note);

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
                                    return changeBookMark(originalIndex);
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
                                        ),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    removeNote(index);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
