// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rent_record_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RentRecordModelAdapter extends TypeAdapter<RentRecordModel> {
  @override
  final int typeId = 3;

  @override
  RentRecordModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RentRecordModel(
      id: fields[0] as String,
      residentId: fields[1] as String,
      hostelId: fields[2] as String,
      roomId: fields[3] as String,
      bedId: fields[4] as String,
      residentName: fields[5] as String,
      bedNumber: fields[6] as String,
      roomNumber: fields[7] as String,
      monthKey: fields[8] as String,
      month: fields[9] as int,
      year: fields[10] as int,
      rentAmount: fields[11] as double,
      maintenanceCharges: fields[12] as double,
      electricityCharges: fields[13] as double,
      foodCharges: fields[14] as double,
      otherCharges: fields[15] as double,
      discount: fields[16] as double,
      totalAmount: fields[17] as double,
      amountPaid: fields[18] as double,
      balanceDue: fields[19] as double,
      status: fields[20] as String,
      dueDate: fields[21] as DateTime,
      paidDate: fields[22] as DateTime?,
      paymentMethod: fields[23] as String?,
      transactionId: fields[24] as String?,
      receiptNumber: fields[25] as String?,
      collectedBy: fields[26] as String?,
      notes: fields[27] as String?,
      reminderSentAt: fields[28] as String?,
      reminderCount: fields[29] as int,
      createdAt: fields[30] as DateTime,
      updatedAt: fields[31] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RentRecordModel obj) {
    writer
      ..writeByte(32)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.residentId)
      ..writeByte(2)..write(obj.hostelId)
      ..writeByte(3)..write(obj.roomId)
      ..writeByte(4)..write(obj.bedId)
      ..writeByte(5)..write(obj.residentName)
      ..writeByte(6)..write(obj.bedNumber)
      ..writeByte(7)..write(obj.roomNumber)
      ..writeByte(8)..write(obj.monthKey)
      ..writeByte(9)..write(obj.month)
      ..writeByte(10)..write(obj.year)
      ..writeByte(11)..write(obj.rentAmount)
      ..writeByte(12)..write(obj.maintenanceCharges)
      ..writeByte(13)..write(obj.electricityCharges)
      ..writeByte(14)..write(obj.foodCharges)
      ..writeByte(15)..write(obj.otherCharges)
      ..writeByte(16)..write(obj.discount)
      ..writeByte(17)..write(obj.totalAmount)
      ..writeByte(18)..write(obj.amountPaid)
      ..writeByte(19)..write(obj.balanceDue)
      ..writeByte(20)..write(obj.status)
      ..writeByte(21)..write(obj.dueDate)
      ..writeByte(22)..write(obj.paidDate)
      ..writeByte(23)..write(obj.paymentMethod)
      ..writeByte(24)..write(obj.transactionId)
      ..writeByte(25)..write(obj.receiptNumber)
      ..writeByte(26)..write(obj.collectedBy)
      ..writeByte(27)..write(obj.notes)
      ..writeByte(28)..write(obj.reminderSentAt)
      ..writeByte(29)..write(obj.reminderCount)
      ..writeByte(30)..write(obj.createdAt)
      ..writeByte(31)..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RentRecordModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
