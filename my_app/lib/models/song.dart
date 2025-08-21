// lib/models/song.dart

class Song {
  final String id;
  final String title;
  final String artist;

  Song({
    required this.id,
    required this.title,
    required this.artist,
  });

  factory Song.fromMap(Map<String, dynamic> data, String id) {
    return Song(
      id: id,
      title: data['title'] ?? 'Unknown Title',
      artist: data['artist'] ?? 'Unknown Artist',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
    };
  }
}
