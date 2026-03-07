import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class ClaimFormScreen extends StatefulWidget {
  final Map<String, dynamic> item;

  const ClaimFormScreen({super.key, required this.item});

  @override
  State<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends State<ClaimFormScreen> {
  final _service = SupabaseService();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  // question text -> TextEditingController for the answer field
  late final List<_QA> _questions;

  @override
  void initState() {
    super.initState();
    _questions = _parseQuestions();
  }

  @override
  void dispose() {
    _messageController.dispose();
    for (final qa in _questions) {
      qa.controller.dispose();
    }
    super.dispose();
  }

  List<_QA> _parseQuestions() {
    final raw = widget.item['security_questions'];

    // Handle List format: [{'question': '...'}, ...]
    if (raw is List) {
      return raw.map((q) {
        String questionText;
        if (q is Map && q['question'] != null) {
          questionText = q['question'].toString();
        } else if (q is String) {
          questionText = q;
        } else {
          return null;
        }
        return _QA(question: questionText, controller: TextEditingController());
      }).whereType<_QA>().toList();
    }

    // Fallback: handle legacy data stored as a single Map {'question': '...'}
    if (raw is Map && raw['question'] != null) {
      return [
        _QA(
          question: raw['question'].toString(),
          controller: TextEditingController(),
        ),
      ];
    }

    return [];
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      // Build the security answers map: {question: answer}
      final Map<String, dynamic> answers = {
        for (final qa in _questions)
          qa.question: qa.controller.text.trim(),
      };

      final itemId = widget.item['id'] as String;
      final itemType = (widget.item['_table'] as String?) == 'found'
          ? 'found'
          : 'lost';
      final posterId = widget.item['user_id'] as String;

      await _service.submitClaim(
        itemId: itemId,
        itemType: itemType,
        posterId: posterId,
        securityAnswers: answers,
        message: _messageController.text.trim().isEmpty
            ? null
            : _messageController.text.trim(),
      );

      if (!mounted) return;

      // Success — pop back and show confirmation
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Claim submitted! The poster will review your answers.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit claim: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemType = widget.item['item_type'] ?? 'Item';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Text('Claim: $itemType'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Intro card ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline,
                      color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Answer the security questions set by the poster. Your answers will be reviewed — only the owner would know these.',
                      style: TextStyle(
                          color: Colors.blue.shade800, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Security questions ─────────────────────────────────────
            const Text(
              'Security Questions',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Answer all ${_questions.length} question${_questions.length == 1 ? '' : 's'} as accurately as possible.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),

            ..._questions.asMap().entries.map((entry) {
              final i = entry.key;
              final qa = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Q${i + 1}: ${qa.question}',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: qa.controller,
                      decoration: InputDecoration(
                        hintText: 'Your answer...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please answer this question';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              );
            }),

            const Divider(height: 32),

            // ── Optional message ───────────────────────────────────────
            const Text(
              'Additional Message (optional)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Add any extra context to help the poster verify your claim.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'e.g. I lost this near the library on Tuesday...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),

            const SizedBox(height: 28),

            // ── Submit button ──────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Submit Claim',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _QA {
  final String question;
  final TextEditingController controller;
  _QA({required this.question, required this.controller});
}