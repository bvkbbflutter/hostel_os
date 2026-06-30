import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/data/models/hostel_model.dart';
import 'package:hostel_os/domain/entities/hostel_entity.dart';
import 'package:uuid/uuid.dart';

final _db = FirebaseFirestore.instance;

// --- Stream all hostels for an owner ---
final ownerHostelsProvider =
    StreamProvider.family<List<HostelEntity>, String>((ref, ownerId) {
  return _db
      .collection(AppConstants.hostelsCol)
      .where('ownerId', isEqualTo: ownerId)
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => HostelModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

// --- Single hostel ---
final hostelDetailProvider =
    StreamProvider.family<HostelEntity?, String>((ref, hostelId) {
  return _db
      .collection(AppConstants.hostelsCol)
      .doc(hostelId)
      .snapshots()
      .map((doc) => doc.exists
          ? HostelModel.fromFirestore(doc.data()!, doc.id).toEntity()
          : null);
});

// --- Search hostels ---
final hostelSearchProvider =
    FutureProvider.family<List<HostelEntity>, HostelSearchFilter>(
        (ref, filter) async {
  Query query = _db
      .collection(AppConstants.hostelsCol)
      .where('isActive', isEqualTo: true);

  if (filter.city != null && filter.city!.isNotEmpty) {
    query = query.where('city', isEqualTo: filter.city);
  }
  if (filter.type != null && filter.type!.isNotEmpty) {
    query = query.where('type', isEqualTo: filter.type);
  }

  final snap = await query.limit(50).get();
  final all = snap.docs
      .map((d) => HostelModel.fromFirestore(d.data() as Map<String, dynamic>, d.id).toEntity())
      .toList();

  // Client-side filters
  return all.where((h) {
    if (filter.minRent != null || filter.maxRent != null) return true; // room-level filter
    if (filter.query != null && filter.query!.isNotEmpty) {
      final q = filter.query!.toLowerCase();
      return h.name.toLowerCase().contains(q) ||
          h.city.toLowerCase().contains(q) ||
          h.address.toLowerCase().contains(q);
    }
    return true;
  }).toList();
});

// --- Hostel Notifier ---
final hostelNotifierProvider =
    AsyncNotifierProvider<HostelNotifier, void>(() => HostelNotifier());

class HostelNotifier extends AsyncNotifier<void> {
  final _uuid = const Uuid();

  @override
  Future<void> build() async {}

  Future<String> addHostel(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final model = HostelModel(
      id: id,
      ownerId: data['ownerId'],
      name: data['name'],
      description: data['description'] ?? '',
      address: data['address'],
      city: data['city'],
      state: data['state'],
      pincode: data['pincode'],
      latitude: data['latitude'] ?? 0.0,
      longitude: data['longitude'] ?? 0.0,
      phone: data['phone'],
      email: data['email'],
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      amenities: List<String>.from(data['amenities'] ?? []),
      type: data['type'] ?? 'co-ed',
      foodAvailable: data['foodAvailable'] ?? false,
      wifiAvailable: data['wifiAvailable'] ?? false,
      parkingAvailable: data['parkingAvailable'] ?? false,
      rating: 0.0,
      totalReviews: 0,
      totalRooms: 0,
      totalBeds: 0,
      availableBeds: 0,
      isActive: true,
      isVerified: false,
      createdAt: now,
      updatedAt: now,
    );

    await _db.collection(AppConstants.hostelsCol).doc(id).set(model.toFirestore());

    final box = Hive.box<HostelModel>(AppConstants.hostelBox);
    await box.put(id, model);

    return id;
  }

  Future<void> updateHostel(String hostelId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _db.collection(AppConstants.hostelsCol).doc(hostelId).update(data);
  }

  Future<void> deleteHostel(String hostelId) async {
    await _db.collection(AppConstants.hostelsCol).doc(hostelId).update({
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

class HostelSearchFilter {
  final String? query;
  final String? city;
  final String? type;
  final double? minRent;
  final double? maxRent;

  const HostelSearchFilter({
    this.query,
    this.city,
    this.type,
    this.minRent,
    this.maxRent,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HostelSearchFilter &&
          query == other.query &&
          city == other.city &&
          type == other.type &&
          minRent == other.minRent &&
          maxRent == other.maxRent;

  @override
  int get hashCode =>
      query.hashCode ^ city.hashCode ^ type.hashCode ^ minRent.hashCode ^ maxRent.hashCode;
}
