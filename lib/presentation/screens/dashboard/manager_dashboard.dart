import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';

// ── Manager ───────────────────────────────────────────────────────────────────
class ManagerDashboard extends ConsumerWidget {
  const ManagerDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Manager – ${user?.fullName.split(' ').first ?? ''}'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => context.push(AppRoutes.notifications)),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => context.push(AppRoutes.profile)),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _tile('Rooms & Beds', Icons.meeting_room_outlined, AppColors.primary, () => context.push(AppRoutes.hostels)),
        _tile('Residents', Icons.people_outline, AppColors.accent, () => context.push(AppRoutes.residents)),
        _tile('Monthly Rent Status', Icons.calendar_month_outlined, AppColors.success, () => context.push(AppRoutes.monthlyRent)),
        _tile('Collect Rent', Icons.payments_outlined, AppColors.warning, () => context.push(AppRoutes.rent)),
        _tile('Complaints', Icons.report_problem_outlined, AppColors.error, () => context.push(AppRoutes.complaints)),
        _tile('Notifications', Icons.notifications_outlined, AppColors.info, () => context.push(AppRoutes.notifications)),
      ]),
    );
  }
  Widget _tile(String label, IconData icon, Color color, VoidCallback onTap) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
      onTap: onTap,
    ),
  );
}

// ── Resident ──────────────────────────────────────────────────────────────────
class ResidentDashboard extends ConsumerWidget {
  const ResidentDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Hi, ${user?.fullName.split(' ').first ?? ''} 👋'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => context.push(AppRoutes.notifications)),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => context.push(AppRoutes.profile)),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (user != null)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('My Rent Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Text('View your payment history', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
                onPressed: () => context.push(AppRoutes.rentHistoryPath(user.id)),
                child: const Text('View My Rent History'),
              ),
            ]),
          ),
        _tile('Search Hostels', Icons.search, AppColors.primary, () => context.push(AppRoutes.search)),
        _tile('My Complaints', Icons.report_problem_outlined, AppColors.warning, () => context.push(AppRoutes.complaints)),
        _tile('Raise Complaint', Icons.add_circle_outline, AppColors.error, () => context.push(AppRoutes.addComplaint)),
        _tile('Notifications', Icons.notifications_outlined, AppColors.info, () => context.push(AppRoutes.notifications)),
        _tile('My Profile', Icons.person_outline, AppColors.textSecondary, () => context.push(AppRoutes.profile)),
      ]),
    );
  }
  Widget _tile(String label, IconData icon, Color color, VoidCallback onTap) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
      onTap: onTap,
    ),
  );
}

// ── Accountant ────────────────────────────────────────────────────────────────
class AccountantDashboard extends ConsumerWidget {
  const AccountantDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Accounts – ${user?.fullName.split(' ').first ?? ''}'),
        automaticallyImplyLeading: false,
        actions: [IconButton(icon: const Icon(Icons.person_outline), onPressed: () => context.push(AppRoutes.profile))],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _tile('Monthly Rent Status', Icons.calendar_month_outlined, AppColors.primary, () => context.push(AppRoutes.monthlyRent)),
        _tile('Rent Dashboard', Icons.payments_outlined, AppColors.success, () => context.push(AppRoutes.rent)),
        _tile('All Residents', Icons.people_outline, AppColors.accent, () => context.push(AppRoutes.residents)),
        _tile('Notifications', Icons.notifications_outlined, AppColors.info, () => context.push(AppRoutes.notifications)),
      ]),
    );
  }
  Widget _tile(String label, IconData icon, Color color, VoidCallback onTap) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color)),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
      onTap: onTap,
    ),
  );
}
