// ignore_for_file: no_logic_in_create_state

import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/models/note_model.dart';
import 'package:course_notes/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddNoteScreen extends StatefulWidget {
  final CourseModel course;
  final NoteModel? existingNote;

  const AddNoteScreen({super.key, required this.course, this.existingNote});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState(course, existingNote);
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final CourseModel course;
  final NoteModel? existingNote;
  _AddNoteScreenState(this.course, this.existingNote);

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  String selectedType = "Lecture note";

  @override
  void initState() {
    super.initState();

    if (existingNote != null) {
      selectedType = existingNote!.type;
      titleController.text = existingNote!.title;
      contentController.text = existingNote!.content;
    }
  }

  Future<void> pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        contentController.text = "${date.day}/${date.month}/${date.year}";
      });
    }
  }

  Future<void> pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        contentController.text = image.path;
      });
    }
  }

  Widget buildContentInput() {
    if (selectedType == "Important date") {
      return ElevatedButton(
        onPressed: pickDate,
        child: Text(contentController.text.isEmpty ? "Select Date" : contentController.text),
      );
    } else if (selectedType == "General note") {
      return ElevatedButton(
        onPressed: pickImage,
        child: Text(contentController.text.isEmpty ? "Pick Image" : "Image Selected"),
      );
    } else if (selectedType == "Resource") {
      return CustomTextField(controller: contentController, hint: "Paste Link Here");
    } else {
      return CustomTextField(controller: contentController, hint: "Write Details Here");
    }
  }

  void saveNote() {
    if (existingNote == null) {
      course.notes.add(
        NoteModel(
          type: selectedType,
          title: titleController.text,
          content: contentController.text,
        ),
      );
    } else {
      existingNote!.type = selectedType;
      existingNote!.title = titleController.text;
      existingNote!.content = contentController.text;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add / Edit Note"),
        backgroundColor: course.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Choose Note Type:"),
            DropdownButton<String>(
              value: selectedType,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: "Lecture note", child: Text("Lecture note")),
                DropdownMenuItem(value: "Important date", child: Text("Important date")),
                DropdownMenuItem(value: "Announcement", child: Text("Announcement")),
                DropdownMenuItem(value: "Resource", child: Text("Resource")),
                DropdownMenuItem(value: "General note", child: Text("General note")),
              ],
              onChanged: (newValue) {
                setState(() {
                  selectedType = newValue!;
                  contentController.clear();
                });
              },
            ),
            SizedBox(height: 20),
            CustomTextField(controller: titleController, hint: "Enter Title"),
            SizedBox(height: 20),
            
            buildContentInput(),
            
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: saveNote,
              child: Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
