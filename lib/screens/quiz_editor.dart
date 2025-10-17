import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../services/firestore_service.dart';

class QuizEditor extends StatefulWidget {
  final Quiz? quiz;
  const QuizEditor({super.key, this.quiz});

  @override
  State<QuizEditor> createState() => _QuizEditorState();
}

class _QuizEditorState extends State<QuizEditor> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  List<Question> questions = [];

  @override
  void initState() {
    super.initState();
    if (widget.quiz != null) {
      _title.text = widget.quiz!.title;
      _desc.text = widget.quiz!.description;
      questions = widget.quiz!.questions.map((q) => Question(question: q.question, options: List.from(q.options), answerIndex: q.answerIndex)).toList();
    }
  }

  void _addQuestion() {
    setState(() {
      questions.add(Question(question: 'New question', options: ['Option 1', 'Option 2', 'Option 3', 'Option 4'], answerIndex: 0));
    });
  }

  void _save() async {
    final q = Quiz(id: widget.quiz?.id ?? '', title: _title.text.trim(), description: _desc.text.trim(), questions: questions);
    if (widget.quiz == null) {
      await FirestoreService.addQuiz(q);
    } else {
      await FirestoreService.updateQuiz(q);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add / Edit Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, idx) {
                  final qq = questions[idx];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          TextField(
                            decoration: const InputDecoration(labelText: 'Question', border: OutlineInputBorder()),
                            controller: TextEditingController(text: qq.question),
                            onChanged: (v) => qq.question = v,
                          ),
                          const SizedBox(height: 6),
                          Column(
                            children: List.generate(qq.options.length, (i) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        decoration: InputDecoration(labelText: 'Option ${i + 1}', border: OutlineInputBorder()),
                                        controller: TextEditingController(text: qq.options[i]),
                                        onChanged: (v) => qq.options[i] = v,
                                      ),
                                    ),
                                    Radio<int>(
                                      value: i,
                                      groupValue: qq.answerIndex,
                                      onChanged: (val) {
                                        setState(() {
                                          qq.answerIndex = val ?? 0;
                                        });
                                      },
                                    )
                                  ],
                                ),
                              );
                            }),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () {
                                  setState(() {
                                    qq.options.add('New option');
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  setState(() {
                                    questions.removeAt(idx);
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                ElevatedButton(onPressed: _addQuestion, child: const Text('Add Question')),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _save, child: const Text('Save')),
              ],
            )
          ],
        ),
      ),
    );
  }
}