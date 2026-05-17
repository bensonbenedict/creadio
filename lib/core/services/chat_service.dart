import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient _client = Supabase.instance.client;

  Stream<List<Map<String, dynamic>>> streamMessages(String projectId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('project_id', projectId)
        .order('created_at', ascending: false)
        .limit(100);
  }

  Future<String> uploadFile(File file) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}';
      await _client.storage.from('chat_attachments').upload(fileName, file);
      return _client.storage.from('chat_attachments').getPublicUrl(fileName);
    } catch (e) {
      throw Exception('Failed to upload file.');
    }
  }

  Future<void> sendMessage(
    String projectId,
    String content, {
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      final userId = _client.auth.currentUser!.id;
      await _client.from('messages').insert({
        'project_id': projectId,
        'sender_id': userId,
        'content': content,
        'attachments': attachments ?? [],
      });
    } on PostgrestException catch (e) {
      throw Exception('Failed to send message: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while sending message.');
    }
  }

  /// Fetch projects where the user is a participant (Creator or Hired Provider)
  /// Fetch projects where the user is a participant (Creator or Hired Provider)
  /// Now includes 'unread_count' and 'other_user' details via RPC
  Future<List<Map<String, dynamic>>> getUserChats() async {
    try {
      final response = await _client.rpc('get_user_chats_with_unread');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to load chats.');
    }
  }

  Future<void> markMessagesAsRead(String projectId) async {
    try {
      await _client.rpc('mark_messages_read', params: {'p_id': projectId});
    } catch (e) {
      // Fail silently but log for debug
      debugPrint('Error marking read: $e');
    }
  }

  /// STREAM: Total unread message count (Polling every 10s)
  /// Streaming the whole table with filters is restricted/heavy.
  Stream<int> getUnreadCountStream() async* {
    // Helper to fetch count of unread CONVERSATIONS (not total messages)
    Future<int> fetchCount() async {
      try {
        final count = await _client.rpc('get_unread_conv_count');
        return count as int;
      } catch (e) {
        return 0;
      }
    }

    // 1. Initial yield
    yield await fetchCount();

    // 2. Poll
    yield* Stream.periodic(const Duration(seconds: 10), (i) {
      return i;
    }).asyncMap((_) => fetchCount());
  }
}
