class Question {
  String question;
  List<String> options;
  int answerIndex; // index ของตัวเลือกที่ถูกต้อง (0..)

  Question({
    required this.question,
    required this.options,
    required this.answerIndex,
  });

  Map<String, dynamic> toMap() => {
        'question': question,
        'options': options,
        'answerIndex': answerIndex,
      };

  static Question fromMap(Map<String, dynamic> m) => Question(
        question: m['question'] ?? '',
        options: List<String>.from(m['options'] ?? []),
        answerIndex: m['answerIndex'] ?? 0,
      );
}

class Quiz {
  String id;
  String title;
  String description;
  List<Question> questions;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'questions': questions.map((q) => q.toMap()).toList(),
      };

  static Quiz fromMap(String id, Map<String, dynamic> m) => Quiz(
        id: id,
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        questions: ((m['questions'] ?? []) as List)
            .map((e) => Question.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );
}