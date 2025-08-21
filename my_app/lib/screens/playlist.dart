import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'music_player_screen.dart';  // import ไฟล์ MusicPlayerScreen ของคุณ
import '../data/playlist_data.dart'; // import ไฟล์ที่เก็บ playlistMap

class Playlist extends StatefulWidget {
  final String title;
  final List<String>? items;

  const Playlist({super.key, required this.title, this.items});

  @override
  State<Playlist> createState() => _PlaylistState();
}

class _PlaylistState extends State<Playlist> {
  final AudioPlayer _audioPlayer = AudioPlayer();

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

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSubItems = widget.items != null && widget.items!.isNotEmpty;
    final songs = playlistMap[widget.title] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF0077B6),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'กลับ',
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'หน้าหลัก',
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          )
        ],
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

          // Floating clouds
          Positioned(top: 50, left: -60, child: _buildCloud(150)),
          Positioned(top: 120, right: -80, child: _buildCloud(180)),
          Positioned(bottom: 40, left: 20, child: _buildCloud(120)),
          Positioned(bottom: 100, right: 30, child: _buildCloud(160)),

          // Content List
          if (hasSubItems)
            ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: widget.items!.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final subTitle = widget.items![index];
                return Card(
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: ListTile(
                    leading: const Icon(Icons.queue_music, color: Color(0xFF0077B6), size: 28),
                    title: Text(
                      subTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0077B6),
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Playlist(title: subTitle),
                        ),
                      );
                    },
                  ),
                );
              },
            )
          else if (songs.isEmpty)
            Center(
              child: Text(
                'ไม่พบเพลงในหมวดนี้',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0077B6),
                ),
              ),
            )
          else
            ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: songs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final song = songs[index];
                return Card(
                  color: Colors.white.withOpacity(0.95),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    leading: const Icon(Icons.play_circle, color: Color(0xFF0077B6), size: 36),
                    title: Text(
                      song['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0077B6),
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MusicPlayerScreen(
                            title: song['title'] ?? '',
                            url: song['url'] ?? '',
                            artist: song['artist'] ?? 'Unknown Artist',
                            playlist: songs,
                            currentIndex: index,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
