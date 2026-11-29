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

  Future<void> fetchNotifications() async {
    try {
      final response = await _dio.get(ApiConstants.notifications);
      if (response.data['success'] == true) {
        final List listRaw = response.data['data'] ?? [];
        final items = listRaw.map((e) => AppNotification.fromJson(e)).toList();
        notificationsNotifier.value = items;
        unreadCountNotifier.value =
            (response.data['unread_count'] as num?)?.toInt() ?? 0;
      }
    } catch (e) {
      debugPrint('Error fetchNotifications: $e');
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _dio.post(ApiConstants.markNotificationRead(id));
      await fetchNotifications();
    } catch (e) {
      debugPrint('Error markAsRead: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _dio.post(ApiConstants.markAllNotificationsRead);
      await fetchNotifications();
    } catch (e) {
      debugPrint('Error markAllAsRead: $e');
    }
  }
}
