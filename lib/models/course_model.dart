import 'dart:ui';
import 'package:course_notes/models/note_model.dart';

class Course {
  final String? id;
  final String name;
  final String code;
  final String description;
  final String instructorName;
  final Color? backgroundColor;
  final List<Note> notes = [];

  Course({
    this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.instructorName,
    this.backgroundColor,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      instructorName: json['instructorName'] ?? '',
      backgroundColor: json['backgroundColor'] == null
          ? null
          : Color(json['backgroundColor']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'description': description,
      'instructorName': instructorName,
      'backgroundColor': backgroundColor?.toARGB32(),
    };
  }
}