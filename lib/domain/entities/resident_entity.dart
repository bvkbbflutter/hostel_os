import 'package:equatable/equatable.dart';

class ResidentEntity extends Equatable {
  final String id;
  final String userId;
  final String hostelId;
  final String roomId;
  final String bedId;
  final String fullName;
  final String email;
  final String phone;
  final String? alternatePhone;
  final String? photoUrl;
  final String? aadhaarNumber;
  final String? aadhaarPhotoUrl;
  final String occupation; // student / working professional / other
  final String? companyOrCollege;
  final DateTime checkInDate;
  final DateTime? checkOutDate;
  final String tenantId; // auto-generated unique ID
  final double monthlyRent;
  final double securityDeposit;
  final int rentDueDay; // day of month rent is due (e.g. 5 = 5th of every month)
  final String status; // active / checked_out / notice_period
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ResidentEntity({
    required this.id,
    required this.userId,
    required this.hostelId,
    required this.roomId,
    required this.bedId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.alternatePhone,
    this.photoUrl,
    this.aadhaarNumber,
    this.aadhaarPhotoUrl,
    required this.occupation,
    this.companyOrCollege,
    required this.checkInDate,
    this.checkOutDate,
    required this.tenantId,
    required this.monthlyRent,
    required this.securityDeposit,
    this.rentDueDay = 5,
    required this.status,
    this.emergencyContactName,
    this.emergencyContactPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'active';
  bool get isCheckedOut => status == 'checked_out';
  bool get isInNoticePeriod => status == 'notice_period';

  @override
  List<Object?> get props => [
        id,
        userId,
        hostelId,
        roomId,
        bedId,
        fullName,
        email,
        phone,
        alternatePhone,
        photoUrl,
        aadhaarNumber,
        aadhaarPhotoUrl,
        occupation,
        companyOrCollege,
        checkInDate,
        checkOutDate,
        tenantId,
        monthlyRent,
        securityDeposit,
        rentDueDay,
        status,
        emergencyContactName,
        emergencyContactPhone,
        createdAt,
        updatedAt,
      ];
}
