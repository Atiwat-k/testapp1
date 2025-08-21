import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/admin_dashboard_screen.dart'; // Import the AdminDashboardScreen

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  // Cloud builder widget for floating clouds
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('หน้า Admin'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              // Add sign-out functionality here
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Gradient background with floating clouds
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

          // Floating clouds (top and bottom)
          IgnorePointer(
            child: Stack(
              children: [
                Positioned(top: 30, left: -60, child: _buildCloud(120)),
                Positioned(top: 70, right: -80, child: _buildCloud(150)),
                Positioned(bottom: 20, left: 10, child: _buildCloud(100)),
                Positioned(bottom: 40, right: -60, child: _buildCloud(130)),
              ],
            ),
          ),

          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'ยินดีต้อนรับสู่หน้า Admin',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to Admin Dashboard
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminDashboardScreen(), // Remove `const` here
                        ),
                      );
                    },
                    child: const Text('ไปที่ Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
