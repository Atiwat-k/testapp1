import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteSongsScreen extends StatelessWidget {
  const FavoriteSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('กรุณาเข้าสู่ระบบ'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('เพลงของฉัน'),
        backgroundColor: const Color(0xFF0077B6),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users') // ต้องเป็น collection users
            .doc(user.uid)
            .collection('favorites') // ต้องเป็น collection favorites
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('ยังไม่มีเพลงที่คุณถูกใจ'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final song = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.music_note),
                title: Text(song['title'] ?? 'ชื่อเพลง'),
                subtitle: Text(song['artist'] ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}
