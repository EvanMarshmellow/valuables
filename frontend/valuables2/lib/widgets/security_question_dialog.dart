import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

/// **Deprecated** – Prefer [ClaimFormScreen] which provides a full-page form
/// for answering all security questions and is integrated with
/// [ItemDetailScreen]. This dialog is kept for backward-compatibility but is
/// no longer used in the main navigation flow.
///
/// A dialog that prompts the owner to answer a security question when claiming
/// an item. After submission it creates a claim via [SupabaseService] and sends
/// an automated chat message with the question and answer to the finder.
///
/// Usage (e.g. from a "Claim" button on an item card):
/// ```dart
/// final claimed = await SecurityQuestionDialog.show(
///   context: context,
///   itemId: item.id,
///   itemType: 'found',          // 'found' or 'lost'
///   posterId: item.userId,
///   securityQuestion: item.securityQuestions.isNotEmpty
///       ? item.securityQuestions.first['question'] ?? ''
///       : '',
/// );
/// if (claimed == true) {
///   // Navigate to chat with the poster, or show confirmation
/// }
/// ```
class SecurityQuestionDialog extends StatefulWidget {
  /// The ID of the item being claimed.
  final String itemId;

  /// 'found' or 'lost' — matches the claim system's item_type.
  final String itemType;

  /// The user ID of whoever posted the item (the finder for found items).
  final String posterId;

  /// The security question set by the poster. If empty, the dialog still allows
  /// the claimant to leave a message.
  final String securityQuestion;

  const SecurityQuestionDialog({
    super.key,
    required this.itemId,
    required this.itemType,
    required this.posterId,
    required this.securityQuestion,
  });

  /// Convenience method to show the dialog. Returns `true` when the claim is
  /// successfully submitted, `false` if cancelled, or `null` if dismissed.
  static Future<bool?> show({
    required BuildContext context,
    required String itemId,
    required String itemType,
    required String posterId,
    required String securityQuestion,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SecurityQuestionDialog(
        itemId: itemId,
        itemType: itemType,
        posterId: posterId,
        securityQuestion: securityQuestion,
      ),
    );
  }

  @override
  State<SecurityQuestionDialog> createState() =>
      _SecurityQuestionDialogState();
}

class _SecurityQuestionDialogState extends State<SecurityQuestionDialog> {
  final _answerController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final answer = _answerController.text.trim();
    if (answer.isEmpty) {
      setState(() => _error = 'Please enter your answer');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final service = SupabaseService();

      // 1. Submit the claim with the security answer
      await service.submitClaim(
        itemId: widget.itemId,
        itemType: widget.itemType,
        posterId: widget.posterId,
        securityAnswers: {widget.securityQuestion: answer},
        message: 'Claim submitted with security answer.',
      );

      // 2. Send an automated chat message to the poster with the Q&A
      final chatMessage = '📋 Security Question Claim\n\n'
          'Q: ${widget.securityQuestion}\n'
          'A: $answer';

      await service.saveMessage(
        chatMessage,
        receiverId: widget.posterId,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      setState(() {
        _error = e.message;
        _isSubmitting = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to submit claim: $e';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuestion = widget.securityQuestion.isNotEmpty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.verified_user_outlined,
                      color: Colors.blue.shade700, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Claim This Item',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed:
                      _isSubmitting ? null : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              hasQuestion
                  ? 'To verify your ownership, please answer the following question:'
                  : 'Leave a message for the finder to verify your claim.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Security question display
            if (hasQuestion) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.help_outline,
                        color: Colors.amber.shade700, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.securityQuestion,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Answer field
            TextField(
              controller: _answerController,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: hasQuestion ? 'Your answer...' : 'Your message...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                errorText: _error,
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),

            // Submit button
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Submit Claim',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
