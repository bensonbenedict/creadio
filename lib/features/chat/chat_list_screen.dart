import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/chat_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  late Future<List<Map<String, dynamic>>> _chatsFuture;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  void _loadChats() {
    setState(() {
      _chatsFuture = _chatService.getUserChats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Chats', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadChats(),
        color: Colors.white,
        backgroundColor: Colors.grey[900],
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _chatsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error loading chats',
                  style: TextStyle(color: Colors.red[400]),
                ),
              );
            }

            final chats = snapshot.data ?? [];

            if (chats.isEmpty) {
              return const Center(
                child: Text(
                  'No active conversations',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              );
            }

            return ListView.separated(
              itemCount: chats.length,
              separatorBuilder: (_, __) => Divider(color: Colors.grey[900]),
              itemBuilder: (context, index) {
                final chat = chats[index];

                final currentUserId =
                    Supabase.instance.client.auth.currentUser!.id;
                final isCreator = chat['creator_id'] == currentUserId;
                final otherId = isCreator
                    ? chat['assigned_provider_id'] as String?
                    : chat['creator_id'] as String?;

                final otherUser = chat['other_user'] as Map<String, dynamic>?;

                String displayName = 'Unknown';
                if (otherUser != null && otherUser['name'] != null) {
                  displayName = otherUser['name'];
                } else if (otherId != null && otherId.length >= 4) {
                  displayName = 'User ${otherId.substring(0, 4)}';
                }

                final projectTitle = chat['title'] ?? 'Untitled Project';
                final avatarUrl = otherUser?['avatar_url'] as String?;
                final unreadCount = chat['unread_count'] ?? 0;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundImage: avatarUrl != null
                        ? NetworkImage(avatarUrl)
                        : null,
                    backgroundColor: Colors.grey[800],
                    child: avatarUrl == null
                        ? Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Builder(
                    builder: (context) {
                      final lastMessage = chat['last_message'] as String?;
                      final subtitleText = lastMessage != null
                          ? (lastMessage.length > 30
                                ? '${lastMessage.substring(0, 30)}...'
                                : lastMessage)
                          : (chat['title'] ?? 'Untitled Project');

                      return Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unreadCount > 0
                              ? Colors.white
                              : Colors.white70,
                          fontWeight: unreadCount > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      );
                    },
                  ),
                  trailing: unreadCount > 0
                      ? Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : const Icon(Icons.chevron_right, color: Colors.white54),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          projectId: chat['id'],
                          currentUserId: currentUserId,
                          otherUserName: displayName,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
