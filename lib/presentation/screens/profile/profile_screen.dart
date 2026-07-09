import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c          = AppColorScheme.of(context);
    final userAsync  = ref.watch(currentUserProvider);
    final themeState = ref.watch(themeProvider).valueOrNull ?? const ThemeState();
    final notifier   = ref.read(themeProvider.notifier);

    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (user) {
        if (user == null) {
          return const Scaffold(body: Center(child: Text('Not logged in')));
        }

        final mode = themeState.mode;
        final isDark = mode == ThemeMode.dark ||
            (mode == ThemeMode.system &&
                MediaQuery.of(context).platformBrightness == Brightness.dark);

        return Scaffold(
          backgroundColor: c.background,
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // ── Avatar ────────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: c.primaryLight.withOpacity(0.3),
                      backgroundImage:
                          user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                      child: user.photoUrl == null
                          ? Text(
                              user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                              style: TextStyle(
                                  fontSize: 36, fontWeight: FontWeight.w800, color: c.primary),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(user.fullName,
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800, color: c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(user.email,
                        style: TextStyle(color: c.textSecondary, fontSize: 13)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: c.primaryLight.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user.role.toUpperCase(),
                        style: TextStyle(
                            color: c.primary, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Info ──────────────────────────────────────────────────
              _InfoCard(c: c, children: [
                _InfoRow(icon: Icons.phone_outlined,     label: 'Phone', value: user.phone,          c: c),
                _InfoRow(icon: Icons.badge_outlined,     label: 'Role',  value: user.role,           c: c),
                _InfoRow(icon: Icons.email_outlined,     label: 'Email', value: user.email,          c: c),
                if (user.hostelId != null)
                  _InfoRow(icon: Icons.apartment_outlined, label: 'Hostel', value: user.hostelId!,  c: c),
              ]),

              const SizedBox(height: 20),

              // ── Quick theme toggle ────────────────────────────────────
              _InfoCard(c: c, children: [
                ListTile(
                  leading: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      color: c.primary),
                  title: Text(isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                      style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
                  trailing: Switch(
                    value: isDark,
                    onChanged: (_) => notifier.toggleDarkLight(),
                    activeColor: c.primary,
                  ),
                ),
              ]),

              // ── Current palette preview ───────────────────────────────
              const SizedBox(height: 12),
              _InfoCard(c: c, children: [
                ListTile(
                  leading: Icon(Icons.palette_outlined, color: c.primary),
                  title: Text('Colour Theme', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${themeState.palette.emoji} ${themeState.palette.name}',
                    style: TextStyle(color: c.textSecondary),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 13, color: c.textTertiary),
                  onTap: () => context.push(AppRoutes.settings),
                ),
              ]),

              const SizedBox(height: 20),

              // ── Actions ───────────────────────────────────────────────
              _InfoCard(c: c, children: [
                ListTile(
                  leading: Icon(Icons.settings_outlined, color: c.textSecondary),
                  title: Text('Settings', style: TextStyle(color: c.textPrimary)),
                  trailing: Icon(Icons.arrow_forward_ios, size: 13, color: c.textTertiary),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                Divider(height: 1, thickness: 1, color: c.border, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(Icons.logout, color: c.error),
                  title: Text('Sign Out',
                      style: TextStyle(color: c.error, fontWeight: FontWeight.w600)),
                  onTap: () async {
                    await ref.read(authNotifierProvider.notifier).signOut();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                ),
              ]),

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final AppColorScheme c;
  final List<Widget> children;
  const _InfoCard({required this.c, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final AppColorScheme c;
  const _InfoRow({required this.icon, required this.label, required this.value, required this.c});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: c.textSecondary, size: 18),
      title: Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
      subtitle: Text(value,
          style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary, fontSize: 14)),
    );
  }
}
