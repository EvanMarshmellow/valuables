import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../models/user.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // Cache profile pics so we don't re-fetch on every rebuild
  final Map<String, String?> _profilePicCache = {};

  Future<String?> _getProfilePic(SupabaseService supabase, String userId) async {
    if (_profilePicCache.containsKey(userId)) return _profilePicCache[userId];
    try {
      final User? profile = await supabase.getUserProfile(userId);
      final pic = profile?.profilePic;
      _profilePicCache[userId] = pic;
      return pic;
    } catch (_) {
      _profilePicCache[userId] = null;
      return null;
    }
  }

  Widget _buildAvatar(SupabaseService supabase, String userId, String name) {
    return FutureBuilder<String?>(
      future: _getProfilePic(supabase, userId),
      builder: (context, snapshot) {
        final picUrl = snapshot.data;
        final haspic = picUrl != null && picUrl.isNotEmpty;

        return CircleAvatar(
          radius: 25,
          backgroundColor: Colors.deepPurple,
          backgroundImage: haspic ? NetworkImage(picUrl) : null,
          child: !haspic
              ? Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          )
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final supabase = context.read<SupabaseService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: StreamBuilder(
        stream: supabase.streamRecentChats(),
        builder: (context, streamSnapshot) {
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: supabase.fetchRecentChats(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final chats = snapshot.data ?? [];

              if (chats.isEmpty) {
                return const Center(
                  child: Text(
                    'No conversations yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                );
              }

              return ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (context, index) =>
                const Divider(height: 1),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final String myId = supabase.currentUserId!;

                  final bool iAmSender = chat['user_from'] == myId;
                  final String otherUserId =
                  iAmSender ? chat['user_to'] : chat['user_from'];
                  final String otherName = iAmSender
                      ? (chat['receiver']?['username'] ?? 'User')
                      : (chat['sender']?['username'] ?? 'User');

                  final bool isUnread =
                      chat['mark_as_read'] == false &&
                          chat['user_to'] == myId;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: _buildAvatar(supabase, otherUserId, otherName),
                    title: Text(
                      otherName,
                      style: TextStyle(
                        fontWeight:
                        isUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      chat['content'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnread ? Colors.black87 : Colors.grey,
                        fontWeight: isUnread
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: isUnread
                        ? const Icon(Icons.circle, color: Colors.blue, size: 12)
                        : null,
                    onTap: () async {
                      if (isUnread) {
                        await supabase.markAsRead(chat['id']);
                      }
                      if (!context.mounted) return;

                      final navigator = Navigator.of(context);
                      await navigator.push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            receiverId: otherUserId,
                            receiverName: otherName,
                          ),
                        ),
                      );

                      if (mounted) setState(() {});
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}