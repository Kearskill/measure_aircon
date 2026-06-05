import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> addAnalyticsFields() async {
final db = FirebaseFirestore.instance;

await db.collection('devices').doc('hvac').set({
'powerUsage': 820,
'voltage': 240,
'currentAmps': 3.4,
}, SetOptions(merge: true));

await db.collection('devices').doc('lighting').set({
'powerUsage': 120,
'voltage': 240,
'currentAmps': 0.5,
}, SetOptions(merge: true));

await db.collection('devices').doc('outdoor_lights').set({
'powerUsage': 80,
'voltage': 240,
'currentAmps': 0.3,
}, SetOptions(merge: true));

await db.collection('devices').doc('temperature_sensor').set({
'powerUsage': 5,
'voltage': 5,
'currentAmps': 0.1,
}, SetOptions(merge: true));

print('Analytics fields added');
}

Future<void> seedSavingsData() async {
  final db = FirebaseFirestore.instance;
  
  // 6 months of realistic before/after AI electricity usage
  final mockSavings = [
    {'month': 'Jan', 'before': 450, 'after': 320},
    {'month': 'Feb', 'before': 420, 'after': 290},
    {'month': 'Mar', 'before': 480, 'after': 310},
    {'month': 'Apr', 'before': 510, 'after': 350},
    {'month': 'May', 'before': 530, 'after': 340},
    {'month': 'Jun', 'before': 490, 'after': 280},
  ];

  for (var i = 0; i < mockSavings.length; i++) {
    // We pad the index to ensure the months load in exact chronological order 
    await db.collection('savings').doc('month_0${i}').set(mockSavings[i]);
  }
  print('Savings data seeded to Firestore!');
}