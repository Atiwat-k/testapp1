import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddSongScreen extends StatefulWidget {
  @override
  _AddSongScreenState createState() => _AddSongScreenState();
}

class _AddSongScreenState extends State<AddSongScreen> {
  final _formKey = GlobalKey<FormState>();
  final _songNameController = TextEditingController();
  final _artistController = TextEditingController();
  final _genreController = TextEditingController();
  final _urlController = TextEditingController();  // Assuming the song URL is added

  // FirebaseFirestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _addSongToDatabase() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Get values from the text controllers
      String songName = _songNameController.text;
      String artist = _artistController.text;
      String genre = _genreController.text;
      String songUrl = _urlController.text;

      // Adding song details to Firestore
      try {
        await _firestore.collection('songs').add({
          'name': songName,
          'artist': artist,
          'genre': genre,
          'url': songUrl,
          'createdAt': Timestamp.now(),  // Add timestamp of song creation
        });
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Song added successfully!'),
        ));
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to add song: $e'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Song'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              TextFormField(
                controller: _songNameController,
                decoration: InputDecoration(labelText: 'Song Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the song name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _artistController,
                decoration: InputDecoration(labelText: 'Artist'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the artist name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _genreController,
                decoration: InputDecoration(labelText: 'Genre'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the genre';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _urlController,
                decoration: InputDecoration(labelText: 'Song URL'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a valid URL';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addSongToDatabase,
                child: Text('Add Song'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
