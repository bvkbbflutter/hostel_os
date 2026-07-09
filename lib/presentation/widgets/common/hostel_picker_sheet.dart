import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/domain/entities/hostel_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/hostel_provider.dart';
import 'package:hostel_os/presentation/providers/selected_hostel_provider.dart';

/// Full-screen picker shown when an Owner needs to choose which hostel
/// they're managing before a hostel-scoped screen (Residents, Staff, Rent)
/// can load any data.
///
/// On selection, writes into [selectedHostelIdProvider] /
/// [selectedHostelNameProvider] and pops back true. Callers should push this
/// with `await Navigator.push(...)` (or `showModalBottomSheet`) and re-check
/// the provider afterwards.
class HostelPickerSheet extends ConsumerWidget {
  const HostelPickerSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HostelPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.apartment, color: c.primary),
                    SizedBox(width: 10),
                    Text(
                      'Select Hostel',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose which hostel you want to manage',
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: user == null
                    ? const Center(child: CircularProgressIndicator())
                    : _HostelList(
                        ownerId: user.id,
                        scrollController: scrollController,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HostelList extends ConsumerWidget {
  final String ownerId;
  final ScrollController scrollController;
  const _HostelList({required this.ownerId, required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final hostelsAsync = ref.watch(ownerHostelsProvider(ownerId));

    return hostelsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (hostels) {
        if (hostels.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No hostels yet.\nAdd a hostel first from the Hostels tab.',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          );
        }
        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: hostels.length,
          itemBuilder: (ctx, i) {
            final h = hostels[i];
            return _HostelTile(
              hostel: h,
              onTap: () {
                ref.read(selectedHostelIdProvider.notifier).state = h.id;
                ref.read(selectedHostelNameProvider.notifier).state = h.name;
                Navigator.of(context).pop(true);
              },
            );
          },
        );
      },
    );
  }
}

class _HostelTile extends StatelessWidget {
  final HostelEntity hostel;
  final VoidCallback onTap;
  const _HostelTile({required this.hostel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c.primaryLight.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.apartment, color: c.primary),
        ),
        title: Text(
          hostel.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${hostel.city} · ${hostel.availableBeds} beds available',
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: onTap,
      ),
    );
  }
}

/// Small inline chip used in app bars to show/change the currently selected
/// hostel. Tapping it re-opens the [HostelPickerSheet].
class SelectedHostelChip extends ConsumerWidget {
  const SelectedHostelChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final name = ref.watch(selectedHostelNameProvider);
    if (name == null) return const SizedBox.shrink();

    return InkWell(
      onTap: () => HostelPickerSheet.show(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.primaryLight.withOpacity(0.25),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment, size: 14, color: c.primary),
            const SizedBox(width: 5),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 3),
            Icon(Icons.unfold_more, size: 14, color: c.primary),
          ],
        ),
      ),
    );
  }
}

/// Empty-state widget shown when a hostel-scoped screen has no hostel
/// selected yet. Provides a button that opens the [HostelPickerSheet].
class NoHostelSelectedState extends StatelessWidget {
  final String message;
  const NoHostelSelectedState({
    super.key,
    this.message = 'Select a hostel to continue',
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.apartment_outlined, size: 72, color: c.textTertiary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose which hostel you want to manage',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => HostelPickerSheet.show(context),
              icon: const Icon(Icons.apartment),
              label: const Text('Select Hostel'),
            ),
          ],
        ),
      ),
    );
  }
}
