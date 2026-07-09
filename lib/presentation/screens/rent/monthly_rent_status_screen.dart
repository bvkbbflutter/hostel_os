import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/rent_record_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/rent_provider.dart';
import 'package:hostel_os/presentation/widgets/rent/rent_status_badge.dart';
import 'package:intl/intl.dart';

class MonthlyRentStatusScreen extends ConsumerStatefulWidget {
  const MonthlyRentStatusScreen({super.key});

  @override
  ConsumerState<MonthlyRentStatusScreen> createState() => _MonthlyRentStatusScreenState();
}

class _MonthlyRentStatusScreenState extends ConsumerState<MonthlyRentStatusScreen> {
  late DateTime _selectedMonth;
  String _filterStatus = 'all'; // all, paid, pending, overdue, partial

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  String get _monthKey =>
      '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';

  void _prevMonth() {
    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1));
  }

  void _nextMonth() {
    final now = DateTime.now();
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => _selectedMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) return const Scaffold();
        final hostelId = user.hostelId ?? '';

        final recordsAsync = ref.watch(monthlyRentStatusProvider(
          MonthlyRentFilter(hostelId: hostelId, monthKey: _monthKey),
        ));

        return Scaffold(
          backgroundColor: c.background,
          appBar: AppBar(
            title: const Text('Monthly Rent Status'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(monthlyRentStatusProvider),
              ),
            ],
          ),
          body: Column(
            children: [
              // Month Selector
              _MonthSelector(
                selectedMonth: _selectedMonth,
                onPrev: _prevMonth,
                onNext: _nextMonth,
              ),

              // Filter Chips
              _FilterChips(
                selected: _filterStatus,
                onSelected: (s) => setState(() => _filterStatus = s),
              ),

              // Records List
              Expanded(
                child: recordsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (records) {
                    // Summary header
                    final filtered = _filterStatus == 'all'
                        ? records
                        : records.where((r) => r.status == _filterStatus).toList();

                    if (records.isEmpty) {
                      return _EmptyRentState(
                        monthKey: _monthKey,
                        hostelId: hostelId,
                        month: _selectedMonth.month,
                        year: _selectedMonth.year,
                      );
                    }

                    return Column(
                      children: [
                        _RentSummaryBar(records: records),
                        Expanded(
                          child: filtered.isEmpty
                              ? const Center(child: Text('No records for this filter'))
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  itemCount: filtered.length,
                                  itemBuilder: (ctx, i) => _RentRecordCard(
                                    record: filtered[i],
                                    onCollect: () => context.push(
                                      AppRoutes.rentCollectionPath(filtered[i].residentId),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          // Generate records FAB (for manager/owner)
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _generateMonthRecords(hostelId),
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Generate Records'),
            backgroundColor: c.primary,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }

  Future<void> _generateMonthRecords(String hostelId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Generate Rent Records'),
        content: Text(
          'This will create rent records for all active residents for '
          '${DateFormat('MMMM yyyy').format(_selectedMonth)}.\n\n'
          'Existing records will not be overwritten.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Generate')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(rentNotifierProvider.notifier).generateMonthlyRentRecords(
          hostelId: hostelId,
          month: _selectedMonth.month,
          year: _selectedMonth.year,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rent records generated!'), backgroundColor: AppColors.success),
      );
    }
  }
}

// ─── Month Selector Widget ───
class _MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthSelector({required this.selectedMonth, required this.onPrev, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final isCurrentMonth = selectedMonth.year == DateTime.now().year &&
        selectedMonth.month == DateTime.now().month;

    return Container(
      color: c.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left),
            style: IconButton.styleFrom(backgroundColor: c.surfaceVariant),
          ),
          Column(
            children: [
              Text(
                DateFormat('MMMM yyyy').format(selectedMonth),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              if (isCurrentMonth)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.primaryLight.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('Current Month',
                      style: TextStyle(fontSize: 11, color: c.primary, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          IconButton(
            onPressed: isCurrentMonth ? null : onNext,
            icon: const Icon(Icons.chevron_right),
            style: IconButton.styleFrom(
              backgroundColor: isCurrentMonth ? c.border : c.surfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Chips ───
class _FilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _FilterChips({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final filters = [
      ('all', 'All'),
      ('paid', 'Paid'),
      ('pending', 'Pending'),
      ('overdue', 'Overdue'),
      ('partial', 'Partial'),
    ];

    return Container(
      color: c.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: filters.map((f) {
            final isSelected = selected == f.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(f.$2),
                selected: isSelected,
                onSelected: (_) => onSelected(f.$1),
                selectedColor: c.primaryLight.withOpacity(0.4),
                checkmarkColor: c.primary,
                labelStyle: TextStyle(
                  color: isSelected ? c.primary : c.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─── Summary Bar ───
class _RentSummaryBar extends StatelessWidget {
  final List<RentRecordEntity> records;
  const _RentSummaryBar({required this.records});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final summary = RentSummary.fromRecords(records);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          _SummaryItem('Total', '${records.length}', c.textPrimary),
          _Divider(),
          _SummaryItem('Paid', '${summary.paidCount}', AppColors.rentPaid),
          _Divider(),
          _SummaryItem('Pending', '${summary.pendingCount}', AppColors.rentPending),
          _Divider(),
          _SummaryItem('Overdue', '${summary.overdueCount}', AppColors.rentOverdue),
          _Divider(),
          _SummaryItem('Partial', '${summary.partialCount}', AppColors.rentPartial),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Container(width: 1, height: 32, color: c.border);
  }
}

// ─── Rent Record Card ───
class _RentRecordCard extends StatelessWidget {
  final RentRecordEntity record;
  final VoidCallback onCollect;
  const _RentRecordCard({required this.record, required this.onCollect});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final currencyFmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: c.primaryLight.withOpacity(0.3),
                  child: Text(
                    record.residentName.isNotEmpty ? record.residentName[0].toUpperCase() : '?',
                    style: TextStyle(fontWeight: FontWeight.w700, color: c.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.residentName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text('${record.roomNumber} · ${record.bedNumber}',
                          style: TextStyle(color: c.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                RentStatusBadge(status: record.status),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _AmountItem('Total', currencyFmt.format(record.totalAmount), c.textPrimary),
                _AmountItem('Paid', currencyFmt.format(record.amountPaid), AppColors.rentPaid),
                _AmountItem('Balance', currencyFmt.format(record.balanceDue),
                    record.balanceDue > 0 ? AppColors.rentOverdue : AppColors.rentPaid),
              ],
            ),
            if (record.isLate) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.errorLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 14, color: AppColors.error),
                    const SizedBox(width: 6),
                    Text('${record.daysOverdue} days overdue',
                        style: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
            if (record.paidDate != null) ...[
              const SizedBox(height: 6),
              Text(
                'Paid on ${DateFormat('dd MMM yyyy').format(record.paidDate!)}${record.paymentMethod != null ? ' via ${record.paymentMethod}' : ''}',
                style: TextStyle(color: c.textSecondary, fontSize: 12),
              ),
            ],
            // Collect button for unpaid
            if (!record.isPaid && !record.isWaived) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onCollect,
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(record.isPartiallyPaid
                      ? 'Collect Balance (${currencyFmt.format(record.balanceDue)})'
                      : 'Collect Rent'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: record.isOverdue ? AppColors.error : c.primary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _AmountItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
        ],
      ),
    );
  }
}

// ─── Empty State ───
class _EmptyRentState extends ConsumerWidget {
  final String monthKey;
  final String hostelId;
  final int month;
  final int year;

  const _EmptyRentState({
    required this.monthKey,
    required this.hostelId,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 72, color: c.textTertiary),
            const SizedBox(height: 16),
            const Text('No Rent Records', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'No rent records found for this month.\nGenerate records for all active residents.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await ref.read(rentNotifierProvider.notifier).generateMonthlyRentRecords(
                      hostelId: hostelId,
                      month: month,
                      year: year,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Records generated!'), backgroundColor: AppColors.success),
                  );
                }
              },
              icon: const Icon(Icons.auto_fix_high),
              label: const Text('Generate Records Now'),
            ),
          ],
        ),
      ),
    );
  }
}
