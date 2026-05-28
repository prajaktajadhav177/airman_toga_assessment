import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

class HiveStorage {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.notesBox);
    await Hive.openBox(AppConstants.sessionBox);
    await Hive.openBox(AppConstants.notificationsBox);
  }

  static Box get notesBox => Hive.box(AppConstants.notesBox);
  static Box get sessionBox => Hive.box(AppConstants.sessionBox);
  static Box get notificationsBox => Hive.box(AppConstants.notificationsBox);

  static Future<void> put(Box box, String key, dynamic value) async {
    try {
      await box.put(key, value);
    } catch (e) {
      throw StorageException(message: 'Failed to save data: $e');
    }
  }

  static T? get<T>(Box box, String key) {
    try {
      return box.get(key) as T?;
    } catch (e) {
      return null;
    }
  }

  static Future<void> delete(Box box, String key) async {
    await box.delete(key);
  }

  static List<dynamic> getAll(Box box) {
    return box.values.toList();
  }
}