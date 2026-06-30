// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_model.dart';

class RoomModelAdapter extends TypeAdapter<RoomModel> {
  @override
  final int typeId = 2;

  @override
  RoomModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoomModel(
      id: fields[0] as String,
      hostelId: fields[1] as String,
      roomNumber: fields[2] as String,
      roomType: fields[3] as String,
      floor: fields[4] as int,
      totalBeds: fields[5] as int,
      availableBeds: fields[6] as int,
      monthlyRent: fields[7] as double,
      securityDeposit: fields[8] as double,
      maintenanceCharges: fields[9] as double,
      electricityCharges: fields[10] as double,
      foodCharges: fields[11] as double,
      amenities: (fields[12] as List).cast<String>(),
      photoUrl: fields[13] as String?,
      isActive: fields[14] as bool,
      createdAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RoomModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.hostelId)
      ..writeByte(2)..write(obj.roomNumber)
      ..writeByte(3)..write(obj.roomType)
      ..writeByte(4)..write(obj.floor)
      ..writeByte(5)..write(obj.totalBeds)
      ..writeByte(6)..write(obj.availableBeds)
      ..writeByte(7)..write(obj.monthlyRent)
      ..writeByte(8)..write(obj.securityDeposit)
      ..writeByte(9)..write(obj.maintenanceCharges)
      ..writeByte(10)..write(obj.electricityCharges)
      ..writeByte(11)..write(obj.foodCharges)
      ..writeByte(12)..write(obj.amenities)
      ..writeByte(13)..write(obj.photoUrl)
      ..writeByte(14)..write(obj.isActive)
      ..writeByte(15)..write(obj.createdAt)
      ..writeByte(16)..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
