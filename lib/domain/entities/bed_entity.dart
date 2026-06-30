import 'package:equatable/equatable.dart';

class BedEntity extends Equatable {
  final String id;
  final String roomId;
  final String hostelId;
  final String bedNumber;
  final String status; // available, occupied, reserved, maintenance, blocked
  final String? currentResidentId;
  final String? currentResidentName;
  final DateTime? occupiedSince;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BedEntity({
    required this.id,
    required this.roomId,
    required this.hostelId,
    required this.bedNumber,
    required this.status,
    this.currentResidentId,
    this.currentResidentName,
    this.occupiedSince,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isAvailable => status == 'available';
  bool get isOccupied => status == 'occupied';
  bool get isReserved => status == 'reserved';
  bool get isUnderMaintenance => status == 'maintenance';
  bool get isBlocked => status == 'blocked';

  @override
  List<Object?> get props => [
        id,
        roomId,
        hostelId,
        bedNumber,
        status,
        currentResidentId,
        currentResidentName,
        occupiedSince,
        notes,
        createdAt,
        updatedAt,
      ];
}
