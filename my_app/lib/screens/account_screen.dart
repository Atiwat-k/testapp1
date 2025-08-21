import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/user_service.dart';
import '../widgets/menu_item.dart';
import '../widgets/profile_card.dart';
import 'login_screen.dart';
import 'about_screen.dart';
import 'settings_screen.dart';
// import 'my_favorites_screen.dart'; // ลบบรรทัดนี้ไป

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final userService = UserService();

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('เปลี่ยนชื่อผู้ใช้'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'กรอกชื่อใหม่'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () async {
              await userService.updateUserName(controller.text.trim());
              Navigator.of(context).pop();
            },
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ออกจากระบบ'),
        content: const Text('คุณต้องการออกจากระบบใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () async {
              await userService.logout();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('บัญชีของฉัน'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0077B6),
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF90E0EF), Color(0xFF00B4D8), Color(0xFF0077B6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>( 
              stream: userService.userStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!.data();
                final name = data?['name'] ?? 'ชื่อผู้ใช้';
                final email = data?['email'] ?? '';
                final profileImageUrl = data?['profileImageUrl'];

                return ProfileCard(
                  name: name,
                  email: email,
                  imageUrl: profileImageUrl,
                  onEditImage: () => userService.pickAndUploadImage(),
                  onEditName: () => _showEditNameDialog(name),
                );
              },
            ),
            const SizedBox(height: 30),

            // เมนู "เพลงของฉัน" ถูกลบไปแล้ว

            MenuItemWidget(
              title: 'ตั้งค่า',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),

            MenuItemWidget(
              title: 'เกี่ยวกับผู้จัดทำ',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),

            MenuItemWidget(
              title: 'ออกจากระบบ',
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }
}
