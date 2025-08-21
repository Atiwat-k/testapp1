import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/welcome_screen.dart'; // หน้าจอต้อนรับ
import 'firebase_options.dart'; // การตั้งค่า Firebase สำหรับแพลตฟอร์มต่างๆ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // การตั้งค่า Firebase สำหรับแต่ละแพลตฟอร์ม (Android, iOS, Web)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('🔥 Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TuneJoy Music',
      theme: ThemeData(
        primaryColor: const Color(0xFF0077B6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0077B6),
          centerTitle: true,
          foregroundColor: Colors.white,
        ),
      ),
      debugShowCheckedModeBanner: false,

      // หน้าจอเริ่มต้นของแอป (เปลี่ยนจาก AuthCheck ไปที่ WelcomeScreen)
      home: const WelcomeScreen(),
    );
  }
}
