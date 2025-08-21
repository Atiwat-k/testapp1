import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'music_player_screen.dart'; // อย่าลืม import MusicPlayerScreen

class Song {
  String title;
  String artist;
  String category;
  String url;

  Song({required this.title, required this.artist, required this.category, required this.url});
}

class AdminDashboardScreen extends StatefulWidget {
  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final List<Song> songs = []; // รายการเพลงที่แอดมินเพิ่ม
  final TextEditingController titleController = TextEditingController();
  final TextEditingController artistController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController urlController = TextEditingController();  // เพิ่ม Controller สำหรับ URL

  // ฟังก์ชันเพิ่มเพลง
  void addSong() {
    final title = titleController.text;
    final artist = artistController.text;
    final category = categoryController.text;
    final url = urlController.text;  // รับค่า URL ของเพลง

    if (title.isNotEmpty && artist.isNotEmpty && category.isNotEmpty && url.isNotEmpty) {
      setState(() {
        final newSong = Song(title: title, artist: artist, category: category, url: url);  // เพิ่ม URL
        songs.add(newSong);  // เพิ่มเพลงใหม่ลงในรายการ songs

        // เพิ่มเพลงไปที่ Firestore
        FirebaseFirestore.instance.collection('songs').add({
          'title': title,
          'artist': artist,
          'category': category,
          'url': url,  // บันทึก URL ของเพลง
          'image': 'assets/default.jpg', // รูปภาพเพลง (สามารถเพิ่มอิมเมจ URL ได้)
        });
      });

      // Clear input fields
      titleController.clear();
      artistController.clear();
      categoryController.clear();
      urlController.clear();  // Clear URL controller

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เพิ่มเพลง: $title สำเร็จ')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบ')),
      );
    }
  }

  // ฟังก์ชันดึงข้อมูลเพลงจาก Firestore
  void getSongs() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('songs').get();
    setState(() {
      songs.clear(); // ล้างเพลงก่อน
      snapshot.docs.forEach((doc) {
        final song = Song(
          title: doc['title'],
          artist: doc['artist'],
          category: doc['category'],
          url: doc['url'],  // เพิ่ม URL ของเพลงจาก Firestore
        );
        songs.add(song);
      });
    });
  }

  @override
  void initState() {
    super.initState();
    getSongs();  // ดึงข้อมูลเพลงจาก Firestore เมื่อเริ่มต้น
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Dashboard - จัดการเพลง")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: 'ชื่อเพลง'),
            ),
            TextField(
              controller: artistController,
              decoration: InputDecoration(labelText: 'ศิลปิน'),
            ),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(labelText: 'หมวด'),
            ),
            TextField(
              controller: urlController,  // เพิ่มฟิลด์ URL ของเพลง
              decoration: InputDecoration(labelText: 'URL เพลง'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: addSong,
              child: Text('เพิ่มเพลง'),
            ),
            SizedBox(height: 20),
            Text('รายการเพลง', style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: songs.length,
                itemBuilder: (context, index) {
                  final song = songs[index];
                  return ListTile(
                    title: Text(song.title),
                    subtitle: Text('ศิลปิน: ${song.artist} | หมวด: ${song.category}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.play_arrow),
                          onPressed: () {
                            // เมื่อคลิกปุ่ม play จะไปยังหน้าการเล่นเพลง
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MusicPlayerScreen(
                                  title: song.title,
                                  url: song.url,  // ส่ง URL ของเพลง
                                  artist: song.artist,
                                  playlist: songs.map((s) => {
                                    'title': s.title,
                                    'artist': s.artist,
                                    'category': s.category,
                                    'url': s.url,
                                    'image': 'assets/default.jpg',
                                  }).toList(),
                                  currentIndex: index,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
