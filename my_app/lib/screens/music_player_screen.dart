import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MusicPlayerScreen extends StatefulWidget {
  final String title;
  final String url;
  final String artist;
  final List<Map<String, String>> playlist;
  final int currentIndex;

  const MusicPlayerScreen({
    super.key,
    required this.title,
    required this.url,
    required this.artist,
    required this.playlist,
    required this.currentIndex,
  });

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();

  bool isPlaying = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool isSaved = false;
  bool isShuffle = false;
  bool isRepeat = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _checkIfSaved();
  }

  // ฟังก์ชันเริ่มเล่นเพลง
  void _initPlayer() async {
    try {
      if (widget.url.startsWith('http')) {
        await _player.setSource(UrlSource(widget.url));  // ใช้ URL ถ้าเป็นเพลงออนไลน์
      } else {
        await _player.setSource(AssetSource(widget.url));  // ใช้ Asset ถ้าเพลงอยู่ในแอพ
      }

      // ติดตามระยะเวลาเพลง
      _player.onDurationChanged.listen((d) {
        setState(() => duration = d);
      });

      _player.onPositionChanged.listen((p) {
        setState(() => position = p);
      });

      // เมื่อเพลงจบแล้ว
      _player.onPlayerComplete.listen((_) {
        if (isRepeat) {
          _player.seek(Duration.zero);
          _player.resume();
        } else {
          _playNext(); // ข้ามไปเพลงถัดไป
        }
      });

      _player.onPlayerStateChanged.listen((state) {
        setState(() => isPlaying = (state == PlayerState.playing));  // ติดตามสถานะการเล่นเพลง
      });

      await _player.resume(); // เริ่มเล่นเพลง
    } catch (e) {
      debugPrint('Audio load error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่สามารถเล่นเพลงนี้ได้')),
        );
      }
    }
  }

  // เช็คว่าเพลงนี้ถูกบันทึกไว้ใน favorites หรือไม่
  Future<void> _checkIfSaved() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final song = widget.playlist[widget.currentIndex];
      final query = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .where('url', isEqualTo: song['url'])
          .get();
      setState(() => isSaved = query.docs.isNotEmpty);
    }
  }

  // ฟังก์ชัน toggle การบันทึกเพลงใน favorites
  Future<void> _saveToggle() async {
    final user = FirebaseAuth.instance.currentUser;
    final song = widget.playlist[widget.currentIndex];
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเข้าสู่ระบบก่อนบันทึกเพลง')),
      );
      return;
    }
    final userFavRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites');

    if (isSaved) {
      final snapshot = await userFavRef.where('url', isEqualTo: song['url']).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      setState(() => isSaved = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('เอาเพลงออกจากบัญชีของฉันแล้ว')),
      );
    } else {
      await userFavRef.add({
        'title': song['title'],
        'artist': song['artist'],
        'url': song['url'],
        'image': song['image'],
        'savedAt': Timestamp.now(),
      });
      setState(() => isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกเพลงเข้าบัญชีของฉัน')),
      );
    }
  }

  // ฟังก์ชันเล่นเพลง
  void _togglePlayPause() async {
    if (isPlaying) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  // ฟังก์ชันข้ามไปข้างหน้า 30 วินาที
  void _skipForward() {
    final newPos = position + const Duration(seconds: 30);
    _player.seek(newPos < duration ? newPos : duration); // ข้ามไป 30 วินาที
  }

  // ฟังก์ชันข้ามไปข้างหลัง 10 วินาที
  void _skipBackward() {
    final newPos = position - const Duration(seconds: 10);
    _player.seek(newPos >= Duration.zero ? newPos : Duration.zero); // ข้ามไป 10 วินาที
  }

  // ฟังก์ชันข้ามไปเพลงถัดไป
  void _playNext() {
    int nextIndex;
    if (isShuffle) {
      final shuffled = List.generate(widget.playlist.length, (i) => i)..shuffle();
      nextIndex = shuffled.firstWhere((i) => i != widget.currentIndex, orElse: () => widget.currentIndex);
    } else {
      nextIndex = widget.currentIndex + 1;
      if (nextIndex >= widget.playlist.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่มีเพลงถัดไป')),
        );
        return;
      }
    }

    final nextSong = widget.playlist[nextIndex];
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (ctx) => MusicPlayerScreen(
          title: nextSong['title'] ?? '',
          url: nextSong['url'] ?? '',
          artist: nextSong['artist'] ?? 'Unknown Artist',
          playlist: widget.playlist,
          currentIndex: nextIndex,
        ),
      ),
    );
  }

  // ฟังก์ชันข้ามไปเพลงก่อนหน้า
  void _playPrevious() {
    final prevIndex = widget.currentIndex - 1;
    if (prevIndex >= 0) {
      final prevSong = widget.playlist[prevIndex];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (ctx) => MusicPlayerScreen(
            title: prevSong['title'] ?? '',
            url: prevSong['url'] ?? '',
            artist: prevSong['artist'] ?? 'Unknown Artist',
            playlist: widget.playlist,
            currentIndex: prevIndex,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ไม่มีเพลงก่อนหน้า')),
      );
    }
  }

  // ฟังก์ชัน toggle การสุ่มเพลง
  void _toggleShuffle() {
    setState(() => isShuffle = !isShuffle);
  }

  // ฟังก์ชัน toggle การเล่นเพลงซ้ำ
  void _toggleRepeat() {
    setState(() => isRepeat = !isRepeat);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _formatTime(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = widget.playlist[widget.currentIndex]['image'] ?? '';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0077B6),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _player.stop();
            Navigator.pop(context);
          },
        ),
        title: const Text('กำลังเล่นเพลง', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: Colors.white),
            onPressed: _saveToggle,
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF90E0EF), Color(0xFF00B4D8), Color(0xFF0077B6)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // เพิ่มขนาดรูป
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(widget.artist, style: const TextStyle(color: Colors.white70)),
                              const SizedBox(height: 20),
                              Slider(
                                value: position.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
                                max: duration.inSeconds.toDouble() > 0 ? duration.inSeconds.toDouble() : 1,
                                onChanged: (value) => _player.seek(Duration(seconds: value.toInt())),
                                activeColor: Colors.white,
                                inactiveColor: Colors.white38,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatTime(position), style: const TextStyle(color: Colors.white70)),
                                  Text(_formatTime(duration), style: const TextStyle(color: Colors.white70)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.shuffle, color: isShuffle ? Colors.white : Colors.white54),
                                    onPressed: _toggleShuffle,
                                  ),
                                  const SizedBox(width: 20),
                                  IconButton(
                                    icon: Icon(Icons.repeat, color: isRepeat ? Colors.white : Colors.white54),
                                    onPressed: _toggleRepeat,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.replay_10, size: 30, color: Colors.white),
                                    onPressed: _skipBackward,  // เรียกฟังก์ชันข้ามไปข้างหลัง
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.skip_previous, size: 38, color: Colors.white),
                                    onPressed: _playPrevious,  // ฟังก์ชันข้ามไปเพลงก่อนหน้า
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle, size: 60, color: Colors.white),
                                    onPressed: _togglePlayPause,  // ฟังก์ชันเล่น/หยุดเพลง
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.skip_next, size: 38, color: Colors.white),
                                    onPressed: _playNext,  // ฟังก์ชันข้ามไปเพลงถัดไป
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.forward_30, size: 30, color: Colors.white),
                                    onPressed: _skipForward,  // เรียกฟังก์ชันข้ามไปข้างหน้า
                                  ),
                                ],
                              ),
                            ],
                          ),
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
    );
  }
}
