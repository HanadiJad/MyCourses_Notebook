import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/screens/home.dart';
import 'package:course_notes/widgets/color_circle.dart';
import 'package:course_notes/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final instructorController = TextEditingController();
  final descriptionController = TextEditingController();

  Color selectedColor = Colors.orangeAccent;

  final List<Color> colors = [
    Colors.pinkAccent,
    Colors.lightGreen,
    Colors.purpleAccent,
    Colors.lightBlue,
    Colors.orangeAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Course"), backgroundColor: Colors.grey),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    controller: nameController,
                    hint: "Course Name",
                  ),
                  CustomTextField(
                    controller: codeController,
                    hint: "Course Code",
                  ),
                  CustomTextField(
                    controller: instructorController,
                    hint: "Instructor Name",
                  ),
                  CustomTextField(
                    controller: descriptionController,
                    hint: "Description",
                  ),
                  SizedBox(height: 10),
                  Text("Pick a Card Color (Optional):"),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (Color color in colors)
                        ColorCircle(
                          color: color,
                          isSelected: selectedColor == color,
                          onTap: () {
                            setState(() {
                              selectedColor = color;
                            });
                          },
                        ),
                    ],
                  ),

                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      courses.add(
                        CourseModel(
                          courseName: nameController.text,
                          courseCode: codeController.text,
                          instructorName: instructorController.text,
                          description: descriptionController.text,
                          backgroundColor: selectedColor,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    child: Text("Done"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}