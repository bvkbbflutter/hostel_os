import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/room_entity.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';
import 'package:intl/intl.dart';

class RoomListScreen extends ConsumerWidget {
  final String hostelId;
  const RoomListScreen({super.key, required this.hostelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomsProvider(hostelId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rooms'),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: () => context.push(AppRoutes.addRoomPath(hostelId)))],
      ),
      body: roomsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (rooms) {
          if (rooms.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.meeting_room_outlined, size: 72, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              const Text('No rooms yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: () => context.push(AppRoutes.addRoomPath(hostelId)), icon: const Icon(Icons.add), label: const Text('Add Room')),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rooms.length,
            itemBuilder: (ctx, i) => _RoomCard(room: rooms[i], hostelId: hostelId),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addRoomPath(hostelId)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final RoomEntity room;
  final String hostelId;
  const _RoomCard({required this.room, required this.hostelId});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final occupancy = room.totalBeds > 0 ? (room.totalBeds - room.availableBeds) / room.totalBeds : 0.0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.push(AppRoutes.roomDetail(hostelId, room.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.meeting_room_outlined, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Room ${room.roomNumber}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text('${room.displayRoomType} · Floor ${room.floor}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(fmt.format(room.monthlyRent), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15)),
                const Text('/month', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
              ]),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _Pill('${room.availableBeds} free', AppColors.success, AppColors.successLight),
              const SizedBox(width: 8),
              _Pill('${room.totalBeds - room.availableBeds} occupied', AppColors.error, AppColors.errorLight),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: occupancy, backgroundColor: AppColors.surfaceVariant,
                color: occupancy > 0.8 ? AppColors.error : occupancy > 0.5 ? AppColors.warning : AppColors.success, minHeight: 5),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.bedGrid(hostelId, room.id)),
              icon: const Icon(Icons.bed_outlined, size: 16),
              label: const Text('View Beds'),
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label; final Color color, bg;
  const _Pill(this.label, this.color, this.bg);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
  );
}
