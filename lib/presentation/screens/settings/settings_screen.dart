import 'package:flutter/material.dart';
import 'package:hostel_os/core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _Section('Rent Settings', [
          _SettingTile(Icons.calendar_today_outlined, 'Default Rent Due Day', '5th of every month', () {}),
          _SettingTile(Icons.notifications_outlined, 'Reminder Days Before Due', '5 days', () {}),
        ]),
        _Section('Notifications', [
          SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Rent Due Reminders')),
          SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Overdue Alerts')),
          SwitchListTile(value: true, onChanged: (_) {}, title: const Text('New Complaints')),
          SwitchListTile(value: false, onChanged: (_) {}, title: const Text('Payment Confirmations')),
        ]),
        _Section('App', [
          _SettingTile(Icons.info_outline, 'Version', '1.0.0', () {}),
          _SettingTile(Icons.description_outlined, 'Privacy Policy', '', () {}),
          _SettingTile(Icons.gavel_outlined, 'Terms of Service', '', () {}),
        ]),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final String title; final List<Widget> children;
  const _Section(this.title, this.children);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
    ),
    Card(margin: EdgeInsets.zero, child: Column(children: children)),
    const SizedBox(height: 16),
  ]);
}

class _SettingTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _SettingTile(this.icon, this.title, this.subtitle, this.onTap);
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.primary),
    title: Text(title),
    subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
    onTap: onTap,
  );
}
