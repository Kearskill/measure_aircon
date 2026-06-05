import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iot_dashboard/models/booking.dart';

class BookingService {
  static final BookingService _instance = BookingService._internal();
  factory BookingService() => _instance;
  BookingService._internal();

  Timer? _schedulerTimer;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  void startScheduler() {
    _schedulerTimer?.cancel();
    _schedulerTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkAndExecuteBookings(),
    );
    _checkAndExecuteBookings();
  }

  void stopScheduler() {
    _schedulerTimer?.cancel();
    _schedulerTimer = null;
  }

  Future<void> _checkAndExecuteBookings() async {
    try {
      final snapshot = await _db
          .collection('bookings')
          .where('status', whereIn: ['scheduled', 'active']).get();

      final now = DateTime.now();
      for (final doc in snapshot.docs) {
        await _processBooking(
          Booking.fromFirestore(doc.id, doc.data()),
          now,
        );
      }
    } catch (_) {}
  }

  Future<void> _processBooking(Booking booking, DateTime now) async {
    final preCoolTime =
        booking.startTime.subtract(const Duration(minutes: 10));

    if (booking.status == 'scheduled') {
      // 10 min before start → pre-cool
      if (now.isAfter(preCoolTime) && now.isBefore(booking.startTime)) {
        await _writeAutomationCommand('ac_dk1', 'ON');
        await _writeAutomationCommand('lights_dk1', 'ON');
      }
      // Class started → mark active
      if (now.isAfter(booking.startTime) && now.isBefore(booking.endTime)) {
        await _db
            .collection('bookings')
            .doc(booking.id)
            .update({'status': 'active'});
      }
    }

    // Class ended → watch occupancy for 20-min empty shutdown
    if (booking.status == 'active' && now.isAfter(booking.endTime)) {
      await _checkOccupancyAndShutdown(booking);
    }
  }

  Future<void> _checkOccupancyAndShutdown(Booking booking) async {
    try {
      final metricsDoc =
          await _db.collection('live_metrics').doc('current').get();
      final metricsData = metricsDoc.data();
      final occupancy =
          (metricsData?['occupancy'] as num?)?.toInt() ?? 0;

      final bookingRef = _db.collection('bookings').doc(booking.id);
      final bookingSnap = await bookingRef.get();
      final bookingData = bookingSnap.data();
      final emptySince = bookingData?['emptySince'] as Timestamp?;

      if (occupancy == 0) {
        if (emptySince == null) {
          // Start the 20-min countdown
          await bookingRef
              .update({'emptySince': FieldValue.serverTimestamp()});
        } else {
          final emptyMinutes =
              DateTime.now().difference(emptySince.toDate()).inMinutes;
          if (emptyMinutes >= 20) {
            await _writeAutomationCommand('ac_dk1', 'OFF');
            await _writeAutomationCommand('lights_dk1', 'OFF');
            await bookingRef.update({
              'status': 'completed',
              'emptySince': FieldValue.delete(),
            });
          }
        }
      } else if (emptySince != null) {
        // Room occupied again — reset the countdown
        await bookingRef.update({'emptySince': FieldValue.delete()});
      }
    } catch (_) {}
  }

  Future<void> _writeAutomationCommand(
      String deviceId, String command) async {
    await _db.collection('automation').add({
      'deviceId': deviceId,
      'command': command,
      'triggeredBy': 'booking_scheduler',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createBooking({
    required String bookedBy,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    await _db.collection('bookings').add({
      'roomId': 'DK1',
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'bookedBy': bookedBy,
      'status': 'scheduled',
    });
  }

  Future<void> deleteBooking(String bookingId) async {
    await _db.collection('bookings').doc(bookingId).delete();
  }
}
