import 'package:equatable/equatable.dart';

/// Represents one month's rent record for a resident.
/// Every resident gets a rent record created at the start of each month.
/// The status tracks whether rent has been paid for that specific month.
class RentRecordEntity extends Equatable {
  final String id;
  final String residentId;
  final String hostelId;
  final String roomId;
  final String bedId;
  final String residentName;
  final String bedNumber;
  final String roomNumber;

  /// Year and month this record is for, e.g. "2025-01"
  final String monthKey; // format: YYYY-MM

  final int month; // 1-12
  final int year;

  final double rentAmount;
  final double maintenanceCharges;
  final double electricityCharges;
  final double foodCharges;
  final double otherCharges;
  final double discount;
  final double totalAmount;

  final double amountPaid;
  final double balanceDue;

  /// paid / pending / overdue / partial / waived
  final String status;

  final DateTime dueDate;
  final DateTime? paidDate;
  final String? paymentMethod; // cash, upi, bank_transfer, card, online
  final String? transactionId;
  final String? receiptNumber;
  final String? collectedBy; // userId of staff who collected
  final String? notes;
  final String? reminderSentAt;
  final int reminderCount;

  final DateTime createdAt;
  final DateTime updatedAt;

  const RentRecordEntity({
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

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isOverdue => status == 'overdue';
  bool get isPartiallyPaid => status == 'partial';
  bool get isWaived => status == 'waived';

  bool get isLate =>
      !isPaid && !isWaived && DateTime.now().isAfter(dueDate);

  int get daysOverdue {
    if (!isLate) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  String get monthLabel {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];
    return '${months[month - 1]} $year';
  }

  @override
  List<Object?> get props => [
        id,
        residentId,
        hostelId,
        roomId,
        bedId,
        residentName,
        bedNumber,
        roomNumber,
        monthKey,
        month,
        year,
        rentAmount,
        maintenanceCharges,
        electricityCharges,
        foodCharges,
        otherCharges,
        discount,
        totalAmount,
        amountPaid,
        balanceDue,
        status,
        dueDate,
        paidDate,
        paymentMethod,
        transactionId,
        receiptNumber,
        collectedBy,
        notes,
        reminderSentAt,
        reminderCount,
        createdAt,
        updatedAt,
      ];
}
