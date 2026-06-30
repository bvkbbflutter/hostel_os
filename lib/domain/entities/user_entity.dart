import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String role;
  final String? hostelId;
  final String? branchId;
  final String? photoUrl;
  final Map<String, bool> permissions;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
    this.hostelId,
    this.branchId,
    this.photoUrl,
    this.permissions = const {},
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
  });

  bool get isOwner => role == 'owner';
  bool get isManager => role == 'manager';
  bool get isResident => role == 'resident';
  bool get isAccountant => role == 'accountant';
  bool get isMaintenance => role == 'maintenance';
  bool get isSuperAdmin => role == 'super_admin';

  bool hasPermission(String permission) {
    if (isOwner || isSuperAdmin) return true;
    return permissions[permission] ?? false;
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        phone,
        role,
        hostelId,
        branchId,
        photoUrl,
        permissions,
        isActive,
        createdAt,
        lastLoginAt,
      ];
}
