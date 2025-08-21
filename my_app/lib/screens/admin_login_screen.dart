import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/admin/admin_page.dart';  // ไฟล์ที่ถูกใช้งาน

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  void showMessage(String message, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
  }

  Future<void> signInAdmin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage('กรุณากรอกอีเมลและรหัสผ่าน');
      return;
    }

    setState(() => isLoading = true);

    try {
      // ค้นหาแอดมินด้วยอีเมล (ตรงกับฟิลด์ใน Firestore)
      final query = await FirebaseFirestore.instance
          .collection('AdminUser')
          .where('Email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        showMessage('ไม่พบบัญชีแอดมินหรืออีเมลไม่ถูกต้อง');
        return;
      }

      final data = query.docs.first.data();
      final dbPassword = (data['Password'] ?? '').toString();

      if (password == dbPassword) {
        // ล็อกอินสำเร็จ
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminPage()),
        );
        showMessage('เข้าสู่ระบบ Admin สำเร็จ', color: Colors.green);
      } else {
        showMessage('รหัสผ่านไม่ถูกต้อง');
      }
    } on FirebaseException catch (e) {
      showMessage('Firebase error: ${e.code} — ${e.message}');
    } catch (e) {
      showMessage('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget _buildCloud(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 18),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white, fontSize: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF90E0EF),
                    Color(0xFF00B4D8),
                    Color(0xFF0077B6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(top: -40, left: -100, child: _buildCloud(160)),
            Positioned(top: 100, left: -80, child: _buildCloud(200)),
            Positioned(top: 200, left: 100, child: _buildCloud(300)),
            Positioned(top: 50, right: -100, child: _buildCloud(250)),
            Positioned(bottom: 50, right: 20, child: _buildCloud(150)),
            Positioned(top: 80, right: 80, child: _buildCloud(70)),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/logo1.png', height: 140),
                      const SizedBox(height: 30),
                      const Text(
                        'เข้าสู่ระบบแอดมิน',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildTextField(emailController, 'อีเมล', Icons.email),
                      const SizedBox(height: 20),
                      _buildTextField(passwordController, 'รหัสผ่าน', Icons.lock, obscure: true),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0077B6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: isLoading ? null : signInAdmin,
                          child: isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'เข้าสู่ระบบ Admin',
                                  style: TextStyle(fontSize: 20, color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
