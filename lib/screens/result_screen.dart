import 'package:flutter/material.dart';
import 'quizzes_list.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  const ResultScreen({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Result')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text('Score', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('$score/$total', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // ถ้า login อยู่ให้กลับไปหน้า QuizzesList ไม่ก็ไปหน้า Login
                if (AuthService.currentUser != null) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const QuizzesList()));
                } else {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              },
              child: const Text('Back to Home'),
            )
          ],
        ),
      ),
    );
  }
}