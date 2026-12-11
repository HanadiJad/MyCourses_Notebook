import 'package:course_notes/screens/bookmark.dart';
import 'package:course_notes/screens/home.dart';
import 'package:course_notes/screens/important_dates_screen.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              'My Courses',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            title: const Text('My Courses'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Home()),
            ),
          ),
          ListTile(
            title: const Text('Bookmarks'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookmarksScreen(),
              ), //still not exist
            ),
          ),
          ListTile(
            title: const Text('Important Dates'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ImportantDatesScreen()),
            ),
          ),
          // logout ???
        ],
      ),
    );
  }
}
