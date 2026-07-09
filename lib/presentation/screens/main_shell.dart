import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/core/router/app_router.dart';
import 'package:hostel_os/core/theme/app_theme.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/providers/theme_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  MainShell — wraps StatefulShellRoute, provides responsive nav
// ─────────────────────────────────────────────────────────────────────────────
class MainShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isWide = MediaQuery.of(context).size.width >= 720;
    final tabs = _tabsForRole(user?.role ?? 'owner');

    if (isWide) {
      return _WideSidebar(shell: navigationShell, tabs: tabs, user: user);
    }
    return _BottomNav(shell: navigationShell, tabs: tabs);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Tab definitions
// ─────────────────────────────────────────────────────────────────────────────
class _Tab {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _Tab(this.label, this.icon, this.activeIcon);
}

List<_Tab> _tabsForRole(String role) {
  switch (role) {
    case 'owner':
    case 'manager':
      return const [
        _Tab('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
        _Tab('Hostels', Icons.apartment_outlined, Icons.apartment),
        _Tab('Residents', Icons.people_outline, Icons.people),
        _Tab('Rent', Icons.payments_outlined, Icons.payments),
        _Tab('More', Icons.grid_view_outlined, Icons.grid_view),
      ];
    case 'accountant':
      return const [
        _Tab('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
        _Tab('Hostels', Icons.apartment_outlined, Icons.apartment),
        _Tab('Residents', Icons.people_outline, Icons.people),
        _Tab('Rent', Icons.payments_outlined, Icons.payments),
        _Tab('More', Icons.grid_view_outlined, Icons.grid_view),
      ];
    case 'resident':
      return const [
        _Tab('Home', Icons.home_outlined, Icons.home),
        _Tab('Hostels', Icons.apartment_outlined, Icons.apartment),
        _Tab('Residents', Icons.people_outline, Icons.people),
        _Tab('Rent', Icons.payments_outlined, Icons.payments),
        _Tab('More', Icons.grid_view_outlined, Icons.grid_view),
      ];
    default:
      return const [
        _Tab('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
        _Tab('Hostels', Icons.apartment_outlined, Icons.apartment),
        _Tab('Residents', Icons.people_outline, Icons.people),
        _Tab('Rent', Icons.payments_outlined, Icons.payments),
        _Tab('More', Icons.grid_view_outlined, Icons.grid_view),
      ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Mobile: Bottom Navigation Bar
// ─────────────────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final StatefulNavigationShell shell;
  final List<_Tab> tabs;
  const _BottomNav({required this.shell, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final c = AppColorScheme.of(context);
    return Scaffold(
      // The shell IS the body — it renders the current branch's navigator
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(tabs.length, (i) {
                final tab = tabs[i];
                final isSelected = shell.currentIndex == i;
                return Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? c.primary.withOpacity(0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              isSelected ? tab.activeIcon : tab.icon,
                              color: isSelected ? c.primary : c.textTertiary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isSelected ? c.primary : c.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Web/Desktop/macOS: Side Navigation Rail
// ─────────────────────────────────────────────────────────────────────────────
class _WideSidebar extends ConsumerWidget {
  final StatefulNavigationShell shell;
  final List<_Tab> tabs;
  final dynamic user;
  const _WideSidebar({
    required this.shell,
    required this.tabs,
    required this.user,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final isVeryWide = MediaQuery.of(context).size.width >= 1100;
    final sidebarWidth = isVeryWide ? 220.0 : 68.0;

    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────────────────────
          SizedBox(
            width: sidebarWidth,
            child: Container(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(right: BorderSide(color: c.border)),
              ),
              child: Column(
                children: [
                  // Logo
                  const SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isVeryWide ? 16 : 8,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.apartment_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        if (isVeryWide) ...[
                          const SizedBox(width: 10),
                          Text(
                            'HostelOS',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: c.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  // Nav items
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: isVeryWide ? 10 : 6,
                        vertical: 4,
                      ),
                      itemCount: tabs.length,
                      itemBuilder: (ctx, i) {
                        final tab = tabs[i];
                        final isSelected = shell.currentIndex == i;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => shell.goBranch(
                                i,
                                initialLocation: i == shell.currentIndex,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: EdgeInsets.symmetric(
                                  horizontal: isVeryWide ? 12 : 0,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? c.primary.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(
                                          color: c.primary.withOpacity(0.25),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: isVeryWide
                                      ? MainAxisAlignment.start
                                      : MainAxisAlignment.center,
                                  children: [
                                    if (!isVeryWide)
                                      SizedBox(
                                        width: double.infinity,
                                        child: Icon(
                                          isSelected
                                              ? tab.activeIcon
                                              : tab.icon,
                                          color: isSelected
                                              ? c.primary
                                              : c.textSecondary,
                                          size: 22,
                                        ),
                                      )
                                    else ...[
                                      Icon(
                                        isSelected ? tab.activeIcon : tab.icon,
                                        color: isSelected
                                            ? c.primary
                                            : c.textSecondary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        tab.label,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? c.primary
                                              : c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // User + logout at bottom
                  const Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.all(isVeryWide ? 12 : 8),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: c.primaryLight.withOpacity(0.3),
                          child: Text(
                            user?.fullName.isNotEmpty == true
                                ? user!.fullName[0].toUpperCase()
                                : 'U',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: c.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (isVeryWide && user != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  user!.fullName.split(' ').first,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: c.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  user!.role[0].toUpperCase() +
                                      user!.role.substring(1),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Dark/light toggle
                          Consumer(
                            builder: (ctx, ref, _) {
                              final mode =
                                  ref.watch(themeProvider).valueOrNull?.mode ??
                                  ThemeMode.system;
                              final isDark =
                                  mode == ThemeMode.dark ||
                                  (mode == ThemeMode.system &&
                                      MediaQuery.of(ctx).platformBrightness ==
                                          Brightness.dark);
                              return IconButton(
                                icon: Icon(
                                  isDark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  size: 18,
                                  color: c.textTertiary,
                                ),
                                tooltip: isDark
                                    ? 'Switch to Light'
                                    : 'Switch to Dark',
                                onPressed: () => ref
                                    .read(themeProvider.notifier)
                                    .toggleDarkLight(),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.logout,
                              size: 18,
                              color: c.textTertiary,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(authNotifierProvider.notifier)
                                  .signOut();
                              if (context.mounted) context.go(AppRoutes.login);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────────
          Expanded(child: shell),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  More Screen — shown in the 5th tab
// ─────────────────────────────────────────────────────────────────────────────
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColorScheme.of(context);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: const Text('More'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer(
            builder: (ctx, ref, _) {
              final mode =
                  ref.watch(themeProvider).valueOrNull?.mode ??
                  ThemeMode.system;
              final isDark =
                  mode == ThemeMode.dark ||
                  (mode == ThemeMode.system &&
                      MediaQuery.of(ctx).platformBrightness == Brightness.dark);
              return IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                onPressed: () =>
                    ref.read(themeProvider.notifier).toggleDarkLight(),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User card
          if (user != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: c.primaryLight.withOpacity(0.3),
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : 'U',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: c.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user.email,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: c.primaryLight.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            user.role.toUpperCase(),
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          Text(
            'Actions',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _moreTile(
            context,
            Icons.search,
            'Search Hostels',
            c.primary,
            AppRoutes.search,
          ),
          _moreTile(
            context,
            Icons.calendar_month_outlined,
            'Monthly Rent Status',
            AppColors.success,
            AppRoutes.monthlyRent,
          ),
          _moreTile(
            context,
            Icons.report_problem_outlined,
            'Complaints',
            AppColors.warning,
            AppRoutes.complaints,
          ),
          _moreTile(
            context,
            Icons.notifications_outlined,
            'Notifications',
            c.info,
            AppRoutes.notifications,
          ),

          if (user?.role == 'owner') ...[
            const SizedBox(height: 16),
            Text(
              'Management',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            _moreTile(
              context,
              Icons.badge_outlined,
              'Staff & Managers',
              c.primary,
              AppRoutes.manageStaff,
            ),
          ],

          const SizedBox(height: 16),
          Text(
            'Account',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          _moreTile(
            context,
            Icons.person_outline,
            'Profile',
            c.textSecondary,
            AppRoutes.profile,
          ),
          _moreTile(
            context,
            Icons.settings_outlined,
            'Settings',
            c.textSecondary,
            AppRoutes.settings,
          ),
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.errorLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.logout, color: AppColors.error),
              ),
              title: const Text(
                'Sign Out',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: c.textTertiary,
              ),
              onTap: () async {
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) context.go(AppRoutes.login);
              },
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _moreTile(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    String route,
  ) {
    final c = AppColorScheme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w600)),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: c.textTertiary,
        ),
        onTap: () => context.push(route),
      ),
    );
  }
}
