import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/data/models/room_model.dart';
import 'package:hostel_os/domain/entities/bed_entity.dart';
import 'package:hostel_os/domain/entities/room_entity.dart';
import 'package:uuid/uuid.dart';

final _db = FirebaseFirestore.instance;

// --- Rooms for a hostel ---
final roomsProvider =
    StreamProvider.family<List<RoomEntity>, String>((ref, hostelId) {
  return _db
      .collection(AppConstants.roomsCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('isActive', isEqualTo: true)
      .orderBy('roomNumber')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => RoomModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

// --- Single room ---
final roomDetailProvider =
    StreamProvider.family<RoomEntity?, String>((ref, roomId) {
  return _db
      .collection(AppConstants.roomsCol)
      .doc(roomId)
      .snapshots()
      .map((doc) => doc.exists
          ? RoomModel.fromFirestore(doc.data()!, doc.id).toEntity()
          : null);
});

// --- Beds for a room ---
final bedsProvider =
    StreamProvider.family<List<BedEntity>, String>((ref, roomId) {
  return _db
      .collection(AppConstants.bedsCol)
      .where('roomId', isEqualTo: roomId)
      .orderBy('bedNumber')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => _bedFromFirestore(d.data(), d.id))
          .toList());
});

BedEntity _bedFromFirestore(Map<String, dynamic> data, String id) {
  return BedEntity(
    id: id,
    roomId: data['roomId'] ?? '',
    hostelId: data['hostelId'] ?? '',
    bedNumber: data['bedNumber'] ?? '',
    status: data['status'] ?? 'available',
    currentResidentId: data['currentResidentId'],
    currentResidentName: data['currentResidentName'],
    occupiedSince: (data['occupiedSince'] as dynamic)?.toDate(),
    notes: data['notes'],
    createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
  );
}

// --- Room Notifier ---
final roomNotifierProvider =
    AsyncNotifierProvider<RoomNotifier, void>(() => RoomNotifier());

class RoomNotifier extends AsyncNotifier<void> {
  final _uuid = const Uuid();

  @override
  Future<void> build() async {}

  Future<String> addRoom(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final id = _uuid.v4();
    final now = DateTime.now();
    final totalBeds = data['totalBeds'] as int;

    final model = RoomModel(
      id: id,
      hostelId: data['hostelId'],
      roomNumber: data['roomNumber'],
      roomType: data['roomType'],
      floor: data['floor'] ?? 0,
      totalBeds: totalBeds,
      availableBeds: totalBeds,
      monthlyRent: (data['monthlyRent'] as num).toDouble(),
      securityDeposit: (data['securityDeposit'] as num).toDouble(),
      maintenanceCharges: (data['maintenanceCharges'] as num? ?? 0).toDouble(),
      electricityCharges: (data['electricityCharges'] as num? ?? 0).toDouble(),
      foodCharges: (data['foodCharges'] as num? ?? 0).toDouble(),
      amenities: List<String>.from(data['amenities'] ?? []),
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    await _db.collection(AppConstants.roomsCol).doc(id).set(model.toFirestore());

    // Auto-create beds
    final bedBatch = _db.batch();
    for (int i = 1; i <= totalBeds; i++) {
      final bedId = _uuid.v4();
      final bedRef = _db.collection(AppConstants.bedsCol).doc(bedId);
      bedBatch.set(bedRef, {
        'id': bedId,
        'roomId': id,
        'hostelId': data['hostelId'],
        'bedNumber': 'Bed-$i',
        'status': 'available',
        'currentResidentId': null,
        'currentResidentName': null,
        'occupiedSince': null,
        'notes': null,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
    }
    await bedBatch.commit();

    // Update hostel room/bed counts
    await _db.collection(AppConstants.hostelsCol).doc(data['hostelId']).update({
      'totalRooms': FieldValue.increment(1),
      'totalBeds': FieldValue.increment(totalBeds),
      'availableBeds': FieldValue.increment(totalBeds),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final box = Hive.box<RoomModel>(AppConstants.roomBox);
    await box.put(id, model);

    state = const AsyncData(null);
    return id;
  }

  Future<void> updateRoom(String roomId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _db.collection(AppConstants.roomsCol).doc(roomId).update(data);
  }

  Future<void> updateBedStatus(
      String bedId, String status, String? residentId, String? residentName) async {
    await _db.collection(AppConstants.bedsCol).doc(bedId).update({
      'status': status,
      'currentResidentId': residentId,
      'currentResidentName': residentName,
      'occupiedSince':
          status == 'occupied' ? Timestamp.fromDate(DateTime.now()) : null,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
