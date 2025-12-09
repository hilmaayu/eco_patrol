import 'package:flutter/material.dart';
import '../settings/settings_screen.dart';
import '../report/add_report_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen( {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Eco Patrol"),
        backgroundColor: Colors.green[100],
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dashboard, size: 100, color: Colors.green),
            SizedBox(height: 20),
            Text("Selamat Datang di Dashboard!"),
          ],
        ),
      ),

      // image_picker
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddReportScreen()),
          );
        },
        label: const Text('Lapor Sampah'),
        icon: const Icon(Icons.add_a_photo),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }
}
