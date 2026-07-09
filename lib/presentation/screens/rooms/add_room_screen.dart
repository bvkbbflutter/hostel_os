import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';

class AddRoomScreen extends ConsumerStatefulWidget {
  final String hostelId;
  const AddRoomScreen({super.key, required this.hostelId});
  @override
  ConsumerState<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends ConsumerState<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberCtrl = TextEditingController();
  final _floorCtrl = TextEditingController(text: '0');
  final _rentCtrl = TextEditingController();
  final _depositCtrl = TextEditingController();
  final _maintenanceCtrl = TextEditingController(text: '0');
  final _electricityCtrl = TextEditingController(text: '0');
  final _foodCtrl = TextEditingController(text: '0');
  String _roomType = 'double';
  int _totalBeds = 2;

  final _types = ['single', 'double', 'triple', 'four_sharing', 'six_sharing', 'eight_sharing'];
  final _bedCounts = {
    'single': [1], 'double': [2], 'triple': [3],
    'four_sharing': [4], 'six_sharing': [6], 'eight_sharing': [8],
  };

  @override
  void dispose() {
    for (final c in [_roomNumberCtrl, _floorCtrl, _rentCtrl, _depositCtrl, _maintenanceCtrl, _electricityCtrl, _foodCtrl]) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final loading = ref.watch(roomNotifierProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Add Room')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _field(_roomNumberCtrl, 'Room Number (e.g. 101)', Icons.tag, required: true),
          _field(_floorCtrl, 'Floor', Icons.layers_outlined, keyboard: TextInputType.number),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _roomType,
            decoration: const InputDecoration(labelText: 'Room Type', prefixIcon: Icon(Icons.meeting_room_outlined)),
            items: _types.map((t) => DropdownMenuItem(
              value: t,
              child: Text(t.split('_').map((w) => '${w[0].toUpperCase()}${w.substring(1)}').join(' ')),
            )).toList(),
            onChanged: (v) {
              setState(() {
                _roomType = v!;
                _totalBeds = _bedCounts[v]!.first;
              });
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.surfaceVariant, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              Icon(Icons.bed_outlined, color: c.textSecondary),
              const SizedBox(width: 12),
              Text('Beds: $_totalBeds (auto-created)', style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 16),
          Text('Pricing', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primary)),
          const SizedBox(height: 10),
          _field(_rentCtrl, 'Monthly Rent (₹)', Icons.currency_rupee, keyboard: TextInputType.number, required: true),
          _field(_depositCtrl, 'Security Deposit (₹)', Icons.security, keyboard: TextInputType.number, required: true),
          _field(_maintenanceCtrl, 'Maintenance Charges (₹)', Icons.build_outlined, keyboard: TextInputType.number),
          _field(_electricityCtrl, 'Electricity Charges (₹)', Icons.electric_bolt_outlined, keyboard: TextInputType.number),
          _field(_foodCtrl, 'Food Charges (₹)', Icons.restaurant_outlined, keyboard: TextInputType.number),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: loading ? null : _submit,
              icon: loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.add),
              label: const Text('Add Room & Create Beds'),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, {
    bool required = false, TextInputType keyboard = TextInputType.text,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: required ? (v) => v == null || v.isEmpty ? 'Required' : null : null,
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(roomNotifierProvider.notifier).addRoom({
      'hostelId': widget.hostelId,
      'roomNumber': _roomNumberCtrl.text.trim(),
      'floor': int.tryParse(_floorCtrl.text) ?? 0,
      'roomType': _roomType,
      'totalBeds': _totalBeds,
      'monthlyRent': double.tryParse(_rentCtrl.text) ?? 0,
      'securityDeposit': double.tryParse(_depositCtrl.text) ?? 0,
      'maintenanceCharges': double.tryParse(_maintenanceCtrl.text) ?? 0,
      'electricityCharges': double.tryParse(_electricityCtrl.text) ?? 0,
      'foodCharges': double.tryParse(_foodCtrl.text) ?? 0,
      'amenities': [],
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room added with beds created!'), backgroundColor: AppColors.success),
      );
      context.pop();
    }
  }
}
