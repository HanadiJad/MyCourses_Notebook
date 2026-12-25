import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/providers/providers.dart';
import 'package:course_notes/screens/add_course.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:course_notes/widgets/my_course_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseNotesModel>().load();
    });
  }

  Future<void> _addCourse() async {
    final model = context.read<CourseNotesModel>();
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCoursePage()),
    );
    if (course != null) {
      await model.addCourse(course);
    }
  }

  Future<void> _editCourse(Course course) async {
    final model = context.read<CourseNotesModel>();
    final updated = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => AddCoursePage(existingCourse: course)),
    );
    if (updated != null) {
      await model.updateCourse(course.id!, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Courses (${context.watch<CourseNotesModel>().numNotes} notes)',
        ),
        backgroundColor: Colors.grey,
      ),
      drawer: const AppDrawer(),
      body: Consumer<CourseNotesModel>(
        builder: (context, model, child) {
          if (model.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (model.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      model.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => model.load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (model.numCourses == 0) {
            return const Center(child: Text('Tap + to add a course.'));
          }
          return ListView.builder(
            itemCount: model.numCourses,
            itemBuilder: (context, index) {
              final course = model.getCourse(index);
              return MyCourses(
                course: course,
                onEdit: () => _editCourse(course),
                onDelete: () => model.removeCourse(course),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCourse,
        child: const Icon(Icons.add),
      ),
    );
  }
}
