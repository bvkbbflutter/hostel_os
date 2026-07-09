import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';
import 'package:hostel_os/presentation/widgets/common/hostel_picker_sheet.dart';

/// Owner-only form for creating a staff account assigned to a specific
/// hostel.
///
/// [hostelId] should be passed via the `?hostelId=` query parameter from
/// [ManageStaffScreen]. If missing, an inline picker is shown first — same
/// pattern as [AddResidentScreen], so the flow is consistent everywhere a
/// hostel context is required.
class AddStaffScreen extends ConsumerStatefulWidget {
  final String? hostelId;
  const AddStaffScreen({super.key, this.hostelId});

  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String _role = AppConstants.roleManager;
  String? _hostelId;
  bool _obscurePassword = true;

  // Fine-grained permissions, only relevant/shown for Managers — matches the
  // permission-based RBAC model described for this app (a Manager can be
  // scoped down from full access).
  final Map<String, bool> _managerPermissions = {
    'manage_rooms': true,
    'manage_beds': true,
    'manage_pricing': false,
    'manage_bookings': true,
    'manage_checkin': true,
    'manage_checkout': true,
    'manage_complaints': true,
    'manage_maintenance': true,
    'view_reports': false,
    'manage_inventory': false,
  };

  AppColorScheme get c => AppColorScheme.of(context);

  late final _roles = [
    (
      AppConstants.roleManager,
      'Manager',
      Icons.manage_accounts_outlined,
      c.primary,
    ),
    (
      AppConstants.roleAccountant,
      'Accountant',
      Icons.calculate_outlined,
      AppColors.success,
    ),
    (
      AppConstants.roleMaintenance,
      'Maintenance',
      Icons.build_outlined,
      AppColors.warning,
    ),
    (
      AppConstants.roleLeasingExec,
      'Leasing Executive',
      Icons.handshake_outlined,
      c.info,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _hostelId = widget.hostelId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    if (_hostelId == null || _hostelId!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add Staff')),
        body: NoHostelSelectedState(
          message: 'Choose which hostel this staff member belongs to',
        ),
      );
    }

    final hostelId = _hostelId!;
    final hostelAsync = ref.watch(hostelDetailProvider(hostelId));
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Staff'),
        actions: [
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
                              'Assigning to: ${hostel.name}',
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

            Text(
              'Role',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.primary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _roles.map((r) {
                final isSelected = _role == r.$1;
                return ChoiceChip(
                  selected: isSelected,
                  onSelected: (_) => setState(() => _role = r.$1),
                  avatar: Icon(
                    r.$3,
                    size: 16,
                    color: isSelected ? Colors.white : r.$4,
                  ),
                  label: Text(r.$2),
                  selectedColor: r.$4,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: r.$4.withOpacity(0.08),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            Text(
              'Account Details',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.primary,
              ),
            ),
            const SizedBox(height: 10),
            _field(
              _nameCtrl,
              'Full Name',
              Icons.person_outline,
              required: true,
            ),
            _field(
              _phoneCtrl,
              'Phone Number',
              Icons.phone_outlined,
              keyboard: TextInputType.phone,
              required: true,
            ),
            _field(
              _emailCtrl,
              'Email Address',
              Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
              required: true,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Temporary Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  helperText:
                      'Share this with the staff member — they can change it after first login.',
                  helperMaxLines: 2,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v.length < 6) return 'Min 6 characters';
                  return null;
                },
              ),
            ),

            // Permission toggles — only meaningful for Managers, per the
            // permission-based RBAC model (Owner can scope down a Manager's
            // access rather than granting everything).
            if (_role == AppConstants.roleManager) ...[
              const SizedBox(height: 12),
              Text(
                'Permissions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Control exactly what this manager can do',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: _managerPermissions.keys.map((key) {
                    return SwitchListTile(
                      dense: true,
                      title: Text(
                        _permissionLabel(key),
                        style: const TextStyle(fontSize: 13),
                      ),
                      value: _managerPermissions[key]!,
                      onChanged: (v) =>
                          setState(() => _managerPermissions[key] = v),
                      activeColor: c.primary,
                    );
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: authState.isLoading ? null : () => _submit(hostelId),
                icon: authState.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.person_add_alt_1),
                label: const Text('Create Staff Account'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _permissionLabel(String key) {
    switch (key) {
      case 'manage_rooms':
        return 'Manage Rooms';
      case 'manage_beds':
        return 'Manage Beds';
      case 'manage_pricing':
        return 'Manage Pricing';
      case 'manage_bookings':
        return 'Manage Bookings';
      case 'manage_checkin':
        return 'Manage Check-In';
      case 'manage_checkout':
        return 'Manage Check-Out';
      case 'manage_complaints':
        return 'Manage Complaints';
      case 'manage_maintenance':
        return 'Manage Maintenance';
      case 'view_reports':
        return 'View Reports';
      case 'manage_inventory':
        return 'Manage Inventory';
      default:
        return key;
    }
  }

  Future<void> _changeHostel() async {
    final picked = await HostelPickerSheet.show(context);
    if (picked == true && mounted) {
      final newHostelId = ref.read(selectedHostelIdProvider);
      if (newHostelId != null && newHostelId != _hostelId) {
        setState(() => _hostelId = newHostelId);
      }
    }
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
            ? (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (keyboard == TextInputType.emailAddress && !v.contains('@'))
                  return 'Invalid email';
                return null;
              }
            : null,
      ),
    );
  }

  Future<void> _submit(String hostelId) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref
          .read(authNotifierProvider.notifier)
          .createStaffUser(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text.trim(),
            fullName: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            role: _role,
            hostelId: hostelId,
            permissions: _role == AppConstants.roleManager
                ? _managerPermissions
                : const {},
          );

      if (mounted) {
        final state = ref.read(authNotifierProvider);
        if (state.hasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed: ${state.error}'),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_nameCtrl.text.trim()} added as ${_roleDisplayName(_role)}!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _roleDisplayName(String role) {
    final match = _roles.where((r) => r.$1 == role).toList();
    return match.isNotEmpty ? match.first.$2 : role;
  }
}
