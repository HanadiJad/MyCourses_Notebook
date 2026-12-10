import 'package:course_notes/models/note_model.dart';
import 'package:flutter/material.dart';

class CourseModel {
  String courseName;
  String courseCode;
  String description;
  String instructorName;
  Color backgroundColor;
  List<NoteModel> notes;

  CourseModel({
    required this.courseName,
    required this.courseCode,
    required this.description,
    required this.instructorName,
    required this.backgroundColor,
    List<NoteModel>? notes, 
  }) : notes = notes ?? [];
}
