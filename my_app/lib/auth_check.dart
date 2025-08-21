import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin/admin_page.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';

class AuthCheck extends StatefulWidget {
  const AuthCheck({Key? key}) : super(key: key);

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  bool _loading = true;
  bool _isLoggedIn = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    checkUser();
    // สามารถเพิ่ม listener ในกรณีที่อยากให้หน้าจออัปเดตแบบ realtime
    // FirebaseAuth.instance.authStateChanges().listen((user) {
    //   checkUser();
    // });
  }

  Future<void> checkUser() async {
    setState(() {
      _loading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users1')
            .doc(user.uid)
            .get();

        if (doc.exists && doc['role'] == 'admin') {
          setState(() {
            _isAdmin = true;
            _isLoggedIn = true;
            _loading = false;
          });
        } else {
          setState(() {
            _isAdmin = false;
            _isLoggedIn = true;
            _loading = false;
          });
        }
      } catch (e) {
        print('Error checking user role: $e');
        setState(() {
          _isAdmin = false;
          _isLoggedIn = false;
          _loading = false;
        });
      }
    } else {
      setState(() {
        _loading = false;
        _isLoggedIn = false;
        _isAdmin = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_isLoggedIn) {
      return const LoginScreen();
    }

    if (_isAdmin) {
      return const AdminPage();
    } else {
      return const WelcomeScreen();
    }
  }
}
