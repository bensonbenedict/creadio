import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final _client = Supabase.instance.client;

  /// 🔔 Create a notification
  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? relatedId,
  }) async {
    try {
      await _client.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        'related_id': relatedId,
        'read': false,
      });
    } catch (e) {
      debugPrint('Failed to create notification: $e');
    }
  }

  /// 📥 Stream notifications for current user
  Stream<List<Map<String, dynamic>>> getNotificationsStream() {
    final userId = _client.auth.currentUser!.id;
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((event) => event);
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'read': true})
          .eq('id', notificationId);
    } catch (e) {
      debugPrint('Failed to mark notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final userId = _client.auth.currentUser!.id;
      await _client
          .from('notifications')
          .update({'read': true})
          .eq('user_id', userId);
    } catch (e) {
      debugPrint('Failed to mark all notifications as read: $e');
    }
  }
}
