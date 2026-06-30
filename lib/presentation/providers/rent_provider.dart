import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/data/models/rent_record_model.dart';
import 'package:hostel_os/domain/entities/rent_record_entity.dart';
import 'package:hostel_os/presentation/providers/auth_provider.dart';
import 'package:uuid/uuid.dart';

// ---- Providers ----

/// All rent records for the current hostel
final rentRecordsProvider =
    StreamProvider.family<List<RentRecordEntity>, String>(
        (ref, hostelId) {
  return FirebaseFirestore.instance
      .collection(AppConstants.rentRecordsCol)
      .where('hostelId', isEqualTo: hostelId)
      .orderBy('dueDate', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => RentRecordModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

/// Rent records for a specific month across all residents (for MonthlyRentStatusScreen)
final monthlyRentStatusProvider =
    StreamProvider.family<List<RentRecordEntity>, MonthlyRentFilter>(
        (ref, filter) {
  return FirebaseFirestore.instance
      .collection(AppConstants.rentRecordsCol)
      .where('hostelId', isEqualTo: filter.hostelId)
      .where('monthKey', isEqualTo: filter.monthKey)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => RentRecordModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

/// Rent records for a specific resident (all months)
final residentRentHistoryProvider =
    StreamProvider.family<List<RentRecordEntity>, String>((ref, residentId) {
  return FirebaseFirestore.instance
      .collection(AppConstants.rentRecordsCol)
      .where('residentId', isEqualTo: residentId)
      .orderBy('year', descending: true)
      .orderBy('month', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => RentRecordModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

/// Overdue records for a hostel
final overdueRentProvider =
    StreamProvider.family<List<RentRecordEntity>, String>((ref, hostelId) {
  return FirebaseFirestore.instance
      .collection(AppConstants.rentRecordsCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('status', whereIn: ['overdue', 'pending'])
      .snapshots()
      .map((snap) {
        final now = DateTime.now();
        return snap.docs
            .map((d) => RentRecordModel.fromFirestore(d.data(), d.id).toEntity())
            .where((r) => r.dueDate.isBefore(now) && !r.isPaid && !r.isWaived)
            .toList();
      });
});

// ---- Summary stats ----
final rentSummaryProvider =
    FutureProvider.family<RentSummary, String>((ref, hostelId) async {
  final snap = await FirebaseFirestore.instance
      .collection(AppConstants.rentRecordsCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('monthKey', isEqualTo: currentMonthKey())
      .get();

  final records =
      snap.docs.map((d) => RentRecordModel.fromFirestore(d.data(), d.id).toEntity()).toList();

  return RentSummary.fromRecords(records);
});

// ---- Rent Notifier ----
final rentNotifierProvider =
    AsyncNotifierProvider<RentNotifier, void>(() => RentNotifier());

class RentNotifier extends AsyncNotifier<void> {
  final _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  @override
  Future<void> build() async {}

  /// Creates rent records for a new resident for the current month
  Future<void> createInitialRentRecord({
    required String residentId,
    required String hostelId,
    required String roomId,
    required String bedId,
    required String residentName,
    required String bedNumber,
    required String roomNumber,
    required double monthlyRent,
    required double securityDeposit,
    double maintenanceCharges = 0,
    double electricityCharges = 0,
    double foodCharges = 0,
    int rentDueDay = 5,
  }) async {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final dueDate = DateTime(now.year, now.month, rentDueDay);
    final total = monthlyRent + maintenanceCharges + electricityCharges + foodCharges;

    final id = _uuid.v4();
    final model = RentRecordModel(
      id: id,
      residentId: residentId,
      hostelId: hostelId,
      roomId: roomId,
      bedId: bedId,
      residentName: residentName,
      bedNumber: bedNumber,
      roomNumber: roomNumber,
      monthKey: monthKey,
      month: now.month,
      year: now.year,
      rentAmount: monthlyRent,
      maintenanceCharges: maintenanceCharges,
      electricityCharges: electricityCharges,
      foodCharges: foodCharges,
      totalAmount: total,
      balanceDue: total,
      status: dueDate.isBefore(now) ? 'overdue' : 'pending',
      dueDate: dueDate,
      createdAt: now,
      updatedAt: now,
    );

    await _db.collection(AppConstants.rentRecordsCol).doc(id).set(model.toFirestore());

    // Cache in Hive
    final box = Hive.box<RentRecordModel>(AppConstants.rentBox);
    await box.put(id, model);
  }

  /// Generate rent records for ALL active residents for a new month
  /// Called at start of each month (or manually)
  Future<void> generateMonthlyRentRecords({
    required String hostelId,
    required int month,
    required int year,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final monthKey = '$year-${month.toString().padLeft(2, '0')}';

      // Get all active residents for this hostel
      final residentsSnap = await _db
          .collection(AppConstants.residentsCol)
          .where('hostelId', isEqualTo: hostelId)
          .where('status', isEqualTo: 'active')
          .get();

      if (residentsSnap.docs.isEmpty) return;

      final batch = _db.batch();
      final box = Hive.box<RentRecordModel>(AppConstants.rentBox);

      for (final doc in residentsSnap.docs) {
        final data = doc.data();
        final residentId = doc.id;
        final rentDueDay = data['rentDueDay'] ?? 5;
        final dueDate = DateTime(year, month, rentDueDay);
        final monthlyRent = (data['monthlyRent'] ?? 0).toDouble();
        final maintenanceCharges = (data['maintenanceCharges'] ?? 0).toDouble();
        final electricityCharges = (data['electricityCharges'] ?? 0).toDouble();
        final foodCharges = (data['foodCharges'] ?? 0).toDouble();
        final total = monthlyRent + maintenanceCharges + electricityCharges + foodCharges;

        // Check if record already exists
        final existing = await _db
            .collection(AppConstants.rentRecordsCol)
            .where('residentId', isEqualTo: residentId)
            .where('monthKey', isEqualTo: monthKey)
            .get();

        if (existing.docs.isNotEmpty) continue;

        final id = _uuid.v4();
        final model = RentRecordModel(
          id: id,
          residentId: residentId,
          hostelId: hostelId,
          roomId: data['roomId'] ?? '',
          bedId: data['bedId'] ?? '',
          residentName: data['fullName'] ?? '',
          bedNumber: data['bedNumber'] ?? '',
          roomNumber: data['roomNumber'] ?? '',
          monthKey: monthKey,
          month: month,
          year: year,
          rentAmount: monthlyRent,
          maintenanceCharges: maintenanceCharges,
          electricityCharges: electricityCharges,
          foodCharges: foodCharges,
          totalAmount: total,
          balanceDue: total,
          status: 'pending',
          dueDate: dueDate,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final ref = _db.collection(AppConstants.rentRecordsCol).doc(id);
        batch.set(ref, model.toFirestore());
        await box.put(id, model);
      }

      await batch.commit();
    });
  }

  /// Mark rent as PAID for a resident's specific month
  Future<void> markRentPaid({
    required String recordId,
    required double amountPaid,
    required String paymentMethod,
    String? transactionId,
    String? notes,
    required String collectedBy,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final now = DateTime.now();
      final receiptNumber = 'RCP-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${_uuid.v4().substring(0, 6).toUpperCase()}';

      // Get current record to check total
      final doc = await _db.collection(AppConstants.rentRecordsCol).doc(recordId).get();
      if (!doc.exists) throw Exception('Rent record not found');

      final record = RentRecordModel.fromFirestore(doc.data()!, doc.id).toEntity();
      final newAmountPaid = record.amountPaid + amountPaid;
      final newBalance = record.totalAmount - newAmountPaid;

      String newStatus;
      if (newBalance <= 0) {
        newStatus = 'paid';
      } else if (newAmountPaid > 0) {
        newStatus = 'partial';
      } else {
        newStatus = record.isLate ? 'overdue' : 'pending';
      }

      final update = {
        'amountPaid': newAmountPaid,
        'balanceDue': newBalance < 0 ? 0.0 : newBalance,
        'status': newStatus,
        'paidDate': newStatus == 'paid' ? Timestamp.fromDate(now) : null,
        'paymentMethod': paymentMethod,
        'transactionId': transactionId,
        'receiptNumber': receiptNumber,
        'collectedBy': collectedBy,
        'notes': notes,
        'updatedAt': Timestamp.fromDate(now),
      };

      await _db.collection(AppConstants.rentRecordsCol).doc(recordId).update(update);

      // Update Hive cache
      final box = Hive.box<RentRecordModel>(AppConstants.rentBox);
      final updatedModel = RentRecordModel(
        id: record.id,
        residentId: record.residentId,
        hostelId: record.hostelId,
        roomId: record.roomId,
        bedId: record.bedId,
        residentName: record.residentName,
        bedNumber: record.bedNumber,
        roomNumber: record.roomNumber,
        monthKey: record.monthKey,
        month: record.month,
        year: record.year,
        rentAmount: record.rentAmount,
        maintenanceCharges: record.maintenanceCharges,
        electricityCharges: record.electricityCharges,
        foodCharges: record.foodCharges,
        otherCharges: record.otherCharges,
        discount: record.discount,
        totalAmount: record.totalAmount,
        amountPaid: newAmountPaid,
        balanceDue: newBalance < 0 ? 0 : newBalance,
        status: newStatus,
        dueDate: record.dueDate,
        paidDate: newStatus == 'paid' ? now : record.paidDate,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
        receiptNumber: receiptNumber,
        collectedBy: collectedBy,
        notes: notes,
        reminderSentAt: record.reminderSentAt,
        reminderCount: record.reminderCount,
        createdAt: record.createdAt,
        updatedAt: now,
      );
      await box.put(recordId, updatedModel);
    });
  }

  /// Waive rent for a specific record
  Future<void> waiveRent({
    required String recordId,
    required String reason,
    required String waivedBy,
  }) async {
    final now = DateTime.now();
    await _db.collection(AppConstants.rentRecordsCol).doc(recordId).update({
      'status': 'waived',
      'notes': reason,
      'collectedBy': waivedBy,
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  /// Update overdue status for pending records past due date
  Future<void> refreshOverdueStatus(String hostelId) async {
    final now = DateTime.now();
    final snap = await _db
        .collection(AppConstants.rentRecordsCol)
        .where('hostelId', isEqualTo: hostelId)
        .where('status', isEqualTo: 'pending')
        .get();

    final batch = _db.batch();
    for (final doc in snap.docs) {
      final dueDate = (doc.data()['dueDate'] as Timestamp).toDate();
      if (dueDate.isBefore(now)) {
        batch.update(doc.reference, {
          'status': 'overdue',
          'updatedAt': Timestamp.fromDate(now),
        });
      }
    }
    await batch.commit();
  }
}

// ---- Helper classes ----
class MonthlyRentFilter {
  final String hostelId;
  final String monthKey;

  const MonthlyRentFilter({required this.hostelId, required this.monthKey});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyRentFilter &&
          hostelId == other.hostelId &&
          monthKey == other.monthKey;

  @override
  int get hashCode => hostelId.hashCode ^ monthKey.hashCode;
}

class RentSummary {
  final int totalRecords;
  final int paidCount;
  final int pendingCount;
  final int overdueCount;
  final int partialCount;
  final double totalCollected;
  final double totalPending;
  final double collectionRate;

  const RentSummary({
    required this.totalRecords,
    required this.paidCount,
    required this.pendingCount,
    required this.overdueCount,
    required this.partialCount,
    required this.totalCollected,
    required this.totalPending,
    required this.collectionRate,
  });

  factory RentSummary.fromRecords(List<RentRecordEntity> records) {
    if (records.isEmpty) {
      return const RentSummary(
        totalRecords: 0,
        paidCount: 0,
        pendingCount: 0,
        overdueCount: 0,
        partialCount: 0,
        totalCollected: 0,
        totalPending: 0,
        collectionRate: 0,
      );
    }
    final paid = records.where((r) => r.isPaid).length;
    final pending = records.where((r) => r.isPending).length;
    final overdue = records.where((r) => r.isOverdue).length;
    final partial = records.where((r) => r.isPartiallyPaid).length;
    final collected = records.fold(0.0, (s, r) => s + r.amountPaid);
    final pendingAmt = records.fold(0.0, (s, r) => s + r.balanceDue);
    final total = records.length;

    return RentSummary(
      totalRecords: total,
      paidCount: paid,
      pendingCount: pending,
      overdueCount: overdue,
      partialCount: partial,
      totalCollected: collected,
      totalPending: pendingAmt,
      collectionRate: total > 0 ? (paid / total) * 100 : 0,
    );
  }
}

String currentMonthKey() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}';
}
