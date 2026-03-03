import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
// TODO: Uncomment when integrating claim review banner into chat:
// import '../../widgets/claim_review_banner.dart';
import 'message.dart';
import 'chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatScreen({
    Key? key,
    required this.receiverId,
    required this.receiverName
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _msgController = TextEditingController();

  Future<void> _submit(SupabaseService supabaseService) async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    if (_formKey.currentState?.validate() ?? false) {
      _msgController.clear();
      try {
        // Correctly passing the receiverId from the widget properties
        await supabaseService.saveMessage(text, receiverId: widget.receiverId);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error sending message: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final supabaseService = context.read<SupabaseService>();

    return Scaffold(
      appBar: AppBar(
        // Dynamic title based on who you're chatting with
        title: Text(widget.receiverName),
        // TODO: Add verify button to appBar actions when claim is verified:
        // actions: [
        //   if (_currentClaim != null && _currentClaim!.status == 'verified')
        //     IconButton(
        //       icon: const Icon(Icons.verified, color: Colors.green),
        //       onPressed: () { /* Already verified indicator */ },
        //     ),
        // ],
      ),
      body: StreamBuilder<List<Message>>(        // FIX: Pass widget.receiverId so the stream filters correctly
        stream: supabaseService.getMessages(widget.receiverId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final messages = snapshot.data ?? [];

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                // TODO: Add ClaimReviewBanner here to show pending claims
                // at the top of the chat. Fetch claims for this conversation:
                //
                // FutureBuilder<List<Claim>>(
                //   future: supabaseService.getClaimsOnMyItems(),
                //   builder: (context, claimSnapshot) {
                //     final claims = (claimSnapshot.data ?? [])
                //         .where((c) => c.claimantId == widget.receiverId)
                //         .where((c) => c.status == 'pending' || c.status == 'verified');
                //     if (claims.isEmpty) return const SizedBox.shrink();
                //     return ClaimReviewBanner(
                //       claim: claims.first,
                //       onVerified: () => setState(() {}),
                //       onRejected: () => setState(() {}),
                //       onRevoked: () => setState(() {}),
                //     );
                //   },
                // ),
                Expanded(
                  child: messages.isEmpty
                      ? const Center(child: Text('No messages yet. Say hi!'))
                      : ListView.builder(
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      // Note: getMessages stream returns messages ASC (oldest first)
                      // Because reverse: true is used, we need to reverse the index
                      // to show the newest at the bottom.
                      final message = messages[messages.length - 1 - index];
                      return ChatBubble(message: message);
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Form(
                      key: _formKey,
                      child: TextFormField(
                        controller: _msgController,
                        onFieldSubmitted: (_) => _submit(supabaseService),
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => _submit(supabaseService),
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0)
              ],
            ),
          );
        },
      ),
    );
  }
}