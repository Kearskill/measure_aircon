// lib\main.dart

import 'package:flutter/material.dart';
import 'features/dashboard/screens/dashboard_page.dart';

void main() {
  runApp(const MeasureAirconApp());
}

class MeasureAirconApp extends StatelessWidget {
  const MeasureAirconApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Energy Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      // Point directly to the Dashboard Page we just created
      home: const DashboardPage(),
    );
  }
}
