import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import 'result_screen.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class QuizPlay extends StatefulWidget {
  final Quiz quiz;
  const QuizPlay({super.key, required this.quiz});

  @override
  State<QuizPlay> createState() => _QuizPlayState();
}

class _QuizPlayState extends State<QuizPlay> {
  int index = 0;
  late List<int?> answers;

  @override
  void initState() {
    super.initState();
    answers = List<int?>.filled(widget.quiz.questions.length, null);
  }

  void _nextOrSubmit() async {
    if (index < widget.quiz.questions.length - 1) {
      setState(() => index++);
      return;
    }
    // คำนวณคะแนน
    int score = 0;
    for (int i = 0; i < widget.quiz.questions.length; i++) {
      if (answers[i] != null && answers[i] == widget.quiz.questions[i].answerIndex) score++;
    }
    // บันทึกผล (ถ้ามีผู้ใช้ login)
    final user = AuthService.currentUser;
    if (user != null) {
      await FirestoreService.addResult(user.id, widget.quiz.id, score, widget.quiz.questions.length);
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResultScreen(score: score, total: widget.quiz.questions.length)));
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quiz.questions[index];
    return Scaffold(
      appBar: AppBar(title: Text('Quiz ${index + 1}/${widget.quiz.questions.length}')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...List.generate(q.options.length, (i) {
              final selected = answers[index] == i;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(q.options[i]),
                  tileColor: selected ? Colors.lightBlueAccent.withOpacity(0.3) : null,
                  onTap: () {
                    setState(() {
                      answers[index] = i;
                    });
                  },
                ),
              );
            }),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: answers[index] == null ? null : _nextOrSubmit,
                child: Text(index < widget.quiz.questions.length - 1 ? 'Next' : 'Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}