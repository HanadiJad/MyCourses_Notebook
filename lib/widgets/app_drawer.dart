import 'package:course_notes/screens/bookmark.dart';
import 'package:course_notes/screens/home.dart';
import 'package:course_notes/screens/important_dates_screen.dart';
import 'package:course_notes/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
            onTap: ()  {
              Navigator.pop(context);
              Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CoursesPage()),
            );
            }
            
          ),
          ListTile(
            title: const Text('Bookmarks'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookmarksScreen(),
              ),
            );
            }
          ),
          ListTile(
            title: const Text('Important Dates'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ImportantDatesScreen()),
            );
            }
          ),
          ListTile(
  title: const Text('Logout'),
  onTap: () async {
    final navigator = Navigator.of(context);
    await Supabase.instance.client.auth.signOut();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  },
),
        ],
      ),
    );
  }
}
