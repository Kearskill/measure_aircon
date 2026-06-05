import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String roomId;
  final DateTime startTime;
  final DateTime endTime;
  final String bookedBy;
  final String status;

  const Booking({
    required this.id,
    required this.roomId,
    required this.startTime,
    required this.endTime,
    required this.bookedBy,
    required this.status,
  });

  factory Booking.fromFirestore(String id, Map<String, dynamic> data) {
    return Booking(
      id: id,
      roomId: data['roomId'] as String? ?? 'DK1',
      startTime: data['startTime'] != null
          ? (data['startTime'] as Timestamp).toDate()
          : DateTime.now(),
      endTime: data['endTime'] != null
          ? (data['endTime'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(hours: 1)),
      bookedBy: data['bookedBy'] as String? ?? '',
      status: data['status'] as String? ?? 'scheduled',
    );
  }
}
