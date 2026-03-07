import 'package:flutter/material.dart';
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
  final _service = SupabaseService();
  String? _posterUsername;
  String? _posterId;
  bool _loadingPoster = true;

  bool get _isFoundItem => widget.item['_table'] == 'found';
  bool get _isMyItem => widget.item['user_id'] == _service.currentUserId;
  String get _itemStatus => widget.item['status'] ?? 'active';

  @override
  void initState() {
    super.initState();
    _loadPosterUsername();
  }

  Future<void> _loadPosterUsername() async {
    final posterId = widget.item['user_id'] as String?;
    if (posterId != null) {
      final user = await _service.getUserProfile(posterId);
      if (mounted) {
        setState(() {
          _posterId = posterId;
          _posterUsername = user?.username ?? 'unknown';
          _loadingPoster = false;
        });
      }
    } else {
      setState(() => _loadingPoster = false);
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

  void _navigateToChat() {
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final imageUrl = item['image_url'] as String?;
    final isFound = _isFoundItem;

    final rawQuestions = item['security_questions'];
    List<String> questionTexts = [];
    if (rawQuestions is List) {
      for (final q in rawQuestions) {
        if (q is Map && q['question'] != null) {
          questionTexts.add(q['question'].toString());
        } else if (q is String) {
          questionTexts.add(q);
        }
      }
    } else if (rawQuestions is Map && rawQuestions['question'] != null) {
      // Fallback: handle legacy data stored as a single Map instead of a List
      questionTexts.add(rawQuestions['question'].toString());
    }

    final bool canClaim =
        !_isMyItem &&
        _service.isLoggedIn &&
        _itemStatus == 'active' &&
        questionTexts.isNotEmpty;

    final bool canMessage =
        !_isMyItem && _service.isLoggedIn && _posterId != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // ── Hero image app bar ─────────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              background: imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Status badges ──────────────────────────────────
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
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
                            horizontal: 12,
                            vertical: 4,
                          ),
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
                            horizontal: 12,
                            vertical: 4,
                          ),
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
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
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

                  // ── Details ────────────────────────────────────────
                  _detailRow(
                    Icons.person_outline,
                    'Posted by',
                    _loadingPoster
                        ? 'Loading...'
                        : '@${_posterUsername ?? 'unknown'}',
                  ),
                  const SizedBox(height: 10),
                  _detailRow(
                    Icons.calendar_today_outlined,
                    isFound ? 'Date found' : 'Date lost',
                    _formatDate(
                      isFound ? item['date_found'] : item['date_lost'],
                    ),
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

                  // ── Action section ─────────────────────────────────
                  if (!_service.isLoggedIn)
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
                    // ── No security questions → message button only ──
                    const Text(
                      'Interested in this item?',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Message the poster directly to discuss.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: canMessage ? _navigateToChat : null,
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text(
                          'Message Poster',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    // ── Has security questions → claim + message ─────
                    const Text(
                      'Think this is yours?',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Answer ${questionTexts.length} security question${questionTexts.length == 1 ? '' : 's'} to submit a claim. The poster will review your answers.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: canClaim ? _navigateToClaimForm : null,
                        icon: const Icon(Icons.assignment_turned_in_outlined),
                        label: const Text(
                          'Claim This Item',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: canMessage ? _navigateToChat : null,
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text(
                          'Message Poster',
                          style: TextStyle(fontSize: 15),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black,
                          side: const BorderSide(color: Colors.black),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image, size: 80, color: Colors.grey),
      ),
    );
  }
}
