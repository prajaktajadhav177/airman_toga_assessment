import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../shared/services/notification_service.dart';
import '../../../shared/services/api_response.dart';
import '../data/models/notification_item.dart';

// Service provider
final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

// Notifications state
class NotificationsNotifier
    extends StateNotifier<ApiResponse<List<NotificationItem>>> {
  final NotificationService _service;

  NotificationsNotifier(this._service) : super(ApiResponse.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = ApiResponse.loading();
    final result = await _service.getNotifications();
    state = result;
  }

  Future<void> markAsRead(String id) async {
    final result = await _service.markAsRead(id);
    if (result.isSuccess && state.data != null) {
      final updated = state.data!.map((n) {
        return n.id == id ? n.copyWith(isRead: true) : n;
      }).toList();
      state = ApiResponse.success(updated);
    }
  }

  int get unreadCount {
    if (!state.isSuccess || state.data == null) return 0;
    return state.data!.where((n) => !n.isRead).length;
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier,
    ApiResponse<List<NotificationItem>>>((ref) {
  final service = ref.read(notificationServiceProvider);
  return NotificationsNotifier(service);
});

// Filter provider
final notificationFilterProvider = StateProvider<String>((ref) => 'All');

// Filtered notifications
final filteredNotificationsProvider =
    Provider<List<NotificationItem>>((ref) {
  final state = ref.watch(notificationsProvider);
  if (!state.isSuccess || state.data == null) return [];

  final filter = ref.watch(notificationFilterProvider);
  if (filter == 'Unread') {
    return state.data!.where((n) => !n.isRead).toList();
  }
  return state.data!;
});

// Unread count
final unreadCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationsProvider);
  if (!state.isSuccess || state.data == null) return 0;
  return state.data!.where((n) => !n.isRead).length;
});