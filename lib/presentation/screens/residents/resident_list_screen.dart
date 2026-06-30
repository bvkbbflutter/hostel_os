import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/resident_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/resident_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';
import 'package:hostel_os/presentation/widgets/common/hostel_picker_sheet.dart';
import 'package:intl/intl.dart';

class ResidentListScreen extends ConsumerStatefulWidget {
  const ResidentListScreen({super.key});

  @override
  ConsumerState<ResidentListScreen> createState() => _ResidentListScreenState();
}

class _ResidentListScreenState extends ConsumerState<ResidentListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Resolves which hostelId this screen should scope to:
  /// - Manager/Accountant/Maintenance/Leasing Exec: fixed to their own
  ///   `user.hostelId` (they only ever belong to one hostel).
  /// - Owner: comes from [selectedHostelIdProvider] — explicitly chosen via
  ///   the hostel picker, since an Owner can have many hostels and isn't
  ///   "assigned" to any single one.
  String? _resolveHostelId(WidgetRef ref, dynamic user) {
    if (user.role != 'owner' && (user.hostelId ?? '').isNotEmpty) {
      return user.hostelId as String;
    }
    return ref.watch(selectedHostelIdProvider);
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) return const Scaffold();

        final hostelId = _resolveHostelId(ref, user);
        final isOwner = user.role == 'owner';

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Residents'),
            actions: [
              if (isOwner) ...[
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: SelectedHostelChip(),
                ),
              ],
              IconButton(
                icon: const Icon(Icons.person_add_outlined),
                tooltip: 'Add Resident',
                onPressed: hostelId == null || hostelId.isEmpty
                    ? () => _promptHostelThenAdd(context)
                    : () => context.push(AppRoutes.addResidentWithHostel(hostelId)),
              ),
            ],
          ),
          body: (hostelId == null || hostelId.isEmpty)
              ? NoHostelSelectedState(
                  message: isOwner
                      ? 'Select a hostel to view its residents'
                      : 'No hostel assigned to your account yet',
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Search residents...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, _) {
                          final residentsAsync = ref.watch(residentsProvider(hostelId));
                          return residentsAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, _) => Center(child: Text('Error: $e')),
                            data: (residents) {
                              final filtered = _query.isEmpty
                                  ? residents
                                  : residents.where((r) {
                                      final q = _query.toLowerCase();
                                      return r.fullName.toLowerCase().contains(q) ||
                                          r.phone.contains(q) ||
                                          r.tenantId.toLowerCase().contains(q) ||
                                          r.roomId.toLowerCase().contains(q);
                                    }).toList();

                              if (filtered.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.people_outline, size: 64, color: AppColors.textTertiary),
                                      const SizedBox(height: 16),
                                      Text(_query.isEmpty ? 'No residents yet' : 'No results found',
                                          style: const TextStyle(fontWeight: FontWeight.w600)),
                                      if (_query.isEmpty) ...[
                                        const SizedBox(height: 8),
                                        ElevatedButton.icon(
                                          onPressed: () => context.push(AppRoutes.addResidentWithHostel(hostelId)),
                                          icon: const Icon(Icons.person_add),
                                          label: const Text('Add Resident'),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }

                              return ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: filtered.length,
                                itemBuilder: (ctx, i) => _ResidentCard(resident: filtered[i]),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _promptHostelThenAdd(BuildContext context) async {
    final picked = await HostelPickerSheet.show(context);
    if (picked == true && context.mounted) {
      final hostelId = ref.read(selectedHostelIdProvider);
      if (hostelId != null) {
        context.push(AppRoutes.addResidentWithHostel(hostelId));
      }
    }
  }
}

class _ResidentCard extends StatelessWidget {
  final ResidentEntity resident;
  const _ResidentCard({required this.resident});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final daysStayed = DateTime.now().difference(resident.checkInDate).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.push(AppRoutes.residentDetailPath(resident.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryLight.withOpacity(0.3),
                backgroundImage: resident.photoUrl != null ? NetworkImage(resident.photoUrl!) : null,
                child: resident.photoUrl == null
                    ? Text(
                        resident.fullName.isNotEmpty ? resident.fullName[0].toUpperCase() : '?',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.primary),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(resident.fullName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(resident.tenantId, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(resident.phone, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.bed_outlined, size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text('$daysStayed days', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(width: 10),
                        const Icon(Icons.currency_rupee, size: 12, color: AppColors.textTertiary),
                        Text(fmt.format(resident.monthlyRent), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.payments_outlined, color: AppColors.primary),
                    tooltip: 'Collect Rent',
                    onPressed: () => context.push(AppRoutes.rentCollectionPath(resident.id)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history, color: AppColors.textSecondary),
                    tooltip: 'Rent History',
                    onPressed: () => context.push(AppRoutes.rentHistoryPath(resident.id)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
