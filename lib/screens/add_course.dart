import 'package:course_notes/models/course_model.dart';
import 'package:course_notes/widgets/color_circle.dart';
import 'package:flutter/material.dart';

class AddCoursePage extends StatefulWidget {
  final Course? existingCourse;

  const AddCoursePage({super.key, this.existingCourse});

  @override
  State<AddCoursePage> createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _code = '';
  String _instructorName = '';
  String _description = '';
  Color _color = Colors.orangeAccent;

  final List<Color> _colors = [
    Colors.pinkAccent,
    Colors.lightGreen,
    Colors.purpleAccent,
    Colors.lightBlue,
    Colors.orangeAccent,
  ];

  @override
  void initState() {
    super.initState();
    _color = widget.existingCourse?.backgroundColor ?? Colors.orangeAccent;
  }

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();

    final course = Course(
      id: widget.existingCourse?.id,
      name: _name,
      code: _code,
      instructorName: _instructorName,
      description: _description,
      backgroundColor: _color,
    );
    course.notes.addAll(widget.existingCourse?.notes ?? []);

    Navigator.pop(context, course);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingCourse != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Course' : 'Add Course')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: widget.existingCourse?.name,
                decoration: const InputDecoration(labelText: 'Course name'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a course name'
                    : null,
                onSaved: (value) => _name = value!.trim(),
              ),
              TextFormField(
                initialValue: widget.existingCourse?.code,
                decoration: const InputDecoration(labelText: 'Course code'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a course code'
                    : null,
                onSaved: (value) => _code = value!.trim(),
              ),
              TextFormField(
                initialValue: widget.existingCourse?.instructorName,
                decoration: const InputDecoration(labelText: 'Instructor name'),
                onSaved: (value) => _instructorName = value!.trim(),
              ),
              TextFormField(
                initialValue: widget.existingCourse?.description,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (value) => _description = value!.trim(),
              ),
              const SizedBox(height: 20),
              const Text('Pick a card color'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final color in _colors)
                    ColorCircle(
                      color: color,
                      isSelected: _color.toARGB32() == color.toARGB32(),
                      onTap: () => setState(() => _color = color),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isEditing ? 'Save' : 'Add Course'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}