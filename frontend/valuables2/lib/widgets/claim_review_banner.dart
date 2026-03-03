import 'package:flutter/material.dart';
import '../models/claim.dart';
import '../services/supabase_service.dart';

/// A banner widget that displays a pending claim at the top of a chat screen.
/// The finder (poster) can verify or reject the claim from here.
///
/// Place this widget at the top of the chat screen, above the message list.
///
/// Usage (in a chat screen):
/// ```dart
/// // Fetch pending claims for this conversation
/// // final claims = await SupabaseService().getClaimsOnMyItems();
/// // final pending = claims.where((c) =>
/// //     c.claimantId == otherUserId && c.status == 'pending').toList();
///
/// if (pendingClaims.isNotEmpty)
///   ClaimReviewBanner(
///     claim: pendingClaims.first,
///     onVerified: () {
///       // Refresh chat or show confirmation
///     },
///     onRejected: () {
///       // Refresh chat or show message
///     },
///   ),
/// ```
class ClaimReviewBanner extends StatefulWidget {
  /// The pending claim to review.
  final Claim claim;

  /// Called after the claim is successfully verified.
  final VoidCallback? onVerified;

  /// Called after the claim is rejected.
  final VoidCallback? onRejected;

  /// Called after a verification is revoked (only visible for verified claims).
  final VoidCallback? onRevoked;

  const ClaimReviewBanner({
    super.key,
    required this.claim,
    this.onVerified,
    this.onRejected,
    this.onRevoked,
  });

  @override
  State<ClaimReviewBanner> createState() => _ClaimReviewBannerState();
}

class _ClaimReviewBannerState extends State<ClaimReviewBanner> {
  bool _isLoading = false;

  /// Extract the security question and answer from the claim's securityAnswers.
  MapEntry<String, String>? get _securityQA {
    final answers = widget.claim.securityAnswers;
    if (answers == null || answers.isEmpty) return null;
    final entry = answers.entries.first;
    return MapEntry(entry.key, entry.value?.toString() ?? '');
  }

  Future<void> _verifyClaim() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verify Claim'),
        content: const Text(
          'Are you sure the answer is correct? '
          'The item will be marked as verified and hidden from the map.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final service = SupabaseService();
      await service.verifyClaim(widget.claim.id);
      await service.updateItemStatus(
        itemId: widget.claim.itemId,
        itemType: widget.claim.itemType,
        status: 'verified',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Claim verified successfully!')),
      );
      widget.onVerified?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to verify: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rejectClaim() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Claim'),
        content: const Text(
          'Are you sure the answer is incorrect? '
          'The claim will be rejected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final service = SupabaseService();
      await service.rejectClaim(widget.claim.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Claim rejected.')),
      );
      widget.onRejected?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to reject: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _revokeVerification() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Revoke Verification'),
        content: const Text(
          'This will undo the verification. '
          'The item will reappear on the map as active.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final service = SupabaseService();
      await service.revokeVerification(
        claimId: widget.claim.id,
        itemId: widget.claim.itemId,
        itemType: widget.claim.itemType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification revoked. Item is active again.')),
      );
      widget.onRevoked?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to revoke: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final qa = _securityQA;
    final isPending = widget.claim.status == 'pending';
    final isVerified = widget.claim.status == 'verified';
    final isRejected = widget.claim.status == 'rejected';

    // Pick banner color based on status
    final Color bannerColor;
    final Color borderColor;
    final IconData statusIcon;
    final String statusLabel;

    if (isVerified) {
      bannerColor = Colors.green.shade50;
      borderColor = Colors.green.shade200;
      statusIcon = Icons.verified;
      statusLabel = 'Verified';
    } else if (isRejected) {
      bannerColor = Colors.red.shade50;
      borderColor = Colors.red.shade200;
      statusIcon = Icons.cancel_outlined;
      statusLabel = 'Rejected';
    } else {
      bannerColor = Colors.amber.shade50;
      borderColor = Colors.amber.shade200;
      statusIcon = Icons.pending_outlined;
      statusLabel = 'Pending Verification';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status row
          Row(
            children: [
              Icon(statusIcon, size: 18, color: borderColor),
              const SizedBox(width: 6),
              Text(
                statusLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: borderColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Security Q&A display
          if (qa != null) ...[
            Text('Q: ${qa.key}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            Text('A: ${qa.value}',
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
          ] else if (widget.claim.message != null) ...[
            Text(widget.claim.message!,
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
          ],

          // Action buttons
          if (_isLoading)
            const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _rejectClaim,
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _verifyClaim,
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Verify'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            )
          else if (isVerified)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _revokeVerification,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Revoke Verification'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: const BorderSide(color: Colors.orange),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
