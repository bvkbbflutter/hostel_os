import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';

class AddHostelScreen extends ConsumerStatefulWidget {
  const AddHostelScreen({super.key});

  @override
  ConsumerState<AddHostelScreen> createState() => _AddHostelScreenState();
}

class _AddHostelScreenState extends ConsumerState<AddHostelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _type = 'co-ed';
  bool _food = false, _wifi = false, _parking = false;
  final List<String> _amenities = [];

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _descCtrl,
      _addressCtrl,
      _cityCtrl,
      _stateCtrl,
      _pincodeCtrl,
      _phoneCtrl,
      _emailCtrl,
    ])
      c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final loading = ref.watch(hostelNotifierProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Add Hostel')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _section('Basic Information', c),
            _field(_nameCtrl, 'Hostel Name', Icons.apartment, required: true),
            _field(
              _descCtrl,
              'Description',
              Icons.description_outlined,
              maxLines: 3,
            ),
            _field(
              _phoneCtrl,
              'Phone Number',
              Icons.phone_outlined,
              required: true,
              keyboard: TextInputType.phone,
            ),
            _field(
              _emailCtrl,
              'Email Address',
              Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Hostel Type',
                prefixIcon: Icon(Icons.people_outline),
              ),
              items: const [
                DropdownMenuItem(value: 'boys', child: Text('Boys Only')),
                DropdownMenuItem(value: 'girls', child: Text('Girls Only')),
                DropdownMenuItem(value: 'co-ed', child: Text('Co-Ed')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            _section('Address', c),
            _field(
              _addressCtrl,
              'Full Address',
              Icons.location_on_outlined,
              required: true,
              maxLines: 2,
            ),
            _field(
              _cityCtrl,
              'City',
              Icons.location_city_outlined,
              required: true,
            ),
            _field(_stateCtrl, 'State', Icons.map_outlined, required: true),
            _field(
              _pincodeCtrl,
              'Pincode',
              Icons.pin_drop_outlined,
              keyboard: TextInputType.number,
              required: true,
            ),
            const SizedBox(height: 16),
            _section('Facilities', c),
            SwitchListTile(
              value: _wifi,
              onChanged: (v) => setState(() => _wifi = v),
              title: const Text('WiFi Available'),
              secondary: const Icon(Icons.wifi),
            ),
            SwitchListTile(
              value: _food,
              onChanged: (v) => setState(() => _food = v),
              title: const Text('Food/Mess Available'),
              secondary: const Icon(Icons.restaurant_outlined),
            ),
            SwitchListTile(
              value: _parking,
              onChanged: (v) => setState(() => _parking = v),
              title: const Text('Parking Available'),
              secondary: const Icon(Icons.local_parking),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: loading ? null : _submit,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add_home),
                label: const Text('Add Hostel'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _section(String t, AppColorScheme c) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: c.primary,
      ),
    ),
  );

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    bool required = false,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: required
          ? (v) => v == null || v.isEmpty ? 'Required' : null
          : null,
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    await ref.read(hostelNotifierProvider.notifier).addHostel({
      'ownerId': user.id,
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'city': _cityCtrl.text.trim(),
      'state': _stateCtrl.text.trim(),
      'pincode': _pincodeCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'type': _type,
      'foodAvailable': _food,
      'wifiAvailable': _wifi,
      'parkingAvailable': _parking,
      'amenities': _amenities,
      'photoUrls': [],
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hostel added successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }
}
