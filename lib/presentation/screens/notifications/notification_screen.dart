import 'package:flutter/material.dart';
import 'package:hostel_os/core/theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final notifications = [
      _NotifData('Rent Due Reminder', 'Room 101 – Bed-1 rent due in 3 days', Icons.payments_outlined, AppColors.warning, '2 hours ago'),
      _NotifData('Payment Received', 'Arjun Sharma paid ₹8,500 for January', Icons.check_circle_outline, AppColors.success, '1 day ago'),
      _NotifData('New Complaint', 'Complaint raised: Electrical issue in Room 203', Icons.report_problem_outlined, AppColors.error, '2 days ago'),
      _NotifData('Rent Overdue', 'Room 102 – Bed-2 rent is 7 days overdue', Icons.warning_amber_outlined, AppColors.error, '3 days ago'),
      _NotifData('Check-in', 'Priya Patel checked in to Room 104 – Bed-3', Icons.person_add_outlined, c.primary, '5 days ago'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [TextButton(onPressed: () {}, child: const Text('Clear All'))],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, i) {
          final n = notifications[i];
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: n.color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(n.icon, color: n.color, size: 22),
            ),
            title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.subtitle, style: const TextStyle(fontSize: 13)),
              Text(n.time, style: TextStyle(fontSize: 11, color: c.textTertiary)),
            ]),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}

class _NotifData {
  final String title, subtitle, time;
  final IconData icon;
  final Color color;
  const _NotifData(this.title, this.subtitle, this.icon, this.color, this.time);
}
