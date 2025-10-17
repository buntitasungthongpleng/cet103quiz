import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/quiz_model.dart';
import 'quiz_editor.dart';
import 'quiz_play.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class QuizzesList extends StatefulWidget {
  const QuizzesList({super.key});

  @override
  State<QuizzesList> createState() => _QuizzesListState();
}

class _QuizzesListState extends State<QuizzesList> {
  String _query = '';

  void _signOut() {
    AuthService.signOut();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.currentUser?.role == 'admin';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search quizzes',
                  border: OutlineInputBorder()),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Quiz>>(
              stream: FirestoreService.streamQuizzes(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                var quizzes = snap.data!;
                if (_query.isNotEmpty) {
                  quizzes = quizzes
                      .where((q) =>
                          q.title.toLowerCase().contains(_query) ||
                          q.description.toLowerCase().contains(_query))
                      .toList();
                }
                if (quizzes.isEmpty) return const Center(child: Text('No quizzes found'));
                return ListView.builder(
                  itemCount: quizzes.length,
                  itemBuilder: (context, idx) {
                    final q = quizzes[idx];
                    return Card(
                      child: ListTile(
                        title: Text(q.title),
                        subtitle: Text('${q.questions.length} questions'),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => QuizPlay(quiz: q))),
                        trailing: isAdmin
                            ? PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => QuizEditor(quiz: q)));
                                  } else if (v == 'delete') {
                                    await FirestoreService.deleteQuiz(q.id);
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const QuizEditor())),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}