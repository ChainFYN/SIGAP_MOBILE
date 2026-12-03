import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/notification_model.dart';

class NotificationService {
  final Dio _dio = DioClient().dio;

  static final ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<List<AppNotification>> notificationsNotifier =
      ValueNotifier<List<AppNotification>>([]);
  static final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(
    false,
  );

  static void clear() {
    notificationsNotifier.value = [];
    unreadCountNotifier.value = 0;
    isLoadingNotifier.value = false;
  }

  Future<void> fetchNotifications() async {
    isLoadingNotifier.value = true;
    try {
      final response = await _dio.get(ApiConstants.notifications);
      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List listRaw = body['data'] is List ? body['data'] as List : [];
        final items = listRaw
            .whereType<Map>()
            .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        notificationsNotifier.value = items;
        unreadCountNotifier.value =
            (body['unread_count'] as num?)?.toInt() ??
            items.where((e) => !e.isRead).length;
      }
    } catch (e) {
      debugPrint('Error fetchNotifications: $e');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  Future<void> markAsRead(String id) async {
    if (id.isEmpty) return;

    final current = notificationsNotifier.value;
    final targetIndex = current.indexWhere((e) => e.id == id);
    if (targetIndex != -1 && !current[targetIndex].isRead) {
      final updated = List<AppNotification>.from(current);
      updated[targetIndex] = updated[targetIndex].copyWith(isRead: true);
      notificationsNotifier.value = updated;
      unreadCountNotifier.value = updated.where((e) => !e.isRead).length;
    }

    try {
      await _dio.post(ApiConstants.markNotificationRead(id));
      await fetchNotifications();
    } catch (e) {
      debugPrint('Error markAsRead: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final current = notificationsNotifier.value;
    if (current.any((e) => !e.isRead)) {
      notificationsNotifier.value = current
          .map((e) => e.isRead ? e : e.copyWith(isRead: true))
          .toList();
      unreadCountNotifier.value = 0;
    }

    try {
      await _dio.post(ApiConstants.markAllNotificationsRead);
      await fetchNotifications();
    } catch (e) {
      debugPrint('Error markAllAsRead: $e');
    }
  }
}
