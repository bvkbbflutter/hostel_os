import 'package:hive/hive.dart';
import 'package:hostel_os/domain/entities/hostel_entity.dart';

part 'hostel_model.g.dart';

@HiveType(typeId: 1)
class HostelModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String ownerId;
  @HiveField(2) final String name;
  @HiveField(3) final String description;
  @HiveField(4) final String address;
  @HiveField(5) final String city;
  @HiveField(6) final String state;
  @HiveField(7) final String pincode;
  @HiveField(8) final double latitude;
  @HiveField(9) final double longitude;
  @HiveField(10) final String phone;
  @HiveField(11) final String? email;
  @HiveField(12) final List<String> photoUrls;
  @HiveField(13) final List<String> amenities;
  @HiveField(14) final String type;
  @HiveField(15) final bool foodAvailable;
  @HiveField(16) final bool wifiAvailable;
  @HiveField(17) final bool parkingAvailable;
  @HiveField(18) final double rating;
  @HiveField(19) final int totalReviews;
  @HiveField(20) final int totalRooms;
  @HiveField(21) final int totalBeds;
  @HiveField(22) final int availableBeds;
  @HiveField(23) final bool isActive;
  @HiveField(24) final bool isVerified;
  @HiveField(25) final DateTime createdAt;
  @HiveField(26) final DateTime updatedAt;

  HostelModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.email,
    required this.photoUrls,
    required this.amenities,
    required this.type,
    required this.foodAvailable,
    required this.wifiAvailable,
    required this.parkingAvailable,
    required this.rating,
    required this.totalReviews,
    required this.totalRooms,
    required this.totalBeds,
    required this.availableBeds,
    required this.isActive,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HostelModel.fromFirestore(Map<String, dynamic> data, String id) {
    return HostelModel(
      id: id,
      ownerId: data['ownerId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      pincode: data['pincode'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      phone: data['phone'] ?? '',
      email: data['email'],
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      amenities: List<String>.from(data['amenities'] ?? []),
      type: data['type'] ?? 'co-ed',
      foodAvailable: data['foodAvailable'] ?? false,
      wifiAvailable: data['wifiAvailable'] ?? false,
      parkingAvailable: data['parkingAvailable'] ?? false,
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      totalRooms: data['totalRooms'] ?? 0,
      totalBeds: data['totalBeds'] ?? 0,
      availableBeds: data['availableBeds'] ?? 0,
      isActive: data['isActive'] ?? true,
      isVerified: data['isVerified'] ?? false,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'ownerId': ownerId,
    'name': name,
    'description': description,
    'address': address,
    'city': city,
    'state': state,
    'pincode': pincode,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone,
    'email': email,
    'photoUrls': photoUrls,
    'amenities': amenities,
    'type': type,
    'foodAvailable': foodAvailable,
    'wifiAvailable': wifiAvailable,
    'parkingAvailable': parkingAvailable,
    'rating': rating,
    'totalReviews': totalReviews,
    'totalRooms': totalRooms,
    'totalBeds': totalBeds,
    'availableBeds': availableBeds,
    'isActive': isActive,
    'isVerified': isVerified,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  HostelEntity toEntity() => HostelEntity(
    id: id, ownerId: ownerId, name: name, description: description,
    address: address, city: city, state: state, pincode: pincode,
    latitude: latitude, longitude: longitude, phone: phone, email: email,
    photoUrls: photoUrls, amenities: amenities, type: type,
    foodAvailable: foodAvailable, wifiAvailable: wifiAvailable,
    parkingAvailable: parkingAvailable, rating: rating,
    totalReviews: totalReviews, totalRooms: totalRooms,
    totalBeds: totalBeds, availableBeds: availableBeds,
    isActive: isActive, isVerified: isVerified,
    createdAt: createdAt, updatedAt: updatedAt,
  );
}
