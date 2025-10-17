import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // initialize Firebase
  runApp(const CET103QuizApp());
}

class CET103QuizApp extends StatefulWidget {
  const CET103QuizApp({super.key});

  @override
  State<CET103QuizApp> createState() => _CET103QuizAppState();
}

class _CET103QuizAppState extends State<CET103QuizApp> {
  @override
  void initState() {
    super.initState();
    // สร้าง admin อัตโนมัติหลัง widget ถูกสร้าง
    FirestoreService.ensureDefaultAdmin();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CET QUIZ 103',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}