import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/screens/add_course.dart';
import 'package:course_notes/screens/course_notes.dart';
import 'package:course_notes/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<Course> _courses = [];
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _supabase
          .from('courses')
          .select()
          .order('created_at');

      if (!mounted) return;

      final courses = response.map((json) => Course.fromJson(json)).toList();

      for (final course in courses) {
        for (final oldCourse in _courses) {
          if (oldCourse.id == course.id) {
            course.notes.addAll(oldCourse.notes);
          }
        }
      }

      setState(() => _courses = courses);
    } catch (e) {
      if (!mounted) return;

      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => CourseDetailsPage(course: course)),
    );

    if (!mounted) return;

    setState(() {});
  }

  Future<void> _addCourse() async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCoursePage()),
    );

    if (!mounted || course == null) return;

    await _saveChange(
      () => _supabase.from('courses').insert(course.toJson()),
      'Could not add course',
    );
  }

  Future<void> _editCourse(Course course) async {
    final updated = await Navigator.push<Course>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCoursePage(existingCourse: course),
      ),
    );

    if (!mounted || updated == null) return;

    await _saveChange(
      () => _supabase
          .from('courses')
          .update(updated.toJson())
          .eq('id', course.id!),
      'Could not update course',
    );
  }

  Future<void> _deleteCourse(Course course) async {
    await _saveChange(
      () => _supabase.from('courses').delete().eq('id', course.id!),
      'Could not delete course',
    );
  }

  Future<void> _saveChange(
    Future<void> Function() change,
    String errorMessage,
  ) async {
    try {
      await change();

      if (!mounted) return;

      await _loadCourses();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$errorMessage: $e')));
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Could not load courses: $_error'),
            TextButton(onPressed: _loadCourses, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_courses.isEmpty) {
      return const Center(child: Text('Tap + to add a course.'));
    }

    return ListView.builder(
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return Card(
          color: course.backgroundColor,
          child: ListTile(
            title: Text(course.name),
            subtitle: Text('${course.code} • ${course.notes.length} notes'),
            onTap: () => _openCourse(course),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editCourse(course),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteCourse(course),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalNotes = _courses.fold<int>(0, (sum, c) => sum + c.notes.length);

    return Scaffold(
      appBar: AppBar(title: Text('My Courses ($totalNotes notes)')),
      drawer: const AppDrawer(),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCourse,
        child: const Icon(Icons.add),
      ),
    );
  }
}