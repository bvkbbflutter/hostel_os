import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/domain/entities/resident_entity.dart';
import 'package:hostel_os/presentation/providers/rent_provider.dart';
import 'package:hostel_os/presentation/providers/room_provider.dart';
import 'package:uuid/uuid.dart';

final _db = FirebaseFirestore.instance;

ResidentEntity _residentFromFirestore(Map<String, dynamic> data, String id) {
  return ResidentEntity(
    id: id,
    userId: data['userId'] ?? '',
    hostelId: data['hostelId'] ?? '',
    roomId: data['roomId'] ?? '',
    bedId: data['bedId'] ?? '',
    fullName: data['fullName'] ?? '',
    email: data['email'] ?? '',
    phone: data['phone'] ?? '',
    alternatePhone: data['alternatePhone'],
    photoUrl: data['photoUrl'],
    aadhaarNumber: data['aadhaarNumber'],
    aadhaarPhotoUrl: data['aadhaarPhotoUrl'],
    occupation: data['occupation'] ?? 'student',
    companyOrCollege: data['companyOrCollege'],
    checkInDate:
        (data['checkInDate'] as dynamic)?.toDate() ?? DateTime.now(),
    checkOutDate: (data['checkOutDate'] as dynamic)?.toDate(),
    tenantId: data['tenantId'] ?? '',
    monthlyRent: (data['monthlyRent'] ?? 0).toDouble(),
    securityDeposit: (data['securityDeposit'] ?? 0).toDouble(),
    rentDueDay: data['rentDueDay'] ?? 5,
    status: data['status'] ?? 'active',
    emergencyContactName: data['emergencyContactName'],
    emergencyContactPhone: data['emergencyContactPhone'],
    createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
  );
}

// --- All active residents for a hostel ---
final residentsProvider =
    StreamProvider.family<List<ResidentEntity>, String>((ref, hostelId) {
  return _db
      .collection(AppConstants.residentsCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('status', isEqualTo: 'active')
      .orderBy('fullName')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => _residentFromFirestore(d.data(), d.id))
          .toList());
});

// --- Single resident ---
final residentDetailProvider =
    StreamProvider.family<ResidentEntity?, String>((ref, residentId) {
  return _db
      .collection(AppConstants.residentsCol)
      .doc(residentId)
      .snapshots()
      .map((doc) => doc.exists
          ? _residentFromFirestore(doc.data()!, doc.id)
          : null);
});

// --- Residents with pending/overdue rent ---
final residentsWithRentDueProvider =
    StreamProvider.family<List<ResidentEntity>, String>((ref, hostelId) {
  return _db
      .collection(AppConstants.residentsCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('status', isEqualTo: 'active')
      .snapshots()
      .asyncMap((snap) async {
    final residents = snap.docs
        .map((d) => _residentFromFirestore(d.data(), d.id))
        .toList();

    // Filter residents who have unpaid rent this month
    final monthKey = currentMonthKey();
    final List<ResidentEntity> withDue = [];
    for (final resident in residents) {
      final rentSnap = await _db
          .collection(AppConstants.rentRecordsCol)
          .where('residentId', isEqualTo: resident.id)
          .where('monthKey', isEqualTo: monthKey)
          .where('status', whereIn: ['pending', 'overdue', 'partial'])
          .get();
      if (rentSnap.docs.isNotEmpty) withDue.add(resident);
    }
    return withDue;
  });
});

// --- Resident Notifier ---
final residentNotifierProvider =
    AsyncNotifierProvider<ResidentNotifier, void>(() => ResidentNotifier());

class ResidentNotifier extends AsyncNotifier<void> {
  final _uuid = const Uuid();

  @override
  Future<void> build() async {}

  Future<String> addResident(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    String residentId = '';
    state = await AsyncValue.guard(() async {
      final now = DateTime.now();
      final id = _uuid.v4();
      final tenantId = 'TNT-${now.year}${now.month.toString().padLeft(2, '0')}-${id.substring(0, 6).toUpperCase()}';

      final residentData = {
        'userId': data['userId'] ?? id,
        'hostelId': data['hostelId'],
        'roomId': data['roomId'],
        'bedId': data['bedId'],
        'fullName': data['fullName'],
        'email': data['email'],
        'phone': data['phone'],
        'alternatePhone': data['alternatePhone'],
        'photoUrl': data['photoUrl'],
        'aadhaarNumber': data['aadhaarNumber'],
        'occupation': data['occupation'] ?? 'student',
        'companyOrCollege': data['companyOrCollege'],
        'checkInDate': Timestamp.fromDate(data['checkInDate'] ?? now),
        'tenantId': tenantId,
        'monthlyRent': data['monthlyRent'],
        'securityDeposit': data['securityDeposit'],
        'maintenanceCharges': data['maintenanceCharges'] ?? 0,
        'electricityCharges': data['electricityCharges'] ?? 0,
        'foodCharges': data['foodCharges'] ?? 0,
        'bedNumber': data['bedNumber'],
        'roomNumber': data['roomNumber'],
        'rentDueDay': data['rentDueDay'] ?? 5,
        'status': 'active',
        'emergencyContactName': data['emergencyContactName'],
        'emergencyContactPhone': data['emergencyContactPhone'],
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      };

      await _db.collection(AppConstants.residentsCol).doc(id).set(residentData);
      residentId = id;

      // Mark bed as occupied
      await ref.read(roomNotifierProvider.notifier).updateBedStatus(
          data['bedId'], 'occupied', id, data['fullName']);

      // Update room available beds count
      await _db.collection(AppConstants.roomsCol).doc(data['roomId']).update({
        'availableBeds': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update hostel available beds count
      await _db.collection(AppConstants.hostelsCol).doc(data['hostelId']).update({
        'availableBeds': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create first month rent record
      await ref.read(rentNotifierProvider.notifier).createInitialRentRecord(
        residentId: id,
        hostelId: data['hostelId'],
        roomId: data['roomId'],
        bedId: data['bedId'],
        residentName: data['fullName'],
        bedNumber: data['bedNumber'],
        roomNumber: data['roomNumber'],
        monthlyRent: (data['monthlyRent'] as num).toDouble(),
        securityDeposit: (data['securityDeposit'] as num).toDouble(),
        maintenanceCharges: (data['maintenanceCharges'] as num? ?? 0).toDouble(),
        electricityCharges: (data['electricityCharges'] as num? ?? 0).toDouble(),
        foodCharges: (data['foodCharges'] as num? ?? 0).toDouble(),
        rentDueDay: data['rentDueDay'] ?? 5,
      );
    });
    return residentId;
  }

  Future<void> checkOutResident({
    required String residentId,
    required String hostelId,
    required String roomId,
    required String bedId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final now = DateTime.now();

      // Update resident status
      await _db.collection(AppConstants.residentsCol).doc(residentId).update({
        'status': 'checked_out',
        'checkOutDate': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      // Free up bed
      await ref.read(roomNotifierProvider.notifier).updateBedStatus(
          bedId, 'available', null, null);

      // Update room available beds count
      await _db.collection(AppConstants.roomsCol).doc(roomId).update({
        'availableBeds': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update hostel available beds count
      await _db.collection(AppConstants.hostelsCol).doc(hostelId).update({
        'availableBeds': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
