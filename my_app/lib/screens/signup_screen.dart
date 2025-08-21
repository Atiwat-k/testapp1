import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'name_input_screen.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});


  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}


class _SignUpScreenState extends State<SignUpScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;


  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }


  Future<void> signUpWithEmail() async {
    FocusScope.of(context).unfocus();


    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();


    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      showMessage('กรุณากรอกข้อมูลให้ครบทุกช่อง');
      return;
    }


    if (password != confirm) {
      showMessage('รหัสผ่านไม่ตรงกัน');
      return;
    }


    setState(() => isLoading = true);


    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      showMessage('สมัครสมาชิกสำเร็จ');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NameInputScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = '';
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'อีเมลนี้ถูกใช้สมัครไปแล้ว';
          break;
        case 'invalid-email':
          errorMessage = 'รูปแบบอีเมลไม่ถูกต้อง';
          break;
        case 'weak-password':
          errorMessage = 'รหัสผ่านควรมีอย่างน้อย 6 ตัวอักษร';
          break;
        default:
          errorMessage = 'เกิดข้อผิดพลาด: ${e.message}';
      }
      showMessage(errorMessage);
    } finally {
      setState(() => isLoading = false);
    }
  }


  Widget _buildCloud(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        shape: BoxShape.circle,
      ),
    );
  }


  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 18, color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white),
        suffixIcon: onToggleVisibility != null
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white,
                ),
                onPressed: onToggleVisibility,
              )
            : null,
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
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
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สมัครสมาชิก'),
        backgroundColor: const Color(0xFF0077B6),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background gradient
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


          // Floating clouds (top and bottom only)
          IgnorePointer(
            child: Stack(
              children: [
                Positioned(top: 30, left: -60, child: _buildCloud(120)),
                Positioned(top: 70, right: -80, child: _buildCloud(150)),
                Positioned(bottom: 20, left: 10, child: _buildCloud(100)),
                Positioned(bottom: 40, right: -60, child: _buildCloud(130)),
              ],
            ),
          ),


          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Image.asset('assets/images/logo1.png', height: 120),
                    const SizedBox(height: 30),
                    const Text(
                      'สร้างบัญชีใหม่',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildTextField(
                      controller: emailController,
                      label: 'อีเมล',
                      icon: Icons.email,
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: passwordController,
                      label: 'รหัสผ่าน',
                      icon: Icons.lock,
                      obscure: obscurePassword,
                      onToggleVisibility: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: confirmController,
                      label: 'ยืนยันรหัสผ่าน',
                      icon: Icons.lock_outline,
                      obscure: obscureConfirm,
                      onToggleVisibility: () {
                        setState(() {
                          obscureConfirm = !obscureConfirm;
                        });
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: signUpWithEmail,
                        child: const Text(
                          'สมัครสมาชิก',
                          style: TextStyle(
                            fontSize: 20,
                            color: Color(0xFF0077B6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30), // Extra space to avoid cloud overlap
                  ],
                ),
              ),
            ),
          ),


          if (isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
        ],
      ),
    );
  }
}
