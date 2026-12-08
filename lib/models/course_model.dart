import 'package:flutter/material.dart';

class CourseModel {
  String courseName;
  String courseCode;
  String description;
  String instructorName;
  Color backgroundColor;

  CourseModel({ 
    required this.courseName, 
    required this.courseCode, 
    required this.description,
    required this.instructorName, 
    required this.backgroundColor,
  });
}