import 'package:flutter/material.dart';
import 'playlist.dart'; // ควรจะปรับ Playlist ให้รับแค่ title
import 'account_screen.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> playlistItems = [
    'เพลงสำหรับผู้สูงอายุ',
    'ดนตรีเปียโน',
  ];

  IconData _getIcon(int index) {
    switch (index) {
      case 0:
        return Icons.emoji_people;
      case 1:
        return Icons.self_improvement;
      case 2:
        return Icons.piano;
      default:
        return Icons.music_note;
    }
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0077B6),
          centerTitle: true,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo1.png',
                height: 30,
              ),
              const SizedBox(width: 10),
              const Text(
                'TuneJoy Music',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              tooltip: 'บัญชีของฉัน',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountScreen()),
                );
              },
            ),
          ],
        ),
        drawer: const AppDrawer(),
        body: Stack(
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
            Positioned(top: 70, right: 40, child: _buildCloud(300)),
            Positioned(top: 50, right: -100, child: _buildCloud(250)),
            Positioned(bottom: 50, right: 20, child: _buildCloud(150)),
            Positioned(top: 80, right: 80, child: _buildCloud(70)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'เลือกเพลย์ลิสต์ที่คุณต้องการฟังตามอารมณ์หรือช่วงวัย',
                    style: TextStyle(
                      fontSize: 25,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.separated(
                      itemCount: playlistItems.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 20),
                      itemBuilder: (context, index) {
                        final title = playlistItems[index];
                        return Card(
                          color: Colors.white.withOpacity(0.9),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 16),
                            leading: Icon(
                              _getIcon(index),
                              size: 32,
                              color: const Color(0xFF0077B6),
                            ),
                            title: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0077B6),
                              ),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Playlist(
                                    title: title, // ส่งแค่ title เท่านั้น
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '"ดนตรีคือยารักษาใจที่ดีที่สุด"',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.white70,
                      fontSize: 25,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
