import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../chat/chat_screen.dart';
import 'claim_form_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final Map<String, dynamic> item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  SupabaseService? _service;
  String? _posterUsername;
  String? _posterId;
  double? _posterRating;
  bool _loadingPoster = true;
  bool _serviceReady = false;

  bool get _isFoundItem => widget.item['_table'] == 'found';
  bool get _isMyItem =>
      _service != null &&
          widget.item['user_id'] == _service!.currentUserId;
  String get _itemStatus => widget.item['status'] ?? 'active';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_serviceReady) {
      _serviceReady = true;
      _service = context.read<SupabaseService>();
      _loadPosterInfo();
    }
  }

  Future<void> _loadPosterInfo() async {
    final posterId = widget.item['user_id'] as String?;
    if (posterId == null) {
      if (mounted) setState(() => _loadingPoster = false);
      return;
    }

    final data = await _service?.getUsernameAndRating(posterId);
    if (mounted) {
      setState(() {
        _posterId = posterId;
        _posterUsername = (data?['username'] as String?) ?? 'unknown';
        final raw = data?['rating'];
        _posterRating = raw != null ? (raw as num).toDouble() : null;
        _loadingPoster = false;
      });
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return 'Unknown';
    return '${date.month}/${date.day}/${date.year}';
  }

  void _navigateToClaimForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClaimFormScreen(item: widget.item)),
    );
  }

  void _navigateToChat({String? verificationAnswer}) {
    if (_posterId == null) return;
    final itemType = widget.item['item_type'] as String? ?? 'item';
    final itemId = widget.item['id'] as String?;
    final table = widget.item['_table'] as String? ?? 'found';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          receiverId: _posterId!,
          receiverName: _posterUsername ?? 'unknown',
          itemContext: itemType,
          itemId: itemId,
          itemType: table,
          posterId: _posterId,
          initialMessage: verificationAnswer,
        ),
      ),
    );
  }

  void _showVerificationDialog(String question) {
    final answerController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_outline,
                      color: Colors.orange.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Verification Required',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Answer to unlock messaging',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(question,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: answerController,
              autofocus: true,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Type your answer...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  final answer = answerController.text.trim();
                  if (answer.isEmpty) return;
                  Navigator.pop(ctx);
                  _navigateToChat(
                    verificationAnswer:
                    '[Verification] Q: $question\nA: $answer',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Submit & Message Poster',
                    style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final imageUrl = item['image_url'] as String?;
    final isFound = _isFoundItem;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    final rawQuestions = item['security_questions'];
    List<String> questionTexts = [];
    if (rawQuestions is Map && rawQuestions.isNotEmpty) {
      final q = rawQuestions['question'];
      if (q != null && q.toString().trim().isNotEmpty) {
        questionTexts.add(q.toString());
      }
    } else if (rawQuestions is List) {
      for (final q in rawQuestions) {
        if (q is Map && q['question'] != null) {
          questionTexts.add(q['question'].toString());
        } else if (q is String) {
          questionTexts.add(q);
        }
      }
    } else if (rawQuestions is Map && rawQuestions['question'] != null) {
      questionTexts.add(rawQuestions['question'].toString());
    }

    final bool canClaim =
        !_isMyItem &&
            (_service?.isLoggedIn ?? false) &&
            _itemStatus == 'active' &&
            questionTexts.isNotEmpty;

    final bool canMessage =
        !_isMyItem && (_service?.isLoggedIn ?? false) && _posterId != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // ── Hero image — fixed height, letterboxed ────────────────────
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 260,
                  width: double.infinity,
                  color: Colors.black,
                  child: hasImage
                      ? Image.network(
                    imageUrl,
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                  )
                      : _imagePlaceholder(),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 8,
                  child: SafeArea(
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: hasImage ? Colors.white : Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: hasImage
                            ? Colors.black.withValues(alpha: 0.4)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Status badges ──────────────────────────────────────
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isFound
                              ? Colors.green.shade600
                              : Colors.red.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isFound ? 'Found' : 'Lost',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_itemStatus != 'active') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _itemStatus.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (_isMyItem)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Your post',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Text(
                    item['item_type'] ?? 'Unknown Item',
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    item['item_description'] ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  _posterRow(),

                  const SizedBox(height: 10),
                  _detailRow(
                    Icons.calendar_today_outlined,
                    isFound ? 'Date found' : 'Date lost',
                    _formatDate(
                        isFound ? item['date_found'] : item['date_lost']),
                  ),
                  if (!isFound && item['has_bounty'] == true) ...[
                    const SizedBox(height: 10),
                    _detailRow(
                      Icons.attach_money,
                      'Bounty',
                      '\$${(item['bounty'] ?? 0).toStringAsFixed(0)}',
                      valueColor: Colors.green.shade700,
                    ),
                  ],
                  const SizedBox(height: 10),
                  _detailRow(
                    Icons.lock_outline,
                    'Security questions',
                    questionTexts.isEmpty
                        ? 'None'
                        : '${questionTexts.length} question${questionTexts.length == 1 ? '' : 's'} required',
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // ── Action section ─────────────────────────────────────
                  if (!(_service?.isLoggedIn ?? false))
                    _infoBox(
                      Icons.info_outline,
                      'Log in to claim or message about this item.',
                      Colors.blue.shade50,
                      Colors.blue.shade700,
                    )
                  else if (_isMyItem)
                    _infoBox(
                      Icons.info_outline,
                      'This is your post.',
                      Colors.grey.shade100,
                      Colors.grey.shade600,
                    )
                  else if (_itemStatus != 'active')
                      _infoBox(
                        Icons.check_circle_outline,
                        'This item has already been $_itemStatus.',
                        Colors.grey.shade100,
                        Colors.grey.shade600,
                      )
                    else if (questionTexts.isEmpty) ...[
                        const Text(
                          'Interested in this item?',
                          style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Message the poster directly to discuss.',
                          style:
                          TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: canMessage ? () => _navigateToChat() : null,
                            icon: const Icon(Icons.chat_bubble_outline),
                            label: const Text('Message Poster',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'Think this is yours?',
                          style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Answer the verification question set by the finder to start a conversation.',
                          style:
                          TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: canMessage
                                ? () =>
                                _showVerificationDialog(questionTexts.first)
                                : null,
                            icon: const Icon(Icons.lock_open_outlined),
                            label: const Text('Answer & Message Poster',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: canClaim ? _navigateToClaimForm : null,
                            icon: const Icon(
                                Icons.assignment_turned_in_outlined,
                                size: 18),
                            label: const Text('Submit Formal Claim',
                                style: TextStyle(fontSize: 15)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.black),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _posterRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.person_outline, size: 18, color: Colors.grey.shade500),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Posted by',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 4),
              if (_loadingPoster)
                Text(
                  'Loading...',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade400),
                )
              else
                Row(
                  children: [
                    Text(
                      '@${_posterUsername ?? 'unknown'}',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    if (_posterRating != null && _posterRating! > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star,
                                color: Colors.amber.shade600, size: 13),
                            const SizedBox(width: 3),
                            Text(
                              _posterRating!.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.amber.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade500),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoBox(IconData icon, String message, Color bg, Color fg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: TextStyle(color: fg, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image, size: 80, color: Colors.grey),
      ),
    );
  }
}