import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/song.dart';  // <-- เพิ่มตรงนี้

class SongCard extends StatefulWidget {
  final Song song;
  const SongCard({required this.song, super.key});

  @override
  State<SongCard> createState() => _SongCardState();
}

class _SongCardState extends State<SongCard> {
  bool isFavorited = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorited();
  }

  Future<void> _checkIfFavorited() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favDoc = await FirebaseFirestore.instance
        .collection('favorites')
        .doc(user.uid)
        .collection('songs')
        .doc(widget.song.id)
        .get();

    setState(() {
      isFavorited = favDoc.exists;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(widget.song.title),
        subtitle: Text(widget.song.artist),
        trailing: IconButton(
          icon: Icon(
            isFavorited ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: () async {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null) return;

            final favRef = FirebaseFirestore.instance
                .collection('favorites')
                .doc(user.uid)
                .collection('songs')
                .doc(widget.song.id);

            if (isFavorited) {
              await favRef.delete();
            } else {
              await favRef.set(widget.song.toMap());
            }

            setState(() {
              isFavorited = !isFavorited;
            });
          },
        ),
      ),
    );
  }
}
