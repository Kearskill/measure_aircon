// lib\main.dart

import 'package:flutter/material.dart';
import 'package:iot_dashboard/seed_firestore.dart';
import 'features/dashboard/screens/dashboard_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await addAnalyticsFields();
  await seedSavingsData();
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
