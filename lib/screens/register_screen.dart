import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtl = TextEditingController();
  final _emailCtl = TextEditingController();
  final _nameCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _creating = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _creating = true);
    final u = AppUser(id: '', username: _userCtl.text.trim(), email: _emailCtl.text.trim(), fullname: _nameCtl.text.trim(), password: _passCtl.text.trim(), role: 'user');
    await FirestoreService.createUser(u);
    setState(() => _creating = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _userCtl,
                decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                validator: RequiredValidator(errorText: 'กรุณากรอกชื่อผู้ใช้'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailCtl,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                validator: MultiValidator([RequiredValidator(errorText: 'กรอกอีเมล์'), EmailValidator(errorText: 'รูปแบบอีเมล์ผิด')]),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameCtl,
                decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder()),
                validator: RequiredValidator(errorText: 'กรอกชื่อ'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passCtl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                validator: MinLengthValidator(4, errorText: 'รหัสต้อง 4 ตัวขึ้นไป'),
              ),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _creating ? null : _submit, child: _creating ? const CircularProgressIndicator(color: Colors.white) : const Text('Create'))),
            ],
          ),
        ),
      ),
    );
  }
}