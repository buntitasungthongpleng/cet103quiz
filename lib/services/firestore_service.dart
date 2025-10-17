// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/quiz_model.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  // สร้าง admin เริ่มต้น (username: admin, password: admin)
  static Future<void> ensureDefaultAdmin() async {
    final qs = await _db.collection('users').where('username', isEqualTo: 'admin').get();
    if (qs.docs.isEmpty) {
      await _db.collection('users').add({
        'username': 'admin',
        'email': 'admin@example.com',
        'fullname': 'Administrator',
        'password': 'admin',
        'role': 'admin',
      });
    }
  }

  // ล็อกอิน: ค้นหาได้ทั้ง username หรือ email
  static Future<AppUser?> signIn(String identifier, String password) async {
    // First try username
    var qs = await _db
        .collection('users')
        .where('username', isEqualTo: identifier)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (qs.docs.isNotEmpty) return AppUser.fromMap(qs.docs.first.id, qs.docs.first.data());

    // Then try email
    qs = await _db
        .collection('users')
        .where('email', isEqualTo: identifier)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (qs.docs.isNotEmpty) return AppUser.fromMap(qs.docs.first.id, qs.docs.first.data());

    return null;
  }

  static Future<AppUser?> getUserById(String id) async {
    final doc = await _db.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  static Future<void> createUser(AppUser u) async {
    await _db.collection('users').add(u.toMap());
  }

  static Future<void> updateUser(AppUser u) async {
    await _db.collection('users').doc(u.id).update(u.toMap());
  }

  // **Public functions for counts (sync and realtime)**
  static Future<int> getUserCount() async {
    final snap = await _db.collection('users').get();
    return snap.docs.length;
  }

  static Future<int> getQuizCount() async {
    final snap = await _db.collection('quizzes').get();
    return snap.docs.length;
  }

  static Stream<int> streamUserCount() {
    return _db.collection('users').snapshots().map((snap) => snap.docs.length);
  }

  static Stream<int> streamQuizCount() {
    return _db.collection('quizzes').snapshots().map((snap) => snap.docs.length);
  }

  // quizzes
  static Stream<List<Quiz>> streamQuizzes() {
    return _db.collection('quizzes').snapshots().map(
        (snap) => snap.docs.map((d) => Quiz.fromMap(d.id, d.data())).toList());
  }

  static Future<void> addQuiz(Quiz q) async {
    await _db.collection('quizzes').add(q.toMap());
  }

  static Future<void> updateQuiz(Quiz q) async {
    await _db.collection('quizzes').doc(q.id).update(q.toMap());
  }

  static Future<void> deleteQuiz(String id) async {
    await _db.collection('quizzes').doc(id).delete();
  }

  static Future<Quiz?> getQuizById(String id) async {
    final doc = await _db.collection('quizzes').doc(id).get();
    if (!doc.exists) return null;
    return Quiz.fromMap(doc.id, doc.data()!);
  }

  // บันทึกผลการสอบ (simple record for statistics)
  static Future<void> addResult(String userId, String quizId, int score, int total) async {
    await _db.collection('results').add({
      'userId': userId,
      'quizId': quizId,
      'score': score,
      'total': total,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  // อ่านผลของผู้ใช้ (สำหรับหน้า statistics)
  static Stream<QuerySnapshot> streamResults() {
    return _db.collection('results').orderBy('created_at', descending: true).snapshots();
  }
}