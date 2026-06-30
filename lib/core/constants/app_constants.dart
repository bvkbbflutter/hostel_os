class AppConstants {
  AppConstants._();

  static const String appName = 'HostelOS';
  static const String appVersion = '1.0.0';

  // Hive Box Names
  static const String userBox = 'user_box';
  static const String hostelBox = 'hostel_box';
  static const String roomBox = 'room_box';
  static const String bedBox = 'bed_box';
  static const String residentBox = 'resident_box';
  static const String rentBox = 'rent_box';
  static const String notificationBox = 'notification_box';
  static const String syncQueueBox = 'sync_queue_box';
  static const String settingsBox = 'settings_box';
  static const String complaintBox = 'complaint_box';

  // Firestore Collections
  static const String usersCol = 'users';
  static const String hostelsCol = 'hostels';
  static const String branchesCol = 'branches';
  static const String roomsCol = 'rooms';
  static const String bedsCol = 'beds';
  static const String residentsCol = 'residents';
  static const String rentRecordsCol = 'rent_records';
  static const String notificationsCol = 'notifications';
  static const String complaintsCol = 'complaints';
  static const String syncLogsCol = 'sync_logs';
  static const String auditLogsCol = 'audit_logs';

  // Rent Status
  static const String rentPaid = 'paid';
  static const String rentPending = 'pending';
  static const String rentOverdue = 'overdue';
  static const String rentPartial = 'partial';
  static const String rentWaived = 'waived';

  // Bed Status
  static const String bedAvailable = 'available';
  static const String bedOccupied = 'occupied';
  static const String bedReserved = 'reserved';
  static const String bedMaintenance = 'maintenance';
  static const String bedBlocked = 'blocked';

  // Room Types
  static const String roomSingle = 'single';
  static const String roomDouble = 'double';
  static const String roomTriple = 'triple';
  static const String roomFourSharing = 'four_sharing';
  static const String roomSixSharing = 'six_sharing';
  static const String roomEightSharing = 'eight_sharing';

  // User Roles
  static const String roleSuperAdmin = 'super_admin';
  static const String roleOwner = 'owner';
  static const String roleManager = 'manager';
  static const String roleMaintenance = 'maintenance';
  static const String roleAccountant = 'accountant';
  static const String roleResident = 'resident';
  static const String roleLeasingExec = 'leasing_executive';

  // Reminder Days Before Due
  static const int reminderDaysBefore = 5;
  static const int overdueAfterDays = 5;

  // Sync
  static const int syncRetryMax = 3;
  static const Duration syncInterval = Duration(minutes: 15);

  // Pagination
  static const int pageSize = 20;
}
