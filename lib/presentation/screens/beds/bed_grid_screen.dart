import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/bed_entity.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';
import 'package:hostel_os/presentation/widgets/rent/rent_status_badge.dart';

class BedGridScreen extends ConsumerWidget {
  final String roomId;
  const BedGridScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final bedsAsync = ref.watch(bedsProvider(roomId));
    return Scaffold(
      appBar: AppBar(title: const Text('Bed Management')),
      body: bedsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (beds) {
          if (beds.isEmpty) return const Center(child: Text('No beds found'));
          final available = beds.where((b) => b.isAvailable).length;
          final occupied = beds.where((b) => b.isOccupied).length;
          return Column(
            children: [
              // Status bar
              Container(
                padding: const EdgeInsets.all(16),
                color: c.surface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatusCount('Available', available, AppColors.success),
                    _StatusCount('Occupied', occupied, AppColors.error),
                    _StatusCount('Total', beds.length, c.primary),
                  ],
                ),
              ),
              // Legend
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _LegendItem(AppColors.success, 'Available'),
                    const SizedBox(width: 12),
                    _LegendItem(AppColors.error, 'Occupied'),
                    const SizedBox(width: 12),
                    _LegendItem(AppColors.warning, 'Reserved'),
                    const SizedBox(width: 12),
                    _LegendItem(c.textTertiary, 'Maintenance'),
                  ],
                ),
              ),
              // Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: beds.length,
                  itemBuilder: (ctx, i) => _BedTile(
                    bed: beds[i],
                    onTap: () => _showBedDetails(context, ref, beds[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showBedDetails(BuildContext context, WidgetRef ref, BedEntity bed) {
    final c = AppColorScheme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bed.bedNumber,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            RentStatusBadge(status: bed.status),
            if (bed.currentResidentName != null) ...[
              const SizedBox(height: 12),
              Text(
                'Resident: ${bed.currentResidentName}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 20),
            if (bed.isAvailable)
              Text(
                'This bed is available for new residents.',
                style: TextStyle(color: c.textSecondary),
              )
            else ...[
              const Text(
                'Change bed status:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  if (!bed.isAvailable)
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(roomNotifierProvider.notifier)
                            .updateBedStatus(bed.id, 'available', null, null);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Mark Available'),
                    ),
                  if (!bed.isUnderMaintenance)
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(roomNotifierProvider.notifier)
                            .updateBedStatus(bed.id, 'maintenance', null, null);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Mark Maintenance'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _BedTile extends StatelessWidget {
  final BedEntity bed;
  final VoidCallback onTap;
  const _BedTile({required this.bed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    final color = _bedColor(bed.status, c);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bed_outlined, size: 32, color: color),
            const SizedBox(height: 6),
            Text(
              bed.bedNumber,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                bed.status,
                style: TextStyle(
                  fontSize: 9,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (bed.currentResidentName != null) ...[
              const SizedBox(height: 4),
              Text(
                bed.currentResidentName!.split(' ').first,
                style: TextStyle(fontSize: 10, color: c.textSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _bedColor(String status, AppColorScheme c) {
    switch (status) {
      case 'available':
        return AppColors.bedAvailable;
      case 'occupied':
        return AppColors.bedOccupied;
      case 'reserved':
        return AppColors.bedReserved;
      case 'maintenance':
        return AppColors.bedMaintenance;
      case 'blocked':
        return AppColors.bedBlocked;
      default:
        return c.textTertiary;
    }
  }
}

class _StatusCount extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatusCount(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: c.textSecondary)),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem(this.color, this.label);
  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
      ],
    );
  }
}
