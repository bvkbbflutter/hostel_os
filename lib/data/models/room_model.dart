import 'package:hive/hive.dart';
import 'package:hostel_os/domain/entities/room_entity.dart';

part 'room_model.g.dart';

@HiveType(typeId: 2)
class RoomModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String hostelId;
  @HiveField(2) final String roomNumber;
  @HiveField(3) final String roomType;
  @HiveField(4) final int floor;
  @HiveField(5) final int totalBeds;
  @HiveField(6) final int availableBeds;
  @HiveField(7) final double monthlyRent;
  @HiveField(8) final double securityDeposit;
  @HiveField(9) final double maintenanceCharges;
  @HiveField(10) final double electricityCharges;
  @HiveField(11) final double foodCharges;
  @HiveField(12) final List<String> amenities;
  @HiveField(13) final String? photoUrl;
  @HiveField(14) final bool isActive;
  @HiveField(15) final DateTime createdAt;
  @HiveField(16) final DateTime updatedAt;

  RoomModel({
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

  factory RoomModel.fromFirestore(Map<String, dynamic> data, String id) {
    return RoomModel(
      id: id,
      hostelId: data['hostelId'] ?? '',
      roomNumber: data['roomNumber'] ?? '',
      roomType: data['roomType'] ?? 'double',
      floor: data['floor'] ?? 0,
      totalBeds: data['totalBeds'] ?? 0,
      availableBeds: data['availableBeds'] ?? 0,
      monthlyRent: (data['monthlyRent'] ?? 0).toDouble(),
      securityDeposit: (data['securityDeposit'] ?? 0).toDouble(),
      maintenanceCharges: (data['maintenanceCharges'] ?? 0).toDouble(),
      electricityCharges: (data['electricityCharges'] ?? 0).toDouble(),
      foodCharges: (data['foodCharges'] ?? 0).toDouble(),
      amenities: List<String>.from(data['amenities'] ?? []),
      photoUrl: data['photoUrl'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'hostelId': hostelId,
    'roomNumber': roomNumber,
    'roomType': roomType,
    'floor': floor,
    'totalBeds': totalBeds,
    'availableBeds': availableBeds,
    'monthlyRent': monthlyRent,
    'securityDeposit': securityDeposit,
    'maintenanceCharges': maintenanceCharges,
    'electricityCharges': electricityCharges,
    'foodCharges': foodCharges,
    'amenities': amenities,
    'photoUrl': photoUrl,
    'isActive': isActive,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  RoomEntity toEntity() => RoomEntity(
    id: id, hostelId: hostelId, roomNumber: roomNumber, roomType: roomType,
    floor: floor, totalBeds: totalBeds, availableBeds: availableBeds,
    monthlyRent: monthlyRent, securityDeposit: securityDeposit,
    maintenanceCharges: maintenanceCharges, electricityCharges: electricityCharges,
    foodCharges: foodCharges, amenities: amenities, photoUrl: photoUrl,
    isActive: isActive, createdAt: createdAt, updatedAt: updatedAt,
  );
}
