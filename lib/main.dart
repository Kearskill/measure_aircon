// lib/main.dart

import 'package:flutter/material.dart';

// Import the dashboard page you created.
// Adjust the path if your folder structure is different.
import 'features/dashboard/screens/dashboard_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Energy Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const DashboardLayout(),
    );
  }
}

class DashboardLayout extends StatefulWidget {
  const DashboardLayout({super.key});

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  int _selectedIndex = 0; // Starts on Dashboard

  // Added DashboardPage to the beginning of the list
  final List<Widget> _pages = const [
    DashboardPage(),
    AnalyticsPage(),
    ControlPage(),
    SavingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.grey[200],
        titleSpacing: 16,
        title: Row(
          children: [
            // Gradient Logo Box
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.blue, Colors.purple],
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'IoT Energy Dashboard',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // Added Dashboard button at index 0 and shifted the rest
          _buildNavButton(0, 'Dashboard', Icons.dashboard),
          _buildNavButton(1, 'Analytics', Icons.bar_chart),
          _buildNavButton(2, 'Control', Icons.tune),
          _buildNavButton(3, 'Savings', Icons.savings_outlined),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Main Content
          Expanded(child: Center(child: _pages[_selectedIndex])),

          // Footer
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Connected to ThingsBoard • Real-time monitoring active',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                Text(
                  'Last updated: ${TimeOfDay.now().format(context)}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build the navigation buttons
  Widget _buildNavButton(int index, String label, IconData icon) {
    final isSelected = _selectedIndex == index;
    // Check screen width for responsive text hiding (similar to sm:inline)
    final screenWidth = MediaQuery.of(context).size.width;
    final showText = screenWidth > 600;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: TextButton.icon(
        onPressed: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        icon: Icon(
          icon,
          size: 20,
          color: isSelected ? Colors.blue[600] : Colors.grey[600],
        ),
        label: showText
            ? Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              )
            : const SizedBox.shrink(),
        style: TextButton.styleFrom(
          foregroundColor: isSelected ? Colors.blue[600] : Colors.grey[600],
          backgroundColor: isSelected ? Colors.blue[50] : Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}

// --- Dummy Page Components ---
// Once you build these out, move them to their own files and import them!

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Analytics Page Content');
  }
}

class ControlPage extends StatelessWidget {
  const ControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Control Page Content');
  }
}

class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('Savings Page Content');
  }
}
