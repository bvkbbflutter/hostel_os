import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/rent_provider.dart';
import 'package:hostel_os/presentation/widgets/rent/rent_status_badge.dart';
import 'package:intl/intl.dart';

class RentHistoryScreen extends ConsumerWidget {
  final String residentId;
  const RentHistoryScreen({super.key, required this.residentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final historyAsync = ref.watch(residentRentHistoryProvider(residentId));
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: const Text('Rent History')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (records) {
          if (records.isEmpty) {
            return const Center(child: Text('No rent records found'));
          }

          final totalPaid = records.fold(0.0, (s, r) => s + r.amountPaid);
          final totalDue = records.fold(0.0, (s, r) => s + r.balanceDue);

          return Column(
            children: [
              // Summary banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: c.surface,
                child: Row(
                  children: [
                    Expanded(
                      child: _StatItem('Total Paid', fmt.format(totalPaid), AppColors.success),
                    ),
                    Container(width: 1, height: 40, color: c.border),
                    Expanded(
                      child: _StatItem('Total Due', fmt.format(totalDue),
                          totalDue > 0 ? AppColors.error : AppColors.success),
                    ),
                    Container(width: 1, height: 40, color: c.border),
                    Expanded(
                      child: _StatItem('Months', '${records.length}', c.primary),
                    ),
                  ],
                ),
              ),
              // Records list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final r = records[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.monthLabel,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                    const SizedBox(height: 2),
                                    Text('Due: ${DateFormat('dd MMM yyyy').format(r.dueDate)}',
                                        style: TextStyle(color: c.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ),
                              RentStatusBadge(status: r.status),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              _AmountCol('Rent', fmt.format(r.rentAmount)),
                              if (r.maintenanceCharges > 0)
                                _AmountCol('Maint.', fmt.format(r.maintenanceCharges)),
                              if (r.electricityCharges > 0)
                                _AmountCol('Elec.', fmt.format(r.electricityCharges)),
                              _AmountCol('Total', fmt.format(r.totalAmount), bold: true),
                              _AmountCol('Paid', fmt.format(r.amountPaid),
                                  color: AppColors.success, bold: true),
                              if (r.balanceDue > 0)
                                _AmountCol('Due', fmt.format(r.balanceDue),
                                    color: AppColors.error, bold: true),
                            ],
                          ),
                          if (r.paidDate != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.check_circle, size: 14, color: AppColors.success),
                                const SizedBox(width: 6),
                                Text(
                                  'Paid on ${DateFormat('dd MMM yyyy').format(r.paidDate!)}${r.paymentMethod != null ? ' via ${r.paymentMethod}' : ''}',
                                  style: const TextStyle(color: AppColors.success, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                          if (r.receiptNumber != null) ...[
                            const SizedBox(height: 4),
                            Text('Receipt: ${r.receiptNumber}',
                                style: TextStyle(color: c.textTertiary, fontSize: 11)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: c.textSecondary)),
      ],
    );
  }
}

class _AmountCol extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool bold;
  const _AmountCol(this.label, this.value, {this.color, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
                  fontSize: 13,
                  color: color ?? c.textPrimary)),
          Text(label, style: TextStyle(fontSize: 10, color: c.textSecondary)),
        ],
      ),
    );
  }
}
