import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';
import 'package:intl/intl.dart';

class RoomDetailScreen extends ConsumerWidget {
  final String roomId;
  const RoomDetailScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final roomAsync = ref.watch(roomDetailProvider(roomId));
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return roomAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (room) {
        if (room == null)
          return const Scaffold(body: Center(child: Text('Room not found')));
        return Scaffold(
          appBar: AppBar(title: Text('Room ${room.roomNumber}')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Room ${room.roomNumber}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        room.displayRoomType,
                        style: TextStyle(color: c.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      _row('Monthly Rent', fmt.format(room.monthlyRent), c: c),
                      _row(
                        'Security Deposit',
                        fmt.format(room.securityDeposit),
                        c: c,
                      ),
                      if (room.maintenanceCharges > 0)
                        _row(
                          'Maintenance',
                          fmt.format(room.maintenanceCharges),
                          c: c,
                        ),
                      if (room.electricityCharges > 0)
                        _row(
                          'Electricity',
                          fmt.format(room.electricityCharges),
                          c: c,
                        ),
                      if (room.foodCharges > 0)
                        _row('Food', fmt.format(room.foodCharges), c: c),
                      _row(
                        'Total/Month',
                        fmt.format(room.totalMonthlyCharge),
                        bold: true,
                        c: c,
                      ),
                      const Divider(height: 20),
                      _row('Total Beds', '${room.totalBeds}', c: c),
                      _row(
                        'Available',
                        '${room.availableBeds}',
                        color: AppColors.success,
                        c: c,
                      ),
                      _row(
                        'Occupied',
                        '${room.totalBeds - room.availableBeds}',
                        color: AppColors.error,
                        c: c,
                      ),
                      _row('Floor', '${room.floor}', c: c),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () =>
                    context.push(AppRoutes.bedGrid(room.hostelId, roomId)),
                icon: const Icon(Icons.bed_outlined),
                label: const Text('View & Manage Beds'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    Color? color,
    required AppColorScheme c,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: c.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
