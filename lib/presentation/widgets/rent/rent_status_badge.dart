import 'package:flutter/material.dart';
import 'package:hostel_os/core/theme/app_theme.dart';

class RentStatusBadge extends StatelessWidget {
  final String status;
  const RentStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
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

  (String, Color, Color) _config(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return ('✓ Paid', AppColors.rentPaidBg, AppColors.rentPaid);
      case 'pending':
        return ('⏳ Pending', AppColors.rentPendingBg, AppColors.rentPending);
      case 'overdue':
        return ('⚠ Overdue', AppColors.rentOverdueBg, AppColors.rentOverdue);
      case 'partial':
        return ('◑ Partial', AppColors.rentPartialBg, AppColors.rentPartial);
      case 'waived':
        return ('~ Waived', AppColors.rentWaivedBg, AppColors.rentWaived);
      case 'verified':
        return ('✓ Verified', AppColors.successLight, AppColors.success);
      case 'unverified':
        return ('○ Unverified', AppColors.warningLight, AppColors.warning);
      case 'active':
        return ('● Active', AppColors.successLight, AppColors.success);
      case 'available':
        return ('✓ Available', AppColors.successLight, AppColors.success);
      case 'occupied':
        return ('● Occupied', AppColors.errorLight, AppColors.error);
      case 'reserved':
        return ('◑ Reserved', AppColors.warningLight, AppColors.warning);
      case 'maintenance':
        return ('⚙ Maintenance', AppColors.surfaceVariant, AppColors.textSecondary);
      case 'blocked':
        return ('✕ Blocked', const Color(0xFFF3F4F6), AppColors.textSecondary);
      default:
        return (status, AppColors.surfaceVariant, AppColors.textSecondary);
    }
  }
}
