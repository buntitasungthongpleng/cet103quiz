class AppUser {
  String id;
  String username; // เช่น admin
  String email;
  String fullname;
  String password; // NOTE: ตัวอย่างโค้ดนี้เก็บรหัสแบบ plain text เพื่อการเรียนรู้เท่านั้น
  String role; // 'admin' หรือ 'user'

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.fullname,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'fullname': fullname,
      'password': password,
      'role': role,
    };
  }

  static AppUser fromMap(String id, Map<String, dynamic> m) {
    return AppUser(
      id: id,
      username: m['username'] ?? '',
      email: m['email'] ?? '',
      fullname: m['fullname'] ?? '',
      password: m['password'] ?? '',
      role: m['role'] ?? 'user',
    );
  }
}