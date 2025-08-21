import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSignUpScreen extends StatefulWidget {
  const AdminSignUpScreen({super.key});

  @override
  State<AdminSignUpScreen> createState() => _AdminSignUpScreenState();
}

class _AdminSignUpScreenState extends State<AdminSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _signUpAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // ✅ สร้างผู้ใช้ใหม่ใน Firebase Authentication
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim());

      // ✅ เก็บข้อมูลไปที่ collection "admins"
      await FirebaseFirestore.instance
          .collection('admins')
          .doc(userCredential.user!.uid)
          .set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // ✅ แสดง SnackBar เมื่อสมัครสำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("สมัครแอดมินสำเร็จ")),
      );

      // ✅ กลับไปหน้า Home หรือ Dashboard
      Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      String message = "เกิดข้อผิดพลาด";
      if (e.code == 'email-already-in-use') {
        message = "อีเมลนี้ถูกใช้งานแล้ว";
      } else if (e.code == 'weak-password') {
        message = "รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("สมัคร Admin")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 📝 ช่องกรอกชื่อ
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "ชื่อ"),
                  validator: (value) =>
                      value!.isEmpty ? "กรุณากรอกชื่อ" : null,
                ),
                const SizedBox(height: 16),

                // 📧 ช่องกรอกอีเมล
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "อีเมล"),
                  validator: (value) =>
                      value!.isEmpty ? "กรุณากรอกอีเมล" : null,
                ),
                const SizedBox(height: 16),

                // 🔑 ช่องกรอกรหัสผ่าน
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: "รหัสผ่าน"),
                  obscureText: true,
                  validator: (value) =>
                      value!.length < 6 ? "รหัสผ่านอย่างน้อย 6 ตัว" : null,
                ),
                const SizedBox(height: 24),

                // 🔘 ปุ่มสมัคร
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _signUpAdmin,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 12),
                        ),
                        child: const Text("สมัคร Admin"),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
