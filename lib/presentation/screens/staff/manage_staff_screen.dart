import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/user_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';
import 'package:hostel_os/presentation/widgets/common/hostel_picker_sheet.dart';

/// Owner-only screen listing every staff member (Manager, Accountant,
/// Maintenance, Leasing Executive) assigned to the currently selected
/// hostel, with an entry point to create new staff accounts.
class ManageStaffScreen extends ConsumerWidget {
  const ManageStaffScreen({super.key});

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

        if (!user.isOwner) {
          return Scaffold(
            appBar: AppBar(title: const Text('Staff')),
            body: Center(
              child: Text(
                'Only the hostel owner can manage staff accounts.',
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          );
        }

        final hostelId = ref.watch(selectedHostelIdProvider);
        final hostelName = ref.watch(selectedHostelNameProvider);

        return Scaffold(
          backgroundColor: c.background,
          appBar: AppBar(
            title: const Text('Staff & Managers'),
            actions: [
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: SelectedHostelChip(),
              ),
              IconButton(
                icon: const Icon(Icons.person_add_alt_1_outlined),
                tooltip: 'Add Staff',
                onPressed: (hostelId == null || hostelId.isEmpty)
                    ? () => _promptHostelThenAdd(context, ref)
                    : () =>
                          context.push(AppRoutes.addStaffWithHostel(hostelId)),
              ),
            ],
          ),
          body: (hostelId == null || hostelId.isEmpty)
              ? NoHostelSelectedState(
                  message: 'Select a hostel to manage its staff',
                )
              : _StaffList(hostelId: hostelId, hostelName: hostelName ?? ''),
        );
      },
    );
  }

  Future<void> _promptHostelThenAdd(BuildContext context, WidgetRef ref) async {
    final picked = await HostelPickerSheet.show(context);
    if (picked == true && context.mounted) {
      final hostelId = ref.read(selectedHostelIdProvider);
      if (hostelId != null) {
        context.push(AppRoutes.addStaffWithHostel(hostelId));
      }
    }
  }
}

class _StaffList extends ConsumerWidget {
  final String hostelId;
  final String hostelName;
  const _StaffList({required this.hostelId, required this.hostelName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final staffAsync = ref.watch(hostelStaffProvider(hostelId));

    return staffAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (staff) {
        if (staff.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.badge_outlined, size: 72, color: c.textTertiary),
                  const SizedBox(height: 16),
                  const Text(
                    'No staff added yet',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add managers, accountants, or maintenance staff for $hostelName.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () =>
                        context.push(AppRoutes.addStaffWithHostel(hostelId)),
                    icon: const Icon(Icons.person_add_alt_1_outlined),
                    label: const Text('Add Staff'),
                  ),
                ],
              ),
            ),
          );
        }

        // Group by role for a clearer overview.
        final grouped = <String, List<UserEntity>>{};
        for (final s in staff) {
          grouped.putIfAbsent(s.role, () => []).add(s);
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Text(
                    _roleLabel(entry.key),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.textSecondary,
                    ),
                  ),
                ),
                ...entry.value.map(
                  (staffMember) => _StaffCard(user: staffMember),
                ),
                const SizedBox(height: 8),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case AppConstants.roleManager:
        return 'MANAGERS';
      case AppConstants.roleAccountant:
        return 'ACCOUNTANTS';
      case AppConstants.roleMaintenance:
        return 'MAINTENANCE STAFF';
      case AppConstants.roleLeasingExec:
        return 'LEASING EXECUTIVES';
      default:
        return role.toUpperCase();
    }
  }
}

class _StaffCard extends ConsumerWidget {
  final UserEntity user;
  const _StaffCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final roleColor = _roleColor(user.role, c);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: roleColor.withOpacity(0.15),
          child: Text(
            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
            style: TextStyle(fontWeight: FontWeight.w800, color: roleColor),
          ),
        ),
        title: Text(
          user.fullName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.phone, style: const TextStyle(fontSize: 12)),
            Text(
              user.email,
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: c.textTertiary),
          onSelected: (value) => _handleAction(context, ref, value),
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: user.isActive ? 'deactivate' : 'activate',
              child: Text(user.isActive ? 'Deactivate' : 'Activate'),
            ),
            const PopupMenuItem(
              value: 'remove',
              child: Text('Remove from Hostel'),
            ),
          ],
        ),
      ),
    );
  }

  Color _roleColor(String role, AppColorScheme c) {
    switch (role) {
      case AppConstants.roleManager:
        return c.primary;
      case AppConstants.roleAccountant:
        return AppColors.success;
      case AppConstants.roleMaintenance:
        return AppColors.warning;
      case AppConstants.roleLeasingExec:
        return c.info;
      default:
        return c.textSecondary;
    }
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    final db = FirebaseFirestore.instance;

    if (action == 'activate' || action == 'deactivate') {
      await db.collection(AppConstants.usersCol).doc(user.id).update({
        'isActive': action == 'activate',
      });
      return;
    }

    if (action == 'remove') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Remove Staff Member?'),
          content: Text(
            'This removes ${user.fullName} from this hostel. Their account will stay, but they will lose access here.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await db.collection(AppConstants.usersCol).doc(user.id).update({
          'hostelId': null,
          'isActive': false,
        });
      }
    }
  }
}
