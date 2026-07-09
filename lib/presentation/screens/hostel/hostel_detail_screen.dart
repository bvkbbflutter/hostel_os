import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';

class HostelDetailScreen extends ConsumerWidget {
  final String hostelId;
  const HostelDetailScreen({super.key, required this.hostelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final hostelAsync = ref.watch(hostelDetailProvider(hostelId));
    return hostelAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (hostel) {
        if (hostel == null)
          return const Scaffold(body: Center(child: Text('Not found')));

        // Whenever this hostel's detail page is opened, treat it as the
        // Owner's "active" hostel context — so jumping to Residents/Rent/
        // Staff from here is automatically scoped to this hostel, matching
        // how an Owner naturally thinks: "I'm looking at Hostel X, now show
        // me Hostel X's residents."
        void selectThisHostel() {
          ref.read(selectedHostelIdProvider.notifier).state = hostel.id;
          ref.read(selectedHostelNameProvider.notifier).state = hostel.name;
        }

        return Scaffold(
          appBar: AppBar(title: Text(hostel.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [c.primary, c.primaryDark]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hostel.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${hostel.address}, ${hostel.city}',
                      style: TextStyle(color: Colors.white.withOpacity(0.8)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _Chip(
                          '${hostel.availableBeds} Available',
                          Colors.white,
                        ),
                        const SizedBox(width: 8),
                        _Chip('${hostel.totalBeds} Total', Colors.white),
                        const SizedBox(width: 8),
                        _Chip(hostel.type.toUpperCase(), Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.meeting_room_outlined, color: c.primary),
                  title: const Text('Rooms & Beds'),
                  subtitle: Text('${hostel.totalRooms} rooms'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => context.push(AppRoutes.roomListPath(hostelId)),
                ),
              ),
              Card(
                child: ListTile(
                  leading: Icon(Icons.people_outline, color: c.accent),
                  title: const Text('Residents'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    selectThisHostel();
                    context.push(AppRoutes.residents);
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.warning,
                  ),
                  title: const Text('Staff & Managers'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    selectThisHostel();
                    context.push(AppRoutes.manageStaff);
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.success,
                  ),
                  title: const Text('Monthly Rent Status'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    selectThisHostel();
                    context.push(AppRoutes.monthlyRent);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}
