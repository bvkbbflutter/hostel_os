import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:hostel_os/presentation/screens/auth/login_screen.dart';
import 'package:hostel_os/presentation/screens/auth/register_screen.dart';
import 'package:hostel_os/presentation/screens/auth/splash_screen.dart';
import 'package:hostel_os/presentation/screens/main_shell.dart';
import 'package:hostel_os/presentation/screens/dashboard/owner_dashboard.dart';
import 'package:hostel_os/presentation/screens/dashboard/manager_dashboard.dart';
import 'package:hostel_os/presentation/screens/hostel/hostel_list_screen.dart';
import 'package:hostel_os/presentation/screens/hostel/hostel_detail_screen.dart';
import 'package:hostel_os/presentation/screens/hostel/add_hostel_screen.dart';
import 'package:hostel_os/presentation/screens/rooms/room_list_screen.dart';
import 'package:hostel_os/presentation/screens/rooms/room_detail_screen.dart';
import 'package:hostel_os/presentation/screens/rooms/add_room_screen.dart';
import 'package:hostel_os/presentation/screens/beds/bed_grid_screen.dart';
import 'package:hostel_os/presentation/screens/residents/resident_list_screen.dart';
import 'package:hostel_os/presentation/screens/residents/resident_detail_screen.dart';
import 'package:hostel_os/presentation/screens/residents/add_resident_screen.dart';
import 'package:hostel_os/presentation/screens/rent/rent_dashboard_screen.dart';
import 'package:hostel_os/presentation/screens/rent/rent_collection_screen.dart';
import 'package:hostel_os/presentation/screens/rent/rent_history_screen.dart';
import 'package:hostel_os/presentation/screens/rent/monthly_rent_status_screen.dart';
import 'package:hostel_os/presentation/screens/search/hostel_search_screen.dart';
import 'package:hostel_os/presentation/screens/complaints/complaint_list_screen.dart';
import 'package:hostel_os/presentation/screens/complaints/add_complaint_screen.dart';
import 'package:hostel_os/presentation/screens/notifications/notification_screen.dart';
import 'package:hostel_os/presentation/screens/profile/profile_screen.dart';
import 'package:hostel_os/presentation/screens/settings/settings_screen.dart';
import 'package:hostel_os/presentation/screens/staff/manage_staff_screen.dart';
import 'package:hostel_os/presentation/screens/staff/add_staff_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(false);

  ref.listen(authStateProvider, (_, next) {
    authNotifier.value = !authNotifier.value;
  });

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authNotifier,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final isLoggedIn = authAsync.valueOrNull != null;
      final loc = state.matchedLocation;
      final isAuth = loc == AppRoutes.login || loc == AppRoutes.register;
      final isSplash = loc == AppRoutes.splash;
      if (isSplash) return null;
      if (!isLoggedIn && !isAuth) return AppRoutes.login;
      if (isLoggedIn && isAuth) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      // ── Auth (no shell) ────────────────────────────────────────────────
      GoRoute(path: AppRoutes.splash,   builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login,    builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),

      // ── Authenticated shell ────────────────────────────────────────────
      // Uses StatefulShellRoute so each tab has its own Navigator stack
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          // Branch 0 – Dashboard
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (_, __) => const _RoleDashboard(),
            ),
          ]),

          // Branch 1 – Hostels
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.hostels,
              builder: (_, __) => const HostelListScreen(),
              routes: [
                GoRoute(path: 'new', builder: (_, __) => const AddHostelScreen()),
                GoRoute(
                  path: ':hostelId',
                  builder: (_, s) => HostelDetailScreen(hostelId: s.pathParameters['hostelId']!),
                  routes: [
                    GoRoute(
                      path: 'rooms',
                      builder: (_, s) => RoomListScreen(hostelId: s.pathParameters['hostelId']!),
                      routes: [
                        GoRoute(path: 'new', builder: (_, s) => AddRoomScreen(hostelId: s.pathParameters['hostelId']!)),
                        GoRoute(
                          path: ':roomId',
                          builder: (_, s) => RoomDetailScreen(roomId: s.pathParameters['roomId']!),
                          routes: [
                            GoRoute(path: 'beds', builder: (_, s) => BedGridScreen(roomId: s.pathParameters['roomId']!)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ]),

          // Branch 2 – Residents
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.residents,
              builder: (_, __) => const ResidentListScreen(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (_, s) => AddResidentScreen(
                    hostelId: s.uri.queryParameters['hostelId'],
                  ),
                ),
                GoRoute(
                  path: ':residentId',
                  builder: (_, s) => ResidentDetailScreen(residentId: s.pathParameters['residentId']!),
                ),
              ],
            ),
          ]),

          // Branch 3 – Rent
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.rent,
              builder: (_, __) => const RentDashboardScreen(),
              routes: [
                GoRoute(path: 'monthly', builder: (_, __) => const MonthlyRentStatusScreen()),
                GoRoute(path: 'collect/:residentId',
                    builder: (_, s) => RentCollectionScreen(residentId: s.pathParameters['residentId']!)),
                GoRoute(path: 'history/:residentId',
                    builder: (_, s) => RentHistoryScreen(residentId: s.pathParameters['residentId']!)),
              ],
            ),
          ]),

          // Branch 4 – More (Complaints, Search, Profile, Staff)
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.more,
              builder: (_, __) => const MoreScreen(),
              routes: [
                GoRoute(path: 'search',       builder: (_, __) => const HostelSearchScreen()),
                GoRoute(path: 'complaints',   builder: (_, __) => const ComplaintListScreen(),
                  routes: [
                    GoRoute(path: 'new', builder: (_, __) => const AddComplaintScreen()),
                  ],
                ),
                GoRoute(path: 'notifications', builder: (_, __) => const NotificationScreen()),
                GoRoute(path: 'profile',       builder: (_, __) => const ProfileScreen()),
                GoRoute(path: 'settings',      builder: (_, __) => const SettingsScreen()),
                GoRoute(
                  path: 'staff',
                  builder: (_, __) => const ManageStaffScreen(),
                  routes: [
                    GoRoute(
                      path: 'new',
                      builder: (_, s) => AddStaffScreen(
                        hostelId: s.uri.queryParameters['hostelId'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});

// ── Role-aware dashboard widget ────────────────────────────────────────────
class _RoleDashboard extends ConsumerWidget {
  const _RoleDashboard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null) return const Center(child: CircularProgressIndicator());
    switch (user.role) {
      case 'manager':    return const ManagerDashboard();
      case 'accountant': return const AccountantDashboard();
      case 'resident':   return const ResidentDashboard();
      default:           return const OwnerDashboard();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Route path constants & helpers
// ─────────────────────────────────────────────────────────────────────────────
class AppRoutes {
  AppRoutes._();

  static const splash     = '/splash';
  static const login      = '/login';
  static const register   = '/register';
  static const dashboard  = '/dashboard';
  static const hostels    = '/hostels';
  static const residents  = '/residents';
  static const rent       = '/rent';
  static const more       = '/more';

  // ── Full paths (for context.go / context.push) ──────────────────────────
  static const addHostel  = '/hostels/new';
  static const addResident = '/residents/new';
  static const monthlyRent = '/rent/monthly';
  static const search      = '/more/search';
  static const complaints  = '/more/complaints';
  static const addComplaint = '/more/complaints/new';
  static const notifications = '/more/notifications';
  static const profile     = '/more/profile';
  static const settings    = '/more/settings';
  static const manageStaff = '/more/staff';
  static const addStaff    = '/more/staff/new';

  // ── Parameterised helpers ────────────────────────────────────────────────
  static String hostelDetail(String id)       => '/hostels/$id';
  static String roomList(String hostelId)     => '/hostels/$hostelId/rooms';
  static String addRoom(String hostelId)      => '/hostels/$hostelId/rooms/new';
  static String roomDetail(String hostelId, String roomId) => '/hostels/$hostelId/rooms/$roomId';
  static String bedGrid(String hostelId, String roomId)    => '/hostels/$hostelId/rooms/$roomId/beds';
  static String residentDetail(String id)     => '/residents/$id';
  static String rentCollect(String id)        => '/rent/collect/$id';
  static String rentHistory(String id)        => '/rent/history/$id';

  // ── Backward-compatible aliases (older screens reference these names) ────
  // NOTE: roomDetailPath/bedGridPath only take roomId (older call sites don't
  // have hostelId in scope). GoRouter can still resolve these via full push
  // from a location that already carries hostelId in context — but since our
  // screens call these with just roomId, we fall back to a flat lookup route.
  static const home = dashboard;
  static String hostelDetailPath(String id)        => hostelDetail(id);
  static String roomListPath(String hostelId)      => roomList(hostelId);
  static String addRoomPath(String hostelId)       => addRoom(hostelId);
  static String residentDetailPath(String id)      => residentDetail(id);
  static String rentCollectionPath(String id)      => rentCollect(id);
  static String rentHistoryPath(String id)         => rentHistory(id);
  static String addResidentWithHostel(String hostelId) => '$addResident?hostelId=$hostelId';
  static String addStaffWithHostel(String hostelId)    => '$addStaff?hostelId=$hostelId';
}
