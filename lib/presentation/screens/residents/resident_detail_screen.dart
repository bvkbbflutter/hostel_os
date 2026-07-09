import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/resident_entity.dart';
import 'package:hostel_os/presentation/providers/resident_provider.dart';
import 'package:intl/intl.dart';

class ResidentDetailScreen extends ConsumerWidget {
  final String residentId;
  const ResidentDetailScreen({super.key, required this.residentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final residentAsync = ref.watch(residentDetailProvider(residentId));

    return Scaffold(
      backgroundColor: c.background,
      body: residentAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
        data: (resident) {
          if (resident == null)
            return const Scaffold(body: Center(child: Text('Not found')));
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    resident.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [c.primary, c.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        backgroundImage: resident.photoUrl != null
                            ? NetworkImage(resident.photoUrl!)
                            : null,
                        child: resident.photoUrl == null
                            ? Text(
                                resident.fullName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.payments_outlined,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        context.push(AppRoutes.rentCollectionPath(residentId)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history, color: Colors.white),
                    onPressed: () =>
                        context.push(AppRoutes.rentHistoryPath(residentId)),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Tenant ID card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.primaryLight.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.primaryLight),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.badge_outlined, color: c.primary),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tenant ID',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                                Text(
                                  resident.tenantId,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: c.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Info rows
                      _InfoCard('Contact', [
                        _InfoRow(Icons.phone_outlined, 'Phone', resident.phone),
                        if (resident.alternatePhone != null &&
                            resident.alternatePhone!.isNotEmpty)
                          _InfoRow(
                            Icons.phone_outlined,
                            'Alt. Phone',
                            resident.alternatePhone!,
                          ),
                        _InfoRow(Icons.email_outlined, 'Email', resident.email),
                      ]),
                      _InfoCard('Stay Details', [
                        _InfoRow(
                          Icons.meeting_room_outlined,
                          'Room',
                          resident.roomId,
                        ),
                        _InfoRow(Icons.bed_outlined, 'Bed', resident.bedId),
                        _InfoRow(
                          Icons.calendar_today_outlined,
                          'Check-in',
                          DateFormat(
                            'dd MMM yyyy',
                          ).format(resident.checkInDate),
                        ),
                        _InfoRow(
                          Icons.access_time,
                          'Duration',
                          '${DateTime.now().difference(resident.checkInDate).inDays} days',
                        ),
                        _InfoRow(
                          Icons.work_outline,
                          'Occupation',
                          resident.occupation,
                        ),
                        if (resident.companyOrCollege != null)
                          _InfoRow(
                            Icons.business_outlined,
                            'Institute',
                            resident.companyOrCollege!,
                          ),
                      ]),
                      _InfoCard('Rent Details', [
                        _InfoRow(
                          Icons.currency_rupee,
                          'Monthly Rent',
                          '₹${resident.monthlyRent.toStringAsFixed(0)}',
                        ),
                        _InfoRow(
                          Icons.security,
                          'Security Deposit',
                          '₹${resident.securityDeposit.toStringAsFixed(0)}',
                        ),
                        _InfoRow(
                          Icons.calendar_month_outlined,
                          'Due Day',
                          '${_ordinal(resident.rentDueDay)} of every month',
                        ),
                      ]),
                      if (resident.emergencyContactName != null) ...[
                        _InfoCard('Emergency Contact', [
                          _InfoRow(
                            Icons.person_outline,
                            'Name',
                            resident.emergencyContactName!,
                          ),
                          if (resident.emergencyContactPhone != null)
                            _InfoRow(
                              Icons.phone_outlined,
                              'Phone',
                              resident.emergencyContactPhone!,
                            ),
                        ]),
                      ],

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.push(
                                AppRoutes.rentHistoryPath(residentId),
                              ),
                              icon: const Icon(Icons.history),
                              label: const Text('Rent History'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => context.push(
                                AppRoutes.rentCollectionPath(residentId),
                              ),
                              icon: const Icon(Icons.payments_outlined),
                              label: const Text('Collect Rent'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Checkout button
                      if (resident.isActive)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _confirmCheckout(context, ref, resident),
                            icon: const Icon(
                              Icons.logout,
                              color: AppColors.error,
                            ),
                            label: const Text(
                              'Check Out Resident',
                              style: TextStyle(color: AppColors.error),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.error),
                            ),
                          ),
                        ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _ordinal(int n) {
    if (n == 1) return '1st';
    if (n == 2) return '2nd';
    if (n == 3) return '3rd';
    return '${n}th';
  }

  Future<void> _confirmCheckout(
    BuildContext context,
    WidgetRef ref,
    ResidentEntity resident,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Check Out Resident?'),
        content: Text(
          'This will free up bed ${resident.bedId} and mark ${resident.fullName} as checked out.\n\nMake sure all dues are cleared before checkout.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Check Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await ref
        .read(residentNotifierProvider.notifier)
        .checkOutResident(
          residentId: resident.id,
          hostelId: resident.hostelId,
          roomId: resident.roomId,
          bedId: resident.bedId,
        );

    if (context.mounted) context.pop();
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> rows;
  const _InfoCard(this.title, this.rows);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: c.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.textTertiary),
          const SizedBox(width: 10),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
