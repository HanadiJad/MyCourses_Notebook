import 'package:course_notes/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:course_notes/providers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://fesluulfoseipjeseezg.supabase.co",
    publishableKey: "sb_publishable_kVE4sX_1Buv2DuvLw4Fshw_5StdoiVX",
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CourseNotesModel(),
      child: MaterialApp(
        home: const LoginPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
