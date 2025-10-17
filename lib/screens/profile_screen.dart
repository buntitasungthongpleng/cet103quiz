import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AppUser user;
  final _nameCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    user = AuthService.currentUser!;
    _nameCtl.text = user.fullname;
  }

  void _save() async {
    setState(() => _saving = true);
    user.fullname = _nameCtl.text.trim();
    if (_passCtl.text.isNotEmpty) user.password = _passCtl.text.trim();
    await FirestoreService.updateUser(user);
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  void _signOut() {
    AuthService.signOut();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Username: ${user.username}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _passCtl, decoration: const InputDecoration(labelText: 'New password (leave blank to keep current)', border: OutlineInputBorder()), obscureText: true),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _saving ? null : _save, child: _saving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save')),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}