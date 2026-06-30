import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/data/models/hostel_model.dart';
import 'package:hostel_os/data/models/rent_record_model.dart';
import 'package:hostel_os/data/models/room_model.dart';
import 'package:hostel_os/data/models/user_model.dart';

class HiveService {
  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(HostelModelAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(RoomModelAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(RentRecordModelAdapter());

    // Open boxes
    await Future.wait([
      Hive.openBox<UserModel>(AppConstants.userBox),
      Hive.openBox<HostelModel>(AppConstants.hostelBox),
      Hive.openBox<RoomModel>(AppConstants.roomBox),
      Hive.openBox<RentRecordModel>(AppConstants.rentBox),
      Hive.openBox(AppConstants.settingsBox),
      Hive.openBox(AppConstants.syncQueueBox),
    ]);
  }

  static Future<void> clearAll() async {
    await Future.wait([
      Hive.box<UserModel>(AppConstants.userBox).clear(),
      Hive.box<HostelModel>(AppConstants.hostelBox).clear(),
      Hive.box<RoomModel>(AppConstants.roomBox).clear(),
      Hive.box<RentRecordModel>(AppConstants.rentBox).clear(),
    ]);
  }
}
