import 'package:course_notes/models/course_model.dart';
import 'package:flutter/material.dart';

class CourseInfo extends StatelessWidget {
  final Course course;

  const CourseInfo({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Course Code: ${course.code}'),
        Text('Instructor: ${course.instructorName}'),
        Text('Description: ${course.description}'),
        const Divider(height: 30),
      ],
    );
  }
}