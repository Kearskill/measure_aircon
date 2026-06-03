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
