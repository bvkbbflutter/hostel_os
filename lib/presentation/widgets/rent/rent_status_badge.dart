import 'package:flutter/material.dart';
import 'package:hostel_os/core/theme/app_theme.dart';

class RentStatusBadge extends StatelessWidget {
  final String status;
  const RentStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final config = _config(status, c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.$2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        config.$1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: config.$3,
        ),
      ),
    );
  }

  (String, Color, Color) _config(String status, AppColorScheme c) {
    switch (status.toLowerCase()) {
      case 'paid':
        return ('✓ Paid', c.rentPaidBg, AppColors.rentPaid);
      case 'pending':
        return ('⏳ Pending', c.rentPendingBg, AppColors.rentPending);
      case 'overdue':
        return ('⚠ Overdue', c.rentOverdueBg, AppColors.rentOverdue);
      case 'partial':
        return ('◑ Partial', c.rentPartialBg, AppColors.rentPartial);
      case 'waived':
        return ('~ Waived', c.rentWaivedBg, AppColors.rentWaived);
      case 'verified':
        return ('✓ Verified', c.successLight, AppColors.success);
      case 'unverified':
        return ('○ Unverified', c.warningLight, AppColors.warning);
      case 'active':
        return ('● Active', c.successLight, AppColors.success);
      case 'available':
        return ('✓ Available', c.successLight, AppColors.success);
      case 'occupied':
        return ('● Occupied', c.errorLight, AppColors.error);
      case 'reserved':
        return ('◑ Reserved', c.warningLight, AppColors.warning);
      case 'maintenance':
        return ('⚙ Maintenance', c.surfaceVariant, c.textSecondary);
      case 'blocked':
        return ('✕ Blocked', const Color(0xFFF3F4F6), c.textSecondary);
      default:
        return (status, c.surfaceVariant, c.textSecondary);
    }
  }
}
