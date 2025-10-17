import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';
import '../screens/register_screen.dart'; // ต้องมีไฟล์นี้จริง

class AuthService {
  static AppUser? currentUser;

  // ล็อกอินคืนค่า user object
  static Future<AppUser?> signIn(String username, String password) async {
    final u = await FirestoreService.signIn(username, password);
    if (u != null) {
      currentUser = u;
      return u;
    }
    return null;
  }

  // ออกจากระบบ
  static void signOut() {
    currentUser = null;
  }

  // เช็ค role เป็น admin หรือไม่
  static bool isAdmin(AppUser? user) {
    return user != null && user.role == 'admin';
  }

  // แสดง dialog สำหรับสร้างบัญชีใหม่
  static Future<void> signUpDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => const Dialog(
        child: SizedBox(
          width: 400,
          height: 500,
          child: RegisterScreen(),
        ),
      ),
    );
  }
}