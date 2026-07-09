import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/rent_record_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/rent_provider.dart';
import 'package:hostel_os/presentation/widgets/rent/rent_status_badge.dart';
import 'package:intl/intl.dart';

class RentCollectionScreen extends ConsumerStatefulWidget {
  final String residentId;
  const RentCollectionScreen({super.key, required this.residentId});

  @override
  ConsumerState<RentCollectionScreen> createState() => _RentCollectionScreenState();
}

class _RentCollectionScreenState extends ConsumerState<RentCollectionScreen> {
  final _amountCtrl = TextEditingController();
  final _txnCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'cash';
  RentRecordEntity? _selectedRecord;

  final _methods = ['cash', 'upi', 'bank_transfer', 'card', 'online'];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _txnCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final historyAsync = ref.watch(residentRentHistoryProvider(widget.residentId));
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: const Text('Collect Rent')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (records) {
          // Filter unpaid records
          final unpaid = records.where((r) => !r.isPaid && !r.isWaived).toList();

          return CustomScrollView(
            slivers: [
              // Unpaid records picker
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select Month to Collect',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 10),
                      if (unpaid.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: c.successLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle, color: AppColors.success),
                              SizedBox(width: 12),
                              Text('All rents are paid!',
                                  style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        )
                      else
                        ...unpaid.map((r) => _RentRecordTile(
                              record: r,
                              isSelected: _selectedRecord?.id == r.id,
                              onTap: () {
                                setState(() {
                                  _selectedRecord = r;
                                  _amountCtrl.text = r.balanceDue.toStringAsFixed(0);
                                });
                              },
                            )),
                    ],
                  ),
                ),
              ),

              // Payment form
              if (_selectedRecord != null)
                SliverToBoxAdapter(
                  child: _PaymentForm(
                    record: _selectedRecord!,
                    amountCtrl: _amountCtrl,
                    txnCtrl: _txnCtrl,
                    notesCtrl: _notesCtrl,
                    paymentMethod: _paymentMethod,
                    methods: _methods,
                    onMethodChanged: (m) => setState(() => _paymentMethod = m),
                    onSubmit: () => _submit(userAsync.valueOrNull?.id ?? ''),
                    isLoading: ref.watch(rentNotifierProvider).isLoading,
                  ),
                ),

              // Full history
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text('Payment History',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _HistoryTile(record: records[i]),
                  childCount: records.length,
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submit(String collectedBy) async {
    if (_selectedRecord == null) return;
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid amount'), backgroundColor: AppColors.error),
      );
      return;
    }

    await ref.read(rentNotifierProvider.notifier).markRentPaid(
          recordId: _selectedRecord!.id,
          amountPaid: amount,
          paymentMethod: _paymentMethod,
          transactionId: _txnCtrl.text.trim().isEmpty ? null : _txnCtrl.text.trim(),
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          collectedBy: collectedBy,
        );

    if (mounted) {
      setState(() => _selectedRecord = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded successfully!'), backgroundColor: AppColors.success),
      );
    }
  }
}

class _RentRecordTile extends StatelessWidget {
  final RentRecordEntity record;
  final bool isSelected;
  final VoidCallback onTap;
  const _RentRecordTile({required this.record, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? c.primaryLight.withOpacity(0.2) : c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? c.primary : c.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.monthLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Due: ${DateFormat('dd MMM').format(record.dueDate)}',
                      style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fmt.format(record.balanceDue),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.error)),
                RentStatusBadge(status: record.status),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle, color: c.primary),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentForm extends StatelessWidget {
  final RentRecordEntity record;
  final TextEditingController amountCtrl;
  final TextEditingController txnCtrl;
  final TextEditingController notesCtrl;
  final String paymentMethod;
  final List<String> methods;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onSubmit;
  final bool isLoading;

  const _PaymentForm({
    required this.record,
    required this.amountCtrl,
    required this.txnCtrl,
    required this.notesCtrl,
    required this.paymentMethod,
    required this.methods,
    required this.onMethodChanged,
    required this.onSubmit,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, color: c.primary),
              const SizedBox(width: 8),
              Text('Record Payment – ${record.monthLabel}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const Divider(height: 24),

          // Balance info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Balance Due: ${fmt.format(record.balanceDue)}',
                  style: TextStyle(color: c.textSecondary)),
              Text('Total: ${fmt.format(record.totalAmount)}',
                  style: TextStyle(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: 14),

          // Amount field
          TextFormField(
            controller: amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount Received (₹)',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 12),

          // Payment Method
          DropdownButtonFormField<String>(
            value: paymentMethod,
            decoration: const InputDecoration(
              labelText: 'Payment Method',
              prefixIcon: Icon(Icons.payment),
            ),
            items: methods.map((m) => DropdownMenuItem(
              value: m,
              child: Text(m.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ')),
            )).toList(),
            onChanged: (v) => onMethodChanged(v!),
          ),
          const SizedBox(height: 12),

          // Transaction ID (optional)
          TextFormField(
            controller: txnCtrl,
            decoration: const InputDecoration(
              labelText: 'Transaction ID (optional)',
              prefixIcon: Icon(Icons.tag),
            ),
          ),
          const SizedBox(height: 12),

          // Notes
          TextFormField(
            controller: notesCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              prefixIcon: Icon(Icons.note_outlined),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onSubmit,
              icon: isLoading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.check),
              label: const Text('Confirm Payment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final RentRecordEntity record;
  const _HistoryTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return ListTile(
      title: Text(record.monthLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        record.paidDate != null
            ? 'Paid ${DateFormat('dd MMM yyyy').format(record.paidDate!)} · ${record.paymentMethod ?? ''}'
            : 'Due: ${DateFormat('dd MMM yyyy').format(record.dueDate)}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(fmt.format(record.totalAmount),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          RentStatusBadge(status: record.status),
        ],
      ),
    );
  }
}
