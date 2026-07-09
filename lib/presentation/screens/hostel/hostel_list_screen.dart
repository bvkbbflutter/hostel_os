import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';

class HostelListScreen extends ConsumerWidget {
  const HostelListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final userAsync = ref.watch(currentUserProvider);
    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) return const Scaffold();
        final hostelsAsync = ref.watch(ownerHostelsProvider(user.id));
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Hostels'),
            actions: [
              IconButton(icon: const Icon(Icons.add), onPressed: () => context.push(AppRoutes.addHostel)),
            ],
          ),
          body: hostelsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (hostels) {
              if (hostels.isEmpty) {
                return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.apartment_outlined, size: 72, color: c.textTertiary),
                  const SizedBox(height: 16),
                  const Text('No hostels yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(onPressed: () => context.push(AppRoutes.addHostel), icon: const Icon(Icons.add), label: const Text('Add Hostel')),
                ]));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: hostels.length,
                itemBuilder: (ctx, i) {
                  final h = hostels[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: c.primaryLight.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.apartment, color: c.primary),
                      ),
                      title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${h.city} · ${h.availableBeds} beds available'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () => context.push(AppRoutes.hostelDetailPath(h.id)),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
