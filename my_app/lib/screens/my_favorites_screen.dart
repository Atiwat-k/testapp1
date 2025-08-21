import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'music_player_screen.dart';

class MyFavoritesScreen extends StatelessWidget {
  const MyFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('กรุณาเข้าสู่ระบบ')),
      );
    }

    final favoritesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('เพลงของฉัน'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0077B6),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF90E0EF), Color(0xFF00B4D8), Color(0xFF0077B6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: favoritesRef.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  'ยังไม่มีเพลงที่บันทึก',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final playlist = docs.map((doc) => doc.data() as Map<String, dynamic>).toList();

            return ListView.builder(
              itemCount: playlist.length,
              itemBuilder: (context, index) {
                final song = playlist[index];
                return ListTile(
                  leading: song['image'] != null
                      ? Image.asset(
                          song['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.music_note, color: Colors.white),
                  title: Text(song['title'] ?? 'ไม่มีชื่อ',
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(song['artist'] ?? 'Unknown',
                      style: const TextStyle(color: Colors.white70)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MusicPlayerScreen(
                          title: song['title'],
                          url: song['url'],
                          artist: song['artist'],
                          playlist: playlist.map((e) => e.map((k, v) => MapEntry(k, v.toString()))).toList(),
                          currentIndex: index,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
