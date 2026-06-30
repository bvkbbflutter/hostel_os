import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hostel_os/core/constants/app_constants.dart';

/// RentReminderService
/// Checks all active rent records and schedules local notifications
/// for upcoming due dates and overdue rents.
class RentReminderService {
  RentReminderService._();

  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _notifications.initialize(settings);
  }

  /// Call this daily (via background task or on app launch) to refresh reminders
  static Future<void> scheduleRentReminders({required String hostelId}) async {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final snap = await FirebaseFirestore.instance
        .collection(AppConstants.rentRecordsCol)
        .where('hostelId', isEqualTo: hostelId)
        .where('monthKey', isEqualTo: monthKey)
        .where('status', whereIn: ['pending', 'overdue', 'partial'])
        .get();

    for (final doc in snap.docs) {
      final data = doc.data();
      final dueDate = (data['dueDate'] as Timestamp).toDate();
      final residentName = data['residentName'] as String? ?? 'Resident';
      final balanceDue = (data['balanceDue'] as num?)?.toDouble() ?? 0;
      final recordId = doc.id;
      final daysUntilDue = dueDate.difference(now).inDays;

      if (daysUntilDue <= AppConstants.reminderDaysBefore && daysUntilDue >= 0) {
        // Upcoming reminder
        await _showNotification(
          id: recordId.hashCode,
          title: '🔔 Rent Due in $daysUntilDue days',
          body: '$residentName – ₹${balanceDue.toStringAsFixed(0)} due on ${_formatDate(dueDate)}',
          payload: 'rent_due:$recordId',
        );

        // Mark reminder as sent in Firestore
        await doc.reference.update({
          'reminderSentAt': Timestamp.fromDate(now),
          'reminderCount': FieldValue.increment(1),
        });
      } else if (dueDate.isBefore(now)) {
        // Overdue notification
        final daysOverdue = now.difference(dueDate).inDays;
        await _showNotification(
          id: recordId.hashCode + 10000,
          title: '⚠️ Rent Overdue – $daysOverdue days',
          body: '$residentName – ₹${balanceDue.toStringAsFixed(0)} was due on ${_formatDate(dueDate)}',
          payload: 'rent_overdue:$recordId',
        );
      }
    }
  }

  /// Show immediate notification for a specific event
  static Future<void> showRentPaidNotification({
    required String residentName,
    required double amount,
    required String receiptNumber,
  }) async {
    await _showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '✅ Rent Received',
      body: '$residentName paid ₹${amount.toStringAsFixed(0)} · $receiptNumber',
      payload: 'rent_paid',
    );
  }

  static Future<void> showRentGeneratedNotification({required int count}) async {
    await _showNotification(
      id: 99999,
      title: '📋 Monthly Rent Records Generated',
      body: '$count rent records created for this month',
      payload: 'rent_generated',
    );
  }

  static Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'hostel_os_rent',
      'Rent Notifications',
      channelDescription: 'Rent due reminders and payment alerts',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _notifications.show(id, title, body, details, payload: payload);
  }

  static String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  /// Cancel all scheduled notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
