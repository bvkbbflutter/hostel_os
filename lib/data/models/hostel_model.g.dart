// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hostel_model.dart';

class HostelModelAdapter extends TypeAdapter<HostelModel> {
  @override
  final int typeId = 1;

  @override
  HostelModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HostelModel(
      id: fields[0] as String,
      ownerId: fields[1] as String,
      name: fields[2] as String,
      description: fields[3] as String,
      address: fields[4] as String,
      city: fields[5] as String,
      state: fields[6] as String,
      pincode: fields[7] as String,
      latitude: fields[8] as double,
      longitude: fields[9] as double,
      phone: fields[10] as String,
      email: fields[11] as String?,
      photoUrls: (fields[12] as List).cast<String>(),
      amenities: (fields[13] as List).cast<String>(),
      type: fields[14] as String,
      foodAvailable: fields[15] as bool,
      wifiAvailable: fields[16] as bool,
      parkingAvailable: fields[17] as bool,
      rating: fields[18] as double,
      totalReviews: fields[19] as int,
      totalRooms: fields[20] as int,
      totalBeds: fields[21] as int,
      availableBeds: fields[22] as int,
      isActive: fields[23] as bool,
      isVerified: fields[24] as bool,
      createdAt: fields[25] as DateTime,
      updatedAt: fields[26] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, HostelModel obj) {
    writer
      ..writeByte(27)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.ownerId)
      ..writeByte(2)..write(obj.name)
      ..writeByte(3)..write(obj.description)
      ..writeByte(4)..write(obj.address)
      ..writeByte(5)..write(obj.city)
      ..writeByte(6)..write(obj.state)
      ..writeByte(7)..write(obj.pincode)
      ..writeByte(8)..write(obj.latitude)
      ..writeByte(9)..write(obj.longitude)
      ..writeByte(10)..write(obj.phone)
      ..writeByte(11)..write(obj.email)
      ..writeByte(12)..write(obj.photoUrls)
      ..writeByte(13)..write(obj.amenities)
      ..writeByte(14)..write(obj.type)
      ..writeByte(15)..write(obj.foodAvailable)
      ..writeByte(16)..write(obj.wifiAvailable)
      ..writeByte(17)..write(obj.parkingAvailable)
      ..writeByte(18)..write(obj.rating)
      ..writeByte(19)..write(obj.totalReviews)
      ..writeByte(20)..write(obj.totalRooms)
      ..writeByte(21)..write(obj.totalBeds)
      ..writeByte(22)..write(obj.availableBeds)
      ..writeByte(23)..write(obj.isActive)
      ..writeByte(24)..write(obj.isVerified)
      ..writeByte(25)..write(obj.createdAt)
      ..writeByte(26)..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HostelModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
