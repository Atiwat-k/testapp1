import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class UserService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream() {
    final uid = _auth.currentUser?.uid;
    return _firestore.collection('users').doc(uid).snapshots();
  }

  Future<void> updateUserName(String newName) async {
    final uid = _auth.currentUser?.uid;
    if (uid != null && newName.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update({'name': newName});
    }
  }

  Future<void> pickAndUploadImage() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final storageRef = _storage.ref().child('profile_images/${user.uid}.jpg');
    await storageRef.putFile(File(pickedFile.path));
    final downloadUrl = await storageRef.getDownloadURL();

    await _firestore.collection('users').doc(user.uid).update({'profileImageUrl': downloadUrl});
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
