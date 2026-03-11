import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../models/claim.dart';
import '../../widgets/claim_review_banner.dart';
import 'message.dart';
import 'chat_bubble.dart';
import '../profile/public_profile_screen.dart'; // adjust path if needed

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final Claim? claim;
  final String? itemContext;
  final String? itemId;
  final String? itemType;
  final String? posterId;
  final String? initialMessage;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
    this.claim,
    this.itemContext,
    this.itemId,
    this.itemType,
    this.posterId,
    this.initialMessage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _msgController = TextEditingController();
  bool _handoffDone = false;
  bool _claimSubmitted = false;
  bool _submittingClaim = false;

  Claim? _activeClaim;
  bool _loadingClaim = true;

  Claim? _pendingClaim;
  bool _loadingPendingClaim = true;

  double? _receiverRating;
  bool _ratingLoaded = false;

  // Receiver profile pic
  String? _receiverProfilePic;

  @override
  void initState() {
    super.initState();
    _activeClaim = widget.claim;
    if (widget.initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback(
            (_) => _sendInitialMessage(),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ratingLoaded) {
      _ratingLoaded = true;
      _loadApprovedClaim();
      _loadReceiverRating();
      _loadReceiverProfile();
    }
  }

  Future<void> _loadReceiverProfile() async {
    try {
      final service = context.read<SupabaseService>();
      final profile = await service.getUserProfile(widget.receiverId);
      if (mounted) setState(() => _receiverProfilePic = profile?.profilePic);
    } catch (_) {}
  }

  Future<void> _loadReceiverRating() async {
    try {
      final service = context.read<SupabaseService>();
      final rating = await service.getUserRating(widget.receiverId);
      if (mounted) setState(() => _receiverRating = rating);
    } catch (_) {}
  }

  Future<void> _sendInitialMessage() async {
    if (widget.initialMessage == null) return;
    try {
      final service = context.read<SupabaseService>();
      await service.saveMessage(
        widget.initialMessage!,
        receiverId: widget.receiverId,
      );
    } catch (_) {}
    _loadPendingClaim();
  }

  Future<void> _loadApprovedClaim() async {
    if (_activeClaim != null) {
      setState(() => _loadingClaim = false);
      return;
    }
    try {
      final service = context.read<SupabaseService>();
      final claim = await service.getApprovedClaimBetween(widget.receiverId);
      if (mounted) {
        setState(() {
          _activeClaim = claim;
          _loadingClaim = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingClaim = false);
    }
  }

  Future<void> _loadPendingClaim() async {
    try {
      final service = context.read<SupabaseService>();
      final claims = await service.getClaimsOnMyItems();
      final relevant = claims.where(
            (c) =>
        c.claimantId == widget.receiverId &&
            (c.status == 'pending' || c.status == 'approved'),
      );
      if (mounted) {
        setState(() {
          _pendingClaim = relevant.isNotEmpty ? relevant.first : null;
          _loadingPendingClaim = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPendingClaim = false);
    }
  }

  bool get _isPoster =>
      _activeClaim != null &&
          _activeClaim!.posterId == context.read<SupabaseService>().currentUserId;

  bool get _canSubmitClaim =>
      widget.itemId != null &&
          widget.itemType != null &&
          widget.posterId != null &&
          _activeClaim == null &&
          !_claimSubmitted &&
          context.read<SupabaseService>().currentUserId != widget.posterId;

  void _openReceiverProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PublicProfileScreen(
          userId: widget.receiverId,
          username: widget.receiverName,
        ),
      ),
    );
  }

  Future<void> _submit(SupabaseService supabaseService) async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    if (_formKey.currentState?.validate() ?? false) {
      _msgController.clear();
      try {
        await supabaseService.saveMessage(text, receiverId: widget.receiverId);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error sending message: $e')));
        }
      }
    }
  }

  Future<void> _submitClaimFromChat(SupabaseService service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Claim'),
        content: Text(
          'Submit a claim for this ${widget.itemContext ?? 'item'}? '
              'The poster will review it and can approve or reject.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Claim'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _submittingClaim = true);

    try {
      await service.submitClaim(
        itemId: widget.itemId!,
        itemType: widget.itemType!,
        posterId: widget.posterId!,
      );

      if (!mounted) return;
      setState(() {
        _claimSubmitted = true;
        _submittingClaim = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Claim submitted! The poster will review it.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _submittingClaim = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _onGotItemBack(SupabaseService service) async {
    final rating = await _showRatingDialog();
    if (rating == null) return;

    try {
      await service.submitRating(
        claimId: _activeClaim!.id,
        ratedUserId: _activeClaim!.claimantId,
        rating: rating,
      );
      await service.resolveClaim(_activeClaim!.id);
      await service.updateItemStatus(
        itemId: _activeClaim!.itemId,
        itemType: _activeClaim!.itemType,
        status: 'resolved',
      );

      if (!mounted) return;
      setState(() => _handoffDone = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Item marked as returned. Thanks for using UW Valuables!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<int?> _showRatingDialog() async {
    int selectedRating = 5;

    return await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Rate the Claimant'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How was your experience with @${widget.receiverName}?',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedRating = star),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        star <= selectedRating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 36,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Text(
                _ratingLabel(selectedRating),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, selectedRating),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit & Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  String _ratingLabel(int rating) {
    switch (rating) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Great';
      case 5: return 'Excellent!';
      default: return '';
    }
  }

  Widget _ratingBadge(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 14),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 13, color: Colors.black),
        ),
      ],
    );
  }

  /// AppBar title: centered avatar + name + rating, all tappable
  Widget _buildAppBarTitle() {
    final picUrl = _receiverProfilePic;

    return GestureDetector(
      onTap: _openReceiverProfile,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.deepPurple,
            backgroundImage: picUrl != null && picUrl.isNotEmpty
                ? NetworkImage(picUrl)
                : null,
            child: picUrl == null || picUrl.isEmpty
                ? Text(
              widget.receiverName.isNotEmpty
                  ? widget.receiverName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            )
                : null,
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.receiverName.isNotEmpty ? widget.receiverName : 'Chat',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
              if (_receiverRating != null && _receiverRating! > 0)
                _ratingBadge(_receiverRating!)
              else
                const SizedBox(height: 13),
            ],
          ),
        ],
      ),
    );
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
        toolbarHeight: 72,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        title: _buildAppBarTitle(),
        actions: [
          if (_loadingClaim)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else ...[
            if (_activeClaim != null && _isPoster && !_handoffDone)
              TextButton.icon(
                onPressed: () => _onGotItemBack(supabaseService),
                icon: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                ),
                label: const Text(
                  'Got Item Back',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ],
      ),
      body: StreamBuilder<List<Message>>(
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
                if (!_loadingPendingClaim && _pendingClaim != null)
                  ClaimReviewBanner(
                    claim: _pendingClaim!,
                    onApproved: () {
                      _loadPendingClaim();
                      _loadApprovedClaim();
                    },
                    onRejected: () {
                      setState(() => _pendingClaim = null);
                    },
                    onRevoked: () {
                      _loadPendingClaim();
                      _loadApprovedClaim();
                    },
                  ),

                if (widget.itemContext != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: Colors.blue.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'About: ${widget.itemContext}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_claimSubmitted) ...[
                          const Spacer(),
                          Icon(
                            Icons.check_circle,
                            color: Colors.green.shade600,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Claim submitted',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                if (_canSubmitClaim)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: _submittingClaim
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Center(
                            child: ElevatedButton.icon(
                              onPressed: () => _submitClaimFromChat(supabaseService),
                              icon: const Icon(Icons.assignment_turned_in_outlined),
                              label: const Text(
                                'Claim Item',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                  ),

                if (_activeClaim != null && _isPoster && !_handoffDone)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.green.shade700,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Coordinate a pickup spot, then tap "Got Item Back" once it\'s returned.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: messages.isEmpty
                      ? const Center(child: Text('No messages yet. Say hi!'))
                      : ListView.builder(
                    reverse: true,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message =
                      messages[messages.length - 1 - index];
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
                const SizedBox(height: 10.0),
              ],
            ),
          );
        },
      ),
    );
  }
}