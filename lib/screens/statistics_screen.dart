import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../models/quiz_model.dart';
import '../models/user_model.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  // ฟังก์ชันดึงรายละเอียดผลสอบพร้อม User และ Quiz
  Future<Map<String, dynamic>> getResultDetails(DocumentSnapshot d) async {
    final data = d.data() as Map<String, dynamic>;
    final uid = data['userId'] ?? '';
    final qid = data['quizId'] ?? '';

    // ดึงข้อมูลจาก FirestoreService
    final AppUser? user = await FirestoreService.getUserById(uid);
    final Quiz? quiz = await FirestoreService.getQuizById(qid);

    final userName = user?.fullname ?? uid;
    final quizTitle = quiz?.title ?? qid;

    // แปลง Timestamp
    DateTime? ts;
    if (data['created_at'] is Timestamp) {
      ts = (data['created_at'] as Timestamp).toDate();
    }

    // อัปโหลดข้อมูลลง collection 'statistics'
    await FirebaseFirestore.instance
        .collection('statistics')
        .doc(d.id)
        .set({
      'user': userName,
      'quiz': quizTitle,
      'score': data['score'] ?? 0,
      'total': data['total'] ?? 0,
      'created_at': ts ?? FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return {
      'user': userName,
      'quiz': quizTitle,
      'score': data['score'] ?? 0,
      'total': data['total'] ?? 0,
      'ts': ts,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('results')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No results yet'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, idx) {
              return FutureBuilder<Map<String, dynamic>>(
                future: getResultDetails(docs[idx]),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const ListTile(title: Text('Loading...'));
                  final d = snapshot.data!;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text('User: ${d['user']}  •  Quiz: ${d['quiz']}'),
                      subtitle: Text('Score: ${d['score']}/${d['total']}\n'
                          '${d['ts'] != null ? d['ts'].toString() : ''}'),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}