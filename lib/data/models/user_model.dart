import 'package:hive/hive.dart';
import 'package:hostel_os/domain/entities/user_entity.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final String phone;

  @HiveField(4)
  final String role;

  @HiveField(5)
  final String? hostelId;

  @HiveField(6)
  final String? branchId;

  @HiveField(7)
  final String? photoUrl;

  @HiveField(8)
  final Map<String, bool> permissions;

  @HiveField(9)
  final bool isActive;

  @HiveField(10)
  final DateTime createdAt;

  @HiveField(11)
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
    this.hostelId,
    this.branchId,
    this.photoUrl,
    required this.permissions,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'resident',
      hostelId: data['hostelId'],
      branchId: data['branchId'],
      photoUrl: data['photoUrl'],
      permissions: Map<String, bool>.from(data['permissions'] ?? {}),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'role': role,
      'hostelId': hostelId,
      'branchId': branchId,
      'photoUrl': photoUrl,
      'permissions': permissions,
      'isActive': isActive,
      'createdAt': createdAt,
      'lastLoginAt': lastLoginAt,
    };
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      email: email,
      fullName: fullName,
      phone: phone,
      role: role,
      hostelId: hostelId,
      branchId: branchId,
      photoUrl: photoUrl,
      permissions: permissions,
      isActive: isActive,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt,
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      fullName: entity.fullName,
      phone: entity.phone,
      role: entity.role,
      hostelId: entity.hostelId,
      branchId: entity.branchId,
      photoUrl: entity.photoUrl,
      permissions: entity.permissions,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      lastLoginAt: entity.lastLoginAt,
    );
  }
}
