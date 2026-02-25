import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import 'message.dart'; // Ensure this points to your Message model

class MarkAsRead extends StatelessWidget {
  final Message message;
  const MarkAsRead({Key? key, required this.message}) : super(key: key);

  final _markRead = const Icon(
    Icons.mark_chat_read,
    color: Colors.indigo,
    size: 18.0,
  );

  final _markUnRead = const Icon(
    Icons.mark_chat_unread,
    color: Colors.grey,
    size: 18.0,
  );

  Future<Widget> _getMark(BuildContext context) async {
    final supabaseService = context.read<SupabaseService>();

    // 1. If the message belongs to the OTHER person and isn't read yet,
    // we mark it as read on the server.
    if (!message.isMine) {
      if (!message.markAsRead) {
        try {
          await supabaseService.markAsRead(message.id);
        } catch (e) {
          debugPrint('Failed to mark message as read: $e');
        }
      }
      // Usually, we don't show read receipts for messages we RECEIVED,
      // only for messages we SENT.
      return const SizedBox.shrink();
    }

    // 2. If the message IS mine, show the checkmark status (Read receipt)
    if (message.isMine) {
      return message.markAsRead ? _markRead : _markUnRead;
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _getMark(context),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          return snapshot.data!;
        }
        // Return an empty box while loading or if logic dictates
        return const SizedBox.shrink();
      },
    );
  }
}