import 'package:equatable/equatable.dart';

class RoomEntity extends Equatable {
  final String id;
  final String hostelId;
  final String roomNumber;
  final String roomType; // single, double, triple, four_sharing, six_sharing, eight_sharing
  final int floor;
  final int totalBeds;
  final int availableBeds;
  final double monthlyRent;
  final double securityDeposit;
  final double maintenanceCharges;
  final double electricityCharges;
  final double foodCharges;
  final List<String> amenities;
  final String? photoUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoomEntity({
    required this.id,
    required this.hostelId,
    required this.roomNumber,
    required this.roomType,
    required this.floor,
    required this.totalBeds,
    required this.availableBeds,
    required this.monthlyRent,
    required this.securityDeposit,
    this.maintenanceCharges = 0,
    this.electricityCharges = 0,
    this.foodCharges = 0,
    this.amenities = const [],
    this.photoUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalMonthlyCharge =>
      monthlyRent + maintenanceCharges + electricityCharges + foodCharges;

  String get displayRoomType {
    switch (roomType) {
      case 'single':
        return 'Single';
      case 'double':
        return 'Double Sharing';
      case 'triple':
        return 'Triple Sharing';
      case 'four_sharing':
        return '4 Sharing';
      case 'six_sharing':
        return '6 Sharing';
      case 'eight_sharing':
        return '8 Sharing';
      default:
        return roomType;
    }
  }

  @override
  List<Object?> get props => [
        id,
        hostelId,
        roomNumber,
        roomType,
        floor,
        totalBeds,
        availableBeds,
        monthlyRent,
        securityDeposit,
        maintenanceCharges,
        electricityCharges,
        foodCharges,
        amenities,
        photoUrl,
        isActive,
        createdAt,
        updatedAt,
      ];
}
