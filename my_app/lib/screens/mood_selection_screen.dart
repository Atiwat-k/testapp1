import 'package:flutter/material.dart';
import 'name_input_screen.dart';

class MoodSelectionScreen extends StatefulWidget {
  const MoodSelectionScreen({super.key});

  @override
  State<MoodSelectionScreen> createState() => _MoodSelectionScreenState();
}

class _MoodSelectionScreenState extends State<MoodSelectionScreen> {
  String? selectedMood;

  final List<String> moods = [
    'เศร้า',
    'ผ่อนคลาย',
    'สดใส',
    'โมโห',
    'เหนื่อยล้า',
    'เบื่อ',
    'เหงา',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0077B6),
        title: const Text(
          'อารมณ์ของคุณวันนี้',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF90E0EF), // ฟ้าอ่อน
              Color(0xFF00B4D8), // ฟ้าปานกลาง
              Color(0xFF0077B6), // ฟ้าเข้ม
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'เลือกอารมณ์ของคุณตอนนี้',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: moods.map((mood) {
                final isSelected = mood == selectedMood;
                return ChoiceChip(
                  label: Text(
                    mood,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF0077B6),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSelected,
                  backgroundColor: Colors.white.withOpacity(0.8),
                  selectedColor: const Color(0xFF00B4D8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFF0077B6)),
                  ),
                  onSelected: (_) {
                    setState(() {
                      selectedMood = mood;
                    });
                  },
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: selectedMood != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NameInputScreen(),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0077B6),
                  disabledBackgroundColor: Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'ถัดไป',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
