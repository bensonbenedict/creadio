import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/chat_service.dart';
import 'message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String projectId;
  final String currentUserId;
  final String? otherUserName;

  const ChatScreen({
    super.key,
    required this.projectId,
    required this.currentUserId,
    this.otherUserName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, dynamic>> _pendingAttachments = [];
  bool _isUploading = false;
  late Stream<List<Map<String, dynamic>>> _messagesStream;

  String? _titleName;

  @override
  void initState() {
    super.initState();
    _titleName = widget.otherUserName;
    if (_titleName == null) {
      _fetchOtherUserName();
    }
    _messagesStream = _chatService.streamMessages(widget.projectId);
    _chatService.markMessagesAsRead(widget.projectId);
  }

  Future<void> _fetchOtherUserName() async {
    try {
      final client = Supabase.instance.client;
      // 1. Get Project to find the other user ID
      final project = await client
          .from('projects')
          .select('creator_id, assigned_provider_id')
          .eq('id', widget.projectId)
          .single();

      final creatorId = project['creator_id'];
      final providerId = project['assigned_provider_id'];

      // Determine 'other' ID
      final otherId = (widget.currentUserId == creatorId)
          ? providerId
          : creatorId;

      if (otherId != null) {
        // 2. Fetch Profile Name
        final profile = await client
            .from('profiles')
            .select('name')
            .eq('id', otherId)
            .maybeSingle();

        if (profile != null && mounted) {
          setState(() {
            _titleName = profile['name'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching chat title: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image == null) return;

      setState(() => _isUploading = true);

      final file = File(image.path);
      final url = await _chatService.uploadFile(file);

      if (mounted) {
        setState(() {
          _pendingAttachments.add({
            'url': url,
            'type': 'image',
            'name': image.name,
          });
          _isUploading = false;
        });
      }
    } catch (e) {
      debugPrint('Error picking/uploading attachment: $e');
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  void _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty && _pendingAttachments.isEmpty) return;

    final attachmentsToSend = List<Map<String, dynamic>>.from(
      _pendingAttachments,
    );
    _messageController.clear();
    setState(() {
      _pendingAttachments.clear();
    });

    try {
      await _chatService.sendMessage(
        widget.projectId,
        content.isEmpty ? 'Sent an attachment' : content,
        attachments: attachmentsToSend,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _titleName ?? 'Chat',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _messagesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No messages yet. Start the conversation!',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true, // Show newest at bottom (Index 0)
                  itemCount: messages.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg['sender_id'] == widget.currentUserId;
                    return MessageBubble(
                      message: msg['content'],
                      isMe: isMe,
                      attachments: List<Map<String, dynamic>>.from(
                        msg['attachments'] ?? [],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Pending Attachments Preview
          if (_pendingAttachments.isNotEmpty)
            Container(
              height: 100,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[900],
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _pendingAttachments.length,
                itemBuilder: (context, index) {
                  final att = _pendingAttachments[index];
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(att['url']),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _pendingAttachments.removeAt(index);
                              });
                            },
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          if (_isUploading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),

          // Input
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[900],
            child: Row(
              children: [
                // 📎 Attachment Button
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.white),
                  onPressed: _isUploading ? null : _pickAttachment,
                ),

                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white10,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
