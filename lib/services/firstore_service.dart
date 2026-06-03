import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/device.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<DocumentSnapshot> getLiveMetrics() {
    return _db
        .collection('live_metrics')
        .doc('current')
        .snapshots();
  }

  Stream<DocumentSnapshot> getSavings() {
    return _db
        .collection('savings')
        .doc('summary')
        .snapshots();
  }

  Stream<List<Device>> getDevices() {
    return FirebaseFirestore.instance
    .collection('devices')
    .snapshots()
    .map((snapshot) {
    return snapshot.docs.map((doc) {
      return Device.fromFirestore(
        doc.id,
        doc.data(),
        );
      }).toList();
    });
  }

}