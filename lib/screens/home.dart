import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/screens/add_course.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:course_notes/widgets/my_course_widget.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  void removeCourse(CourseModel course) {
    setState(() {
      courses.remove(course);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Courses",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddCourseScreen()),
                );

                setState(() {});
              },
              child: Icon(Icons.add),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: courses.length,
              itemBuilder: (BuildContext context, int index) {
                return MyCourses(
                  course: courses[index],
                  onDelete: () => removeCourse(courses[index]),
                  onEdit: () => setState(() {}), // Just refresh
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

List<CourseModel> courses = [
  CourseModel(
    courseName: 'Mobile Development',
    courseCode: 'MD',
    description: 'this is a description for Mobile Development',
    instructorName: 'Dr. sami',
    backgroundColor: Colors.pinkAccent,
  ),
  CourseModel(
    courseName: 'Web Development',
    courseCode: 'WD',
    description: 'this is a description for Web Development',
    instructorName: 'Dr. Rami',
    backgroundColor: Colors.lightGreen,
  ),
  CourseModel(
    courseName: 'Data Structure',
    courseCode: 'DS',
    description: 'this is a description for Data Structure',
    instructorName: 'Dr.Naheel',
    backgroundColor: Colors.purpleAccent,
  ),
  CourseModel(
    courseName: 'Object Oriented Programming',
    courseCode: 'OOP',
    description: 'this is a description for Object Oriented Programming',
    instructorName: 'Dr.Hanadi',
    backgroundColor: Colors.lightBlue,
  ),
];
