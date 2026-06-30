import 'package:equatable/equatable.dart';

class HostelEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;
  final String phone;
  final String? email;
  final List<String> photoUrls;
  final List<String> amenities;
  final String type; // boys / girls / co-ed
  final bool foodAvailable;
  final bool wifiAvailable;
  final bool parkingAvailable;
  final double rating;
  final int totalReviews;
  final int totalRooms;
  final int totalBeds;
  final int availableBeds;
  final bool isActive;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HostelEntity({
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
    this.photoUrls = const [],
    this.amenities = const [],
    required this.type,
    this.foodAvailable = false,
    this.wifiAvailable = false,
    this.parkingAvailable = false,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.totalRooms = 0,
    this.totalBeds = 0,
    this.availableBeds = 0,
    this.isActive = true,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  double get occupancyRate =>
      totalBeds > 0 ? ((totalBeds - availableBeds) / totalBeds) * 100 : 0;

  @override
  List<Object?> get props => [
        id,
        ownerId,
        name,
        description,
        address,
        city,
        state,
        pincode,
        latitude,
        longitude,
        phone,
        email,
        photoUrls,
        amenities,
        type,
        foodAvailable,
        wifiAvailable,
        parkingAvailable,
        rating,
        totalReviews,
        totalRooms,
        totalBeds,
        availableBeds,
        isActive,
        isVerified,
        createdAt,
        updatedAt,
      ];
}
