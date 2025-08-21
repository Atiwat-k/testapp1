import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เกี่ยวกับผู้จัดทำ'),
        backgroundColor: const Color(0xFF0077B6),
      ),
      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF90E0EF), Color(0xFF00B4D8), Color(0xFF0077B6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage('assets/images/unnamed.png'),
            ),
            const SizedBox(height: 20),
            const Text(
              'จัดทำโดย:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '1. นายอภิวัฒน์ แพงน้อย\n2. นายนราธร จุปะมัตตัง\n3. นางสาวชญาภรณ์ หาริกัน',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'นักพัฒนาแอปพลิเคชัน Flutter\nภาควิชาเทคโนโลยีสารสนเทศ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'เวอร์ชันแอป: 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 40),
            const Divider(color: Colors.white70),
            const SizedBox(height: 20),
            const Text(
              'แหล่งที่มาของเพลง:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            
            Image.asset(
              'assets/images/youtube_logo.png',
              height: 40,
            ),

            const SizedBox(height: 12),
            const Text(
              'เพลงบางเพลงในแอปพลิเคชันนี้นำมาจาก\n'
              'YouTube และเว็บไซต์ SoundHelix เพื่อใช้ในการศึกษา\n'
              'และพัฒนาเท่านั้น โดยไม่มีวัตถุประสงค์เชิงพาณิชย์',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
