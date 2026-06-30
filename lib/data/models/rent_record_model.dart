import 'package:hive/hive.dart';
import 'package:hostel_os/domain/entities/rent_record_entity.dart';

part 'rent_record_model.g.dart';

@HiveType(typeId: 3)
class RentRecordModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String residentId;
  @HiveField(2) final String hostelId;
  @HiveField(3) final String roomId;
  @HiveField(4) final String bedId;
  @HiveField(5) final String residentName;
  @HiveField(6) final String bedNumber;
  @HiveField(7) final String roomNumber;
  @HiveField(8) final String monthKey;
  @HiveField(9) final int month;
  @HiveField(10) final int year;
  @HiveField(11) final double rentAmount;
  @HiveField(12) final double maintenanceCharges;
  @HiveField(13) final double electricityCharges;
  @HiveField(14) final double foodCharges;
  @HiveField(15) final double otherCharges;
  @HiveField(16) final double discount;
  @HiveField(17) final double totalAmount;
  @HiveField(18) final double amountPaid;
  @HiveField(19) final double balanceDue;
  @HiveField(20) final String status;
  @HiveField(21) final DateTime dueDate;
  @HiveField(22) final DateTime? paidDate;
  @HiveField(23) final String? paymentMethod;
  @HiveField(24) final String? transactionId;
  @HiveField(25) final String? receiptNumber;
  @HiveField(26) final String? collectedBy;
  @HiveField(27) final String? notes;
  @HiveField(28) final String? reminderSentAt;
  @HiveField(29) final int reminderCount;
  @HiveField(30) final DateTime createdAt;
  @HiveField(31) final DateTime updatedAt;

  RentRecordModel({
    required this.id,
    required this.residentId,
    required this.hostelId,
    required this.roomId,
    required this.bedId,
    required this.residentName,
    required this.bedNumber,
    required this.roomNumber,
    required this.monthKey,
    required this.month,
    required this.year,
    required this.rentAmount,
    this.maintenanceCharges = 0,
    this.electricityCharges = 0,
    this.foodCharges = 0,
    this.otherCharges = 0,
    this.discount = 0,
    required this.totalAmount,
    this.amountPaid = 0,
    required this.balanceDue,
    required this.status,
    required this.dueDate,
    this.paidDate,
    this.paymentMethod,
    this.transactionId,
    this.receiptNumber,
    this.collectedBy,
    this.notes,
    this.reminderSentAt,
    this.reminderCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RentRecordModel.fromFirestore(Map<String, dynamic> data, String id) {
    return RentRecordModel(
      id: id,
      residentId: data['residentId'] ?? '',
      hostelId: data['hostelId'] ?? '',
      roomId: data['roomId'] ?? '',
      bedId: data['bedId'] ?? '',
      residentName: data['residentName'] ?? '',
      bedNumber: data['bedNumber'] ?? '',
      roomNumber: data['roomNumber'] ?? '',
      monthKey: data['monthKey'] ?? '',
      month: data['month'] ?? 1,
      year: data['year'] ?? DateTime.now().year,
      rentAmount: (data['rentAmount'] ?? 0).toDouble(),
      maintenanceCharges: (data['maintenanceCharges'] ?? 0).toDouble(),
      electricityCharges: (data['electricityCharges'] ?? 0).toDouble(),
      foodCharges: (data['foodCharges'] ?? 0).toDouble(),
      otherCharges: (data['otherCharges'] ?? 0).toDouble(),
      discount: (data['discount'] ?? 0).toDouble(),
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      amountPaid: (data['amountPaid'] ?? 0).toDouble(),
      balanceDue: (data['balanceDue'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      dueDate: (data['dueDate'] as dynamic)?.toDate() ?? DateTime.now(),
      paidDate: (data['paidDate'] as dynamic)?.toDate(),
      paymentMethod: data['paymentMethod'],
      transactionId: data['transactionId'],
      receiptNumber: data['receiptNumber'],
      collectedBy: data['collectedBy'],
      notes: data['notes'],
      reminderSentAt: data['reminderSentAt'],
      reminderCount: data['reminderCount'] ?? 0,
      createdAt: (data['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'residentId': residentId,
      'hostelId': hostelId,
      'roomId': roomId,
      'bedId': bedId,
      'residentName': residentName,
      'bedNumber': bedNumber,
      'roomNumber': roomNumber,
      'monthKey': monthKey,
      'month': month,
      'year': year,
      'rentAmount': rentAmount,
      'maintenanceCharges': maintenanceCharges,
      'electricityCharges': electricityCharges,
      'foodCharges': foodCharges,
      'otherCharges': otherCharges,
      'discount': discount,
      'totalAmount': totalAmount,
      'amountPaid': amountPaid,
      'balanceDue': balanceDue,
      'status': status,
      'dueDate': dueDate,
      'paidDate': paidDate,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'receiptNumber': receiptNumber,
      'collectedBy': collectedBy,
      'notes': notes,
      'reminderSentAt': reminderSentAt,
      'reminderCount': reminderCount,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  RentRecordEntity toEntity() {
    return RentRecordEntity(
      id: id,
      residentId: residentId,
      hostelId: hostelId,
      roomId: roomId,
      bedId: bedId,
      residentName: residentName,
      bedNumber: bedNumber,
      roomNumber: roomNumber,
      monthKey: monthKey,
      month: month,
      year: year,
      rentAmount: rentAmount,
      maintenanceCharges: maintenanceCharges,
      electricityCharges: electricityCharges,
      foodCharges: foodCharges,
      otherCharges: otherCharges,
      discount: discount,
      totalAmount: totalAmount,
      amountPaid: amountPaid,
      balanceDue: balanceDue,
      status: status,
      dueDate: dueDate,
      paidDate: paidDate,
      paymentMethod: paymentMethod,
      transactionId: transactionId,
      receiptNumber: receiptNumber,
      collectedBy: collectedBy,
      notes: notes,
      reminderSentAt: reminderSentAt,
      reminderCount: reminderCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory RentRecordModel.fromEntity(RentRecordEntity e) {
    return RentRecordModel(
      id: e.id,
      residentId: e.residentId,
      hostelId: e.hostelId,
      roomId: e.roomId,
      bedId: e.bedId,
      residentName: e.residentName,
      bedNumber: e.bedNumber,
      roomNumber: e.roomNumber,
      monthKey: e.monthKey,
      month: e.month,
      year: e.year,
      rentAmount: e.rentAmount,
      maintenanceCharges: e.maintenanceCharges,
      electricityCharges: e.electricityCharges,
      foodCharges: e.foodCharges,
      otherCharges: e.otherCharges,
      discount: e.discount,
      totalAmount: e.totalAmount,
      amountPaid: e.amountPaid,
      balanceDue: e.balanceDue,
      status: e.status,
      dueDate: e.dueDate,
      paidDate: e.paidDate,
      paymentMethod: e.paymentMethod,
      transactionId: e.transactionId,
      receiptNumber: e.receiptNumber,
      collectedBy: e.collectedBy,
      notes: e.notes,
      reminderSentAt: e.reminderSentAt,
      reminderCount: e.reminderCount,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }
}
