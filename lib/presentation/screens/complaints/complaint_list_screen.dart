import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ComplaintListScreen extends ConsumerWidget {
  const ComplaintListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);

    final userAsync = ref.watch(currentUserProvider);
    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) return const Scaffold();
        return Scaffold(
          appBar: AppBar(title: const Text('Complaints')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push(AppRoutes.addComplaint),
            icon: const Icon(Icons.add),
            label: const Text('Raise Complaint'),
            backgroundColor: c.primary,
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('complaints')
                .where(
                  user.isResident ? 'residentId' : 'hostelId',
                  isEqualTo: user.isResident ? user.id : user.hostelId,
                )
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty)
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.report_problem_outlined,
                        size: 64,
                        color: c.textTertiary,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No complaints',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'All quiet here!',
                        style: TextStyle(color: c.textSecondary),
                      ),
                    ],
                  ),
                );
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (ctx, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final status = data['status'] ?? 'open';
                  final priority = data['priority'] ?? 'medium';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _priorityColor(
                          priority,
                          c,
                        ).withOpacity(0.2),
                        child: Icon(
                          _categoryIcon(data['category'] ?? 'other'),
                          color: _priorityColor(priority, c),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        data['title'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['description'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _Badge(
                                status,
                                _statusColor(status, c),
                                _statusBg(status, c),
                              ),
                              const SizedBox(width: 6),
                              _Badge(
                                priority,
                                _priorityColor(priority, c),
                                _priorityColor(priority, c).withOpacity(0.1),
                              ),
                            ],
                          ),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Color _priorityColor(String p, AppColorScheme c) {
    switch (p) {
      case 'urgent':
        return AppColors.error;
      case 'high':
        return AppColors.warning;
      case 'low':
        return AppColors.success;
      default:
        return c.info;
    }
  }

  Color _statusColor(String s, AppColorScheme c) {
    switch (s) {
      case 'resolved':
      case 'closed':
        return AppColors.success;
      case 'in_progress':
        return c.info;
      default:
        return AppColors.warning;
    }
  }

  Color _statusBg(String s, AppColorScheme c) =>
      _statusColor(s, c).withOpacity(0.1);
  IconData _categoryIcon(String c) {
    switch (c) {
      case 'electrical':
        return Icons.electric_bolt;
      case 'plumbing':
        return Icons.plumbing;
      case 'cleaning':
        return Icons.cleaning_services;
      case 'internet':
        return Icons.wifi_off;
      case 'furniture':
        return Icons.chair;
      case 'food':
        return Icons.restaurant;
      default:
        return Icons.report_problem_outlined;
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color, bg;
  const _Badge(this.label, this.color, this.bg);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700),
    ),
  );
}
