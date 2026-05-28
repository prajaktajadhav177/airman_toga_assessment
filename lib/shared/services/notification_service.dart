import 'dart:convert';
import 'package:airman_toga_assessment/features/auth/data/models/notification_item.dart';

import '../../core/storage/hive_storage.dart';
import 'api_response.dart';
import 'mock_data.dart';

class NotificationService {
  static const String _initKey = 'notif_initialized';

  Future<ApiResponse<List<NotificationItem>>> getNotifications() async {
    try {
      // Simulate GET /toga/notifications
      await Future.delayed(const Duration(milliseconds: 800));

      final box = HiveStorage.notificationsBox;
      final isInitialized = box.get(_initKey) as bool? ?? false;

      // Seed mock data on first run
      if (!isInitialized) {
        for (final n in MockData.notifications) {
          await box.put(n.id, jsonEncode(n.toJson()));
        }
        await box.put(_initKey, true);
      }

      final notifications = box.keys
          .where((k) => k != _initKey)
          .map((k) => NotificationItem.fromJson(
                jsonDecode(box.get(k) as String) as Map<String, dynamic>,
              ))
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));

      return ApiResponse.success(notifications);
    } catch (e) {
      return ApiResponse.error('Failed to load notifications.');
    }
  }

  Future<ApiResponse<NotificationItem>> markAsRead(String id) async {
    try {
      // Simulate PATCH /toga/notifications/{id}/read
      await Future.delayed(const Duration(milliseconds: 300));

      final box = HiveStorage.notificationsBox;
      final raw = box.get(id) as String?;
      if (raw == null) return ApiResponse.error('Notification not found.');

      final item = NotificationItem.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      final updated = item.copyWith(isRead: true);
      await box.put(id, jsonEncode(updated.toJson()));

      return ApiResponse.success(updated);
    } catch (e) {
      return ApiResponse.error('Failed to mark as read.');
    }
  }

  int getUnreadCount(List<NotificationItem> notifications) {
    return notifications.where((n) => !n.isRead).length;
  }
}