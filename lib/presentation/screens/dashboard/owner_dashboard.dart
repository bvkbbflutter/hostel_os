import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';
import 'package:hostel_os/presentation/providers/rent_provider.dart';
import 'package:hostel_os/presentation/widgets/common/stat_card.dart';
import 'package:hostel_os/presentation/widgets/rent/rent_status_badge.dart';

class OwnerDashboard extends ConsumerWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final userAsync = ref.watch(currentUserProvider);
    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) {
        if (user == null)
          return const Scaffold(body: Center(child: Text('No user')));
        return _DashboardBody(
          ownerId: user.id,
          ownerName: user.fullName,
          hostelId: user.hostelId ?? '',
        );
      },
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final String ownerId;
  final String ownerName;
  final String hostelId;
  const _DashboardBody({
    required this.ownerId,
    required this.ownerName,
    required this.hostelId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final hostelsAsync = ref.watch(ownerHostelsProvider(ownerId));

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()}, ${ownerName.split(' ').first} 👋',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text(
              'HostelOS',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(AppRoutes.profile),
          ),
          const SizedBox(width: 4),
        ],
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ownerHostelsProvider(ownerId)),
        child: CustomScrollView(
          slivers: [
            // ── Rent summary ─────────────────────────────────────────────────
            if (hostelId.isNotEmpty)
              SliverToBoxAdapter(child: _SummarySection(hostelId: hostelId)),

            // ── Rent banner ──────────────────────────────────────────────────
            if (hostelId.isNotEmpty) SliverToBoxAdapter(child: _RentBanner()),

            // ── Quick actions ────────────────────────────────────────────────
            SliverToBoxAdapter(child: _QuickActions(hostelId: hostelId)),

            // ── My hostels ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Hostels',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.hostels),
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),
            ),

            hostelsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (e, _) =>
                  SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
              data: (hostels) {
                if (hostels.isEmpty) {
                  return SliverToBoxAdapter(child: _EmptyState());
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _HostelCard(hostel: hostels[i]),
                    childCount: hostels.length,
                  ),
                );
              },
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

// ── Summary ──────────────────────────────────────────────────────────────────
class _SummarySection extends ConsumerWidget {
  final String hostelId;
  const _SummarySection({required this.hostelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final summaryAsync = ref.watch(rentSummaryProvider(hostelId));
    return summaryAsync.when(
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (s) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This Month',
              style: TextStyle(
                fontSize: 13,
                color: c.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Collected',
                    value: '₹${_fmt(s.totalCollected)}',
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.success,
                    bgColor: c.successLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Pending',
                    value: '₹${_fmt(s.totalPending)}',
                    icon: Icons.pending_outlined,
                    color: AppColors.warning,
                    bgColor: c.warningLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Paid',
                    value: '${s.paidCount}',
                    icon: Icons.check_circle_outline,
                    color: AppColors.success,
                    bgColor: c.successLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Overdue',
                    value: '${s.overdueCount}',
                    icon: Icons.warning_amber_outlined,
                    color: AppColors.error,
                    bgColor: c.errorLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

// ── Rent banner ───────────────────────────────────────────────────────────────
class _RentBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => context.push(AppRoutes.monthlyRent),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c.primary, c.primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Rent Status',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Track paid / pending / overdue for all residents',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final String hostelId;
  const _QuickActions({required this.hostelId});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final actions = [
      _QA(
        'Add Hostel',
        Icons.add_home,
        c.primary,
        () => context.push(AppRoutes.addHostel),
      ),
      _QA(
        'Add Room',
        Icons.add_to_queue,
        c.accent,
        hostelId.isNotEmpty
            ? () => context.push(AppRoutes.addRoomPath(hostelId))
            : null,
      ),
      _QA(
        'Add Resident',
        Icons.person_add_outlined,
        AppColors.success,
        () => context.push(AppRoutes.addResident),
      ),
      _QA(
        'Collect Rent',
        Icons.payments_outlined,
        AppColors.warning,
        () => context.push(AppRoutes.rent),
      ),
      _QA(
        'Monthly Rent',
        Icons.calendar_month,
        c.primary,
        () => context.push(AppRoutes.monthlyRent),
      ),
      _QA(
        'Complaints',
        Icons.report_problem_outlined,
        AppColors.error,
        () => context.push(AppRoutes.complaints),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: actions.map((a) => _QATile(qa: a)).toList(),
          ),
        ],
      ),
    );
  }
}

class _QA {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _QA(this.label, this.icon, this.color, this.onTap);
}

class _QATile extends StatelessWidget {
  final _QA qa;
  const _QATile({required this.qa});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return InkWell(
      onTap: qa.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: qa.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(qa.icon, color: qa.color, size: 22),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                qa.label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hostel card ───────────────────────────────────────────────────────────────
class _HostelCard extends StatelessWidget {
  final dynamic hostel;
  const _HostelCard({required this.hostel});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final occupancy = hostel.totalBeds > 0
        ? ((hostel.totalBeds - hostel.availableBeds) / hostel.totalBeds * 100)
              .round()
        : 0;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: () => context.push(AppRoutes.hostelDetailPath(hostel.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.primaryLight.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.apartment, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hostel.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${hostel.city}, ${hostel.state}',
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RentStatusBadge(
                    status: hostel.isVerified ? 'verified' : 'unverified',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _chip(
                    '${hostel.availableBeds} available',
                    AppColors.success,
                    c.successLight,
                  ),
                  const SizedBox(width: 8),
                  _chip(
                    '${hostel.totalBeds - hostel.availableBeds} occupied',
                    AppColors.error,
                    c.errorLight,
                  ),
                  const SizedBox(width: 8),
                  _chip('$occupancy% full', c.textSecondary, c.surfaceVariant),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: occupancy / 100,
                  backgroundColor: c.surfaceVariant,
                  color: occupancy > 80
                      ? AppColors.error
                      : occupancy > 50
                      ? AppColors.warning
                      : AppColors.success,
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color, Color bg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
    ),
  );
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.apartment_outlined, size: 80, color: c.textTertiary),
            const SizedBox(height: 20),
            const Text(
              'No Hostels Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first hostel to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => context.push(AppRoutes.addHostel),
              icon: const Icon(Icons.add),
              label: const Text('Add Your First Hostel'),
            ),
          ],
        ),
      ),
    );
  }
}
