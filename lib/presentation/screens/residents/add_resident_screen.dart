import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';
import 'package:hostel_os/presentation/providers/resident_provider.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';
import 'package:hostel_os/presentation/widgets/common/hostel_picker_sheet.dart';

/// Add Resident screen.
///
/// [hostelId] MUST be supplied by the caller (typically via the
/// `?hostelId=` query parameter pushed from [ResidentListScreen] or the
/// Hostels list). This screen no longer falls back to `user.hostelId`,
/// because an Owner is not personally assigned to any single hostel — they
/// must explicitly choose which hostel they're adding a resident to.
///
/// If [hostelId] is null/empty (e.g. someone navigated here directly without
/// going through the picker), this screen shows an inline hostel picker
/// before revealing the rest of the form.
class AddResidentScreen extends ConsumerStatefulWidget {
  final String? hostelId;
  const AddResidentScreen({super.key, this.hostelId});

  @override
  ConsumerState<AddResidentScreen> createState() => _AddResidentScreenState();
}

class _AddResidentScreenState extends ConsumerState<AddResidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  final _collegeCtrl = TextEditingController();
  final _emergencyNameCtrl = TextEditingController();
  final _emergencyPhoneCtrl = TextEditingController();
  final _rentCtrl = TextEditingController();
  final _depositCtrl = TextEditingController();
  final _maintenanceCtrl = TextEditingController(text: '0');
  final _electricityCtrl = TextEditingController(text: '0');
  final _foodCtrl = TextEditingController(text: '0');

  String _occupation = 'student';
  int _rentDueDay = 5;
  String? _selectedRoomId;
  String? _selectedBedId;
  String? _selectedRoomNumber;
  String? _selectedBedNumber;
  DateTime _checkInDate = DateTime.now();

  // Resolved hostel — either passed in directly, or chosen via the inline
  // picker if the screen was opened without one.
  String? _hostelId;

  final _occupations = ['student', 'working_professional', 'other'];

  @override
  void initState() {
    super.initState();
    _hostelId = widget.hostelId;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _altPhoneCtrl,
      _aadhaarCtrl,
      _collegeCtrl,
      _emergencyNameCtrl,
      _emergencyPhoneCtrl,
      _rentCtrl,
      _depositCtrl,
      _maintenanceCtrl,
      _electricityCtrl,
      _foodCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) return const Scaffold();

        // No hostel context yet — show a picker before the form.
        if (_hostelId == null || _hostelId!.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Add Resident')),
            body: NoHostelSelectedState(
              message: 'Choose which hostel this resident belongs to',
            ),
          );
        }

        final hostelId = _hostelId!;
        final roomsAsync = ref.watch(roomsProvider(hostelId));
        final hostelAsync = ref.watch(hostelDetailProvider(hostelId));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Add Resident'),
            actions: [
              // Lets the user switch hostel mid-form if they picked wrong.
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                tooltip: 'Change Hostel',
                onPressed: _changeHostel,
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Confirms which hostel this resident is being added to —
                // important since an Owner may manage several.
                hostelAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (hostel) => hostel == null
                      ? const SizedBox.shrink()
                      : Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.primaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.primaryLight),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.apartment, color: c.primary, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Adding resident to: ${hostel.name}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.primary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                _sectionHeader('Personal Information', c),
                _field(
                  _nameCtrl,
                  'Full Name',
                  Icons.person_outline,
                  required: true,
                ),
                _field(
                  _emailCtrl,
                  'Email Address',
                  Icons.email_outlined,
                  keyboard: TextInputType.emailAddress,
                ),
                _field(
                  _phoneCtrl,
                  'Phone Number',
                  Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  required: true,
                ),
                _field(
                  _altPhoneCtrl,
                  'Alternate Phone',
                  Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                ),
                _field(
                  _aadhaarCtrl,
                  'Aadhaar Number',
                  Icons.badge_outlined,
                  keyboard: TextInputType.number,
                ),
                DropdownButtonFormField<String>(
                  value: _occupation,
                  decoration: const InputDecoration(
                    labelText: 'Occupation',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  items: _occupations
                      .map(
                        (o) => DropdownMenuItem(
                          value: o,
                          child: Text(
                            o
                                .split('_')
                                .map((w) => w[0].toUpperCase() + w.substring(1))
                                .join(' '),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _occupation = v!),
                ),
                const SizedBox(height: 12),
                _field(
                  _collegeCtrl,
                  'College / Company',
                  Icons.business_outlined,
                ),

                const SizedBox(height: 16),
                _sectionHeader('Room Assignment', c),
                roomsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Error loading rooms: $e'),
                  data: (rooms) {
                    final availableRooms = rooms
                        .where((r) => r.availableBeds > 0)
                        .toList();

                    if (availableRooms.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.warningLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.warning,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                rooms.isEmpty
                                    ? 'This hostel has no rooms yet. Add a room first.'
                                    : 'No beds available in any room right now.',
                                style: const TextStyle(
                                  color: AppColors.warning,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: [
                        DropdownButtonFormField<String>(
                          value: _selectedRoomId,
                          decoration: const InputDecoration(
                            labelText: 'Select Room',
                            prefixIcon: Icon(Icons.meeting_room_outlined),
                          ),
                          items: availableRooms
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r.id,
                                  child: Text(
                                    '${r.roomNumber} (${r.displayRoomType}) – ${r.availableBeds} beds free',
                                  ),
                                ),
                              )
                              .toList(),
                          validator: (v) => v == null ? 'Select a room' : null,
                          onChanged: (v) {
                            setState(() {
                              _selectedRoomId = v;
                              _selectedBedId = null;
                              _selectedBedNumber = null;
                              final room = availableRooms.firstWhere(
                                (r) => r.id == v,
                              );
                              _selectedRoomNumber = room.roomNumber;
                              _rentCtrl.text = room.monthlyRent.toStringAsFixed(
                                0,
                              );
                              _depositCtrl.text = room.securityDeposit
                                  .toStringAsFixed(0);
                              _maintenanceCtrl.text = room.maintenanceCharges
                                  .toStringAsFixed(0);
                              _electricityCtrl.text = room.electricityCharges
                                  .toStringAsFixed(0);
                              _foodCtrl.text = room.foodCharges.toStringAsFixed(
                                0,
                              );
                            });
                          },
                        ),
                        if (_selectedRoomId != null) ...[
                          const SizedBox(height: 12),
                          Consumer(
                            builder: (ctx, ref, _) {
                              final bedsAsync = ref.watch(
                                bedsProvider(_selectedRoomId!),
                              );
                              return bedsAsync.when(
                                loading: () => const LinearProgressIndicator(),
                                error: (e, _) => Text('$e'),
                                data: (beds) {
                                  final available = beds
                                      .where((b) => b.isAvailable)
                                      .toList();
                                  return DropdownButtonFormField<String>(
                                    value: _selectedBedId,
                                    decoration: const InputDecoration(
                                      labelText: 'Select Bed',
                                      prefixIcon: Icon(Icons.bed_outlined),
                                    ),
                                    items: available
                                        .map(
                                          (b) => DropdownMenuItem(
                                            value: b.id,
                                            child: Text(b.bedNumber),
                                          ),
                                        )
                                        .toList(),
                                    validator: (v) =>
                                        v == null ? 'Select a bed' : null,
                                    onChanged: (v) {
                                      final bed = available.firstWhere(
                                        (b) => b.id == v,
                                      );
                                      setState(() {
                                        _selectedBedId = v;
                                        _selectedBedNumber = bed.bedNumber;
                                      });
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),
                _sectionHeader('Rent & Charges', c),
                _field(
                  _rentCtrl,
                  'Monthly Rent (₹)',
                  Icons.currency_rupee,
                  keyboard: TextInputType.number,
                  required: true,
                ),
                _field(
                  _depositCtrl,
                  'Security Deposit (₹)',
                  Icons.security,
                  keyboard: TextInputType.number,
                  required: true,
                ),
                _field(
                  _maintenanceCtrl,
                  'Maintenance Charges (₹)',
                  Icons.build_outlined,
                  keyboard: TextInputType.number,
                ),
                _field(
                  _electricityCtrl,
                  'Electricity Charges (₹)',
                  Icons.electric_bolt_outlined,
                  keyboard: TextInputType.number,
                ),
                _field(
                  _foodCtrl,
                  'Food Charges (₹)',
                  Icons.restaurant_outlined,
                  keyboard: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _rentDueDay,
                  decoration: const InputDecoration(
                    labelText: 'Rent Due Day (of each month)',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  items: [1, 2, 3, 4, 5, 7, 10, 15]
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text('${_ordinal(d)} of every month'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _rentDueDay = v!),
                ),

                const SizedBox(height: 16),
                _sectionHeader('Check-In', c),
                ListTile(
                  leading: const Icon(Icons.date_range_outlined),
                  title: const Text('Check-in Date'),
                  subtitle: Text(
                    '${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: c.border),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _checkInDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) setState(() => _checkInDate = picked);
                  },
                ),

                const SizedBox(height: 16),
                _sectionHeader('Emergency Contact', c),
                _field(
                  _emergencyNameCtrl,
                  'Contact Name',
                  Icons.person_outline,
                ),
                _field(
                  _emergencyPhoneCtrl,
                  'Contact Phone',
                  Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: ref.watch(residentNotifierProvider).isLoading
                        ? null
                        : () => _submit(hostelId, user.id),
                    icon: ref.watch(residentNotifierProvider).isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.person_add),
                    label: const Text('Add Resident & Generate Rent'),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _changeHostel() async {
    final picked = await HostelPickerSheet.show(context);
    if (picked == true && mounted) {
      final newHostelId = ref.read(selectedHostelIdProvider);
      if (newHostelId != null && newHostelId != _hostelId) {
        setState(() {
          _hostelId = newHostelId;
          // Clear room/bed selection — it belonged to the previous hostel.
          _selectedRoomId = null;
          _selectedBedId = null;
          _selectedRoomNumber = null;
          _selectedBedNumber = null;
        });
      }
    }
  }

  Widget _sectionHeader(String title, AppColorScheme c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: c.primary,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        validator: required
            ? (v) => v == null || v.isEmpty ? 'Required' : null
            : null,
      ),
    );
  }

  String _ordinal(int n) {
    if (n == 1) return '1st';
    if (n == 2) return '2nd';
    if (n == 3) return '3rd';
    return '${n}th';
  }

  Future<void> _submit(String hostelId, String userId) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRoomId == null || _selectedBedId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a room and bed'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    await ref.read(residentNotifierProvider.notifier).addResident({
      'userId': userId,
      'hostelId': hostelId,
      'roomId': _selectedRoomId,
      'bedId': _selectedBedId,
      'fullName': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'alternatePhone': _altPhoneCtrl.text.trim(),
      'aadhaarNumber': _aadhaarCtrl.text.trim(),
      'occupation': _occupation,
      'companyOrCollege': _collegeCtrl.text.trim(),
      'checkInDate': _checkInDate,
      'monthlyRent': double.tryParse(_rentCtrl.text) ?? 0,
      'securityDeposit': double.tryParse(_depositCtrl.text) ?? 0,
      'maintenanceCharges': double.tryParse(_maintenanceCtrl.text) ?? 0,
      'electricityCharges': double.tryParse(_electricityCtrl.text) ?? 0,
      'foodCharges': double.tryParse(_foodCtrl.text) ?? 0,
      'bedNumber': _selectedBedNumber,
      'roomNumber': _selectedRoomNumber,
      'rentDueDay': _rentDueDay,
      'emergencyContactName': _emergencyNameCtrl.text.trim(),
      'emergencyContactPhone': _emergencyPhoneCtrl.text.trim(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resident added & first month rent record created!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }
}
