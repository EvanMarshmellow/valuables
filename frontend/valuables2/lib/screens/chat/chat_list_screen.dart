import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  Widget build(BuildContext context) {
    final supabase = context.read<SupabaseService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Messages'),
        elevation: 0,
      ),
      body: StreamBuilder(
        // Listens for any changes in the 'message' table to trigger a refresh
        stream: supabase.streamRecentChats(),
        builder: (context, streamSnapshot) {
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: supabase.fetchRecentChats(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final chats = snapshot.data ?? [];

              if (chats.isEmpty) {
                return const Center(
                  child: Text('No conversations yet.',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                );
              }

              return ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final String myId = supabase.currentUserId!;

                  // Logic to identify the chat partner
                  final bool iAmSender = chat['user_from'] == myId;
                  final String otherUserId = iAmSender ? chat['user_to'] : chat['user_from'];

                  // Extracting the username from the joined 'sender' or 'receiver' Map
                  // This matches the labels used in your SupabaseService .select() query
                  final String otherName = iAmSender
                      ? (chat['receiver']?['username'] ?? 'User')
                      : (chat['sender']?['username'] ?? 'User');

                  // Check if there is an unread message for me
                  final bool isUnread = chat['mark_as_read'] == false && chat['user_to'] == myId;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        otherName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      otherName,
                      style: TextStyle(
                        fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      chat['content'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnread ? Colors.black87 : Colors.grey,
                        fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                    trailing: isUnread
                        ? const Icon(Icons.circle, color: Colors.blue, size: 12)
                        : null,
                    onTap: () async {
                      // 1. Mark as read immediately if it's an unread incoming message
                      if (isUnread) {
                        await supabase.markAsRead(chat['id']);
                      }
                      if (!context.mounted) return;

                      // 2. Navigate to Chat Screen
                      final navigator = Navigator.of(context);
                      await navigator.push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            receiverId: otherUserId,
                            receiverName: otherName,
                          ),
                        ),
                      );

                      // 3. Re-fetch data when returning from the chat screen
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