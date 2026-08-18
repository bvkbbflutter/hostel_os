import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final themeState =
        ref.watch(themeProvider).valueOrNull ?? const ThemeState();
    final notifier = ref.read(themeProvider.notifier);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Appearance ─────────────────────────────────────────────────
          _Header('Appearance', c),
          _Card(
            c: c,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Display Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
                ...[
                  (
                    ThemeMode.system,
                    'Follow System',
                    Icons.brightness_auto_outlined,
                  ),
                  (ThemeMode.light, 'Light Mode', Icons.light_mode_outlined),
                  (ThemeMode.dark, 'Dark Mode', Icons.dark_mode_outlined),
                ].map((row) {
                  final sel = themeState.mode == row.$1;
                  return RadioListTile<ThemeMode>(
                    dense: true,
                    value: row.$1,
                    groupValue: themeState.mode,
                    onChanged: (v) => notifier.setMode(v!),
                    activeColor: c.primary,
                    secondary: Icon(
                      row.$3,
                      color: sel ? c.primary : c.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      row.$2,
                      style: TextStyle(
                        fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                        color: sel ? c.primary : c.textPrimary,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Colour palette ─────────────────────────────────────────────
          _Card(
            c: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Colour Theme',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Changes the accent colour across the whole app',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: allThemePalettes.map((palette) {
                      final sel = themeState.paletteId == palette.id;
                      // Always show the light-mode swatch so colours are vivid
                      final swatch = palette.light.primary;
                      return GestureDetector(
                        onTap: () => notifier.setPalette(palette.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: swatch.withOpacity(sel ? 0.15 : 0.07),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: sel ? swatch : c.border,
                              width: sel ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                ),
                                child: sel
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 11,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${palette.emoji} ${palette.name.split(' ').last}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: sel ? swatch : c.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ── Rent Settings ──────────────────────────────────────────────
          _Header('Rent Settings', c),
          _Card(
            c: c,
            child: Column(
              children: [
                _Tile(
                  Icons.calendar_today_outlined,
                  'Default Rent Due Day',
                  '5th of every month',
                  c,
                ),
                _Div(c),
                _Tile(
                  Icons.notifications_outlined,
                  'Reminder Days Before Due',
                  '5 days',
                  c,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Notifications ──────────────────────────────────────────────
          _Header('Notifications', c),
          _Card(
            c: c,
            child: _NotifToggles(c: c),
          ),

          const SizedBox(height: 14),

          // ── About ──────────────────────────────────────────────────────
          _Header('About', c),
          _Card(
            c: c,
            child: Column(
              children: [
                _Tile(Icons.info_outline, 'Version', '1.0.0', c),
                _Div(c),
                _Tile(Icons.description_outlined, 'Privacy Policy', '', c),
                _Div(c),
                _Tile(Icons.gavel_outlined, 'Terms of Service', '', c),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Notification toggles (stateful) ────────────────────────────────────────
class _NotifToggles extends StatefulWidget {
  final AppColorScheme c;
  const _NotifToggles({required this.c});
  @override
  State<_NotifToggles> createState() => _NotifTogglesState();
}

class _NotifTogglesState extends State<_NotifToggles> {
  bool rentDue = true, overdue = true, complaints = true, payments = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Column(
      children: [
        _SwTile(
          'Rent Due Reminders',
          rentDue,
          (v) => setState(() => rentDue = v),
          c,
        ),
        _Div(c),
        _SwTile(
          'Overdue Alerts',
          overdue,
          (v) => setState(() => overdue = v),
          c,
        ),
        _Div(c),
        _SwTile(
          'New Complaints',
          complaints,
          (v) => setState(() => complaints = v),
          c,
        ),
        _Div(c),
        _SwTile(
          'Payment Confirmations',
          payments,
          (v) => setState(() => payments = v),
          c,
        ),
      ],
    );
  }
}

// ── Shared helpers ──────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final String t;
  final AppColorScheme c;
  const _Header(this.t, this.c);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: c.textSecondary,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  final AppColorScheme c;
  const _Card({required this.child, required this.c});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: c.border),
    ),
    child: child,
  );
}

class _Div extends StatelessWidget {
  final AppColorScheme c;
  const _Div(this.c);
  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: c.border,
    indent: 16,
    endIndent: 16,
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final AppColorScheme c;
  const _Tile(this.icon, this.title, this.sub, this.c);
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: c.primary, size: 20),
    title: Text(title, style: TextStyle(fontSize: 14, color: c.textPrimary)),
    subtitle: sub.isNotEmpty
        ? Text(sub, style: TextStyle(fontSize: 12, color: c.textSecondary))
        : null,
    trailing: Icon(Icons.arrow_forward_ios, size: 13, color: c.textTertiary),
  );
}

class _SwTile extends StatelessWidget {
  final String title;
  final bool val;
  final ValueChanged<bool> onChanged;
  final AppColorScheme c;
  const _SwTile(this.title, this.val, this.onChanged, this.c);
  @override
  Widget build(BuildContext context) => SwitchListTile(
    dense: true,
    title: Text(title, style: TextStyle(fontSize: 14, color: c.textPrimary)),
    value: val,
    onChanged: onChanged,
    activeColor: c.primary,
  );
}
