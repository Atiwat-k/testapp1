import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'ไทย';
  bool _isDarkTheme = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      _selectedLanguage = prefs.getString('selectedLanguage') ?? 'ไทย';
      _isDarkTheme = prefs.getBool('isDarkTheme') ?? false;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = value;
    });
    await prefs.setBool('notificationsEnabled', value);
  }

  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkTheme = value;
    });
    await prefs.setBool('isDarkTheme', value);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('เปลี่ยนธีมเรียบร้อย')),
    );
  }

  Future<void> _selectLanguage(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('เลือกภาษา'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'ไทย'),
            child: const Text('ไทย'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'อังกฤษ'),
            child: const Text('อังกฤษ'),
          ),
        ],
      ),
    );

    if (selected != null) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _selectedLanguage = selected;
      });
      await prefs.setString('selectedLanguage', selected);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เลือกภาษา: $selected')),
      );
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _clearFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favs = FirebaseFirestore.instance
        .collection('favorites')
        .doc(user.uid)
        .collection('songs');

    final snapshot = await favs.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ล้างรายการเพลงที่ชอบเรียบร้อย')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตั้งค่า')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('เปิดแจ้งเตือน'),
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),
          SwitchListTile(
            title: const Text('โหมดมืด'),
            value: _isDarkTheme,
            onChanged: _toggleTheme,
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text('ภาษา: $_selectedLanguage'),
            onTap: () => _selectLanguage(context),
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('ล้างรายการเพลงที่ชอบ'),
            onTap: _clearFavorites,
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('ข้อมูลแอป'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'TuneJoy Music',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 TuneJoy',
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('ออกจากระบบ', style: TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
