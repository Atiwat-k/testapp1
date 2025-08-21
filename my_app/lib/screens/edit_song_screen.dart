import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditSongScreen extends StatefulWidget {
  final String songId;
  EditSongScreen({required this.songId});

  @override
  _EditSongScreenState createState() => _EditSongScreenState();
}

class _EditSongScreenState extends State<EditSongScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSongData();
  }

  Future<void> _loadSongData() async {
    var songDoc = await _firestore.collection('songs').doc(widget.songId).get();
    _titleController.text = songDoc['title'];
    _artistController.text = songDoc['artist'];
  }

  Future<void> _saveSong() async {
    try {
      await _firestore.collection('songs').doc(widget.songId).update({
        'title': _titleController.text,
        'artist': _artistController.text,
      });
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Song")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Song Title'),
            ),
            TextField(
              controller: _artistController,
              decoration: InputDecoration(labelText: 'Artist'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveSong,
              child: Text('Save Song'),
            ),
          ],
        ),
      ),
    );
  }
}
