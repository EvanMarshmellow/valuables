import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/claim.dart';
import '../chat/chat_screen.dart';

class MyClaimsScreen extends StatefulWidget {
  const MyClaimsScreen({super.key});

  @override
  State<MyClaimsScreen> createState() => _MyClaimsScreenState();
}

class _MyClaimsScreenState extends State<MyClaimsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _service = SupabaseService();

  List<Claim> _myClaims = [];
  List<Claim> _claimsOnMyItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _service.getMyClaims(),
        _service.getClaimsOnMyItems(),
      ]);
      if (mounted) {
        setState(() {
          _myClaims = results[0];
          _claimsOnMyItems = results[1];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancelClaim(Claim claim) async {
    final confirmed = await _confirmDialog(
        'Cancel Claim', 'Are you sure you want to cancel this claim?');
    if (!confirmed) return;

    try {
      await _service.cancelClaim(claim.id);
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Claim cancelled.'),
              backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _approveClaim(Claim claim) async {
    final confirmed = await _confirmDialog(
        'Approve Claim',
        'Approve this claim? The item will be marked as resolved and the claimant will be notified.');
    if (!confirmed) return;

    try {
      await _service.approveClaim(claim.id);
      _loadAll();
      if (!mounted) return;
      // Navigate to chat with claimant to coordinate handoff
      final claimant = await _service.getUserProfile(claim.claimantId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Claim approved! Opening chat to coordinate pickup.'),
            backgroundColor: Colors.green),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            receiverId: claim.claimantId,
            receiverName: claimant?.username ?? 'Claimant',
            claim: claim,
            itemContext: '${claim.itemType} item',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _rejectClaim(Claim claim) async {
    final confirmed = await _confirmDialog(
        'Reject Claim', 'Reject this claim?');
    if (!confirmed) return;

    try {
      await _service.rejectClaim(claim.id);
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Claim rejected.'),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<bool> _confirmDialog(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Claims',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.black,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('My Submissions'),
                  if (_myClaims.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _badge(_myClaims
                        .where((c) => c.status == 'pending')
                        .length),
                  ]
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('On My Items'),
                  if (_claimsOnMyItems.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _badge(_claimsOnMyItems
                        .where((c) => c.status == 'pending')
                        .length),
                  ]
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAll,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Claims I submitted
                RefreshIndicator(
                  onRefresh: _loadAll,
                  child: _myClaims.isEmpty
                      ? _emptyState(
                          Icons.assignment_outlined,
                          "No claims yet",
                          "When you claim a found item, it'll appear here.",
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _myClaims.length,
                          itemBuilder: (_, i) =>
                              _myClaimCard(_myClaims[i]),
                        ),
                ),

                // Tab 2: Claims on my items
                RefreshIndicator(
                  onRefresh: _loadAll,
                  child: _claimsOnMyItems.isEmpty
                      ? _emptyState(
                          Icons.inbox_outlined,
                          "No incoming claims",
                          "When someone claims one of your items, it'll appear here.",
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _claimsOnMyItems.length,
                          itemBuilder: (_, i) =>
                              _incomingClaimCard(_claimsOnMyItems[i]),
                        ),
                ),
              ],
            ),
    );
  }

  // ── Card for claims I submitted ──────────────────────────────────────────
  Widget _myClaimCard(Claim claim) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${claim.itemType.capitalize()} item',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Submitted ${_timeAgo(claim.createdAt)}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                _statusChip(claim.status),
              ],
            ),

            if (claim.message != null && claim.message!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"${claim.message}"',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ],

            if (claim.securityAnswers != null &&
                claim.securityAnswers!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Your answers (${claim.securityAnswers!.length})',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              ...claim.securityAnswers!.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• ',
                          style:
                              TextStyle(color: Colors.grey.shade500)),
                      Expanded(
                        child: Text(
                          '${e.key}: ${e.value}',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Cancel button for pending claims
            if (claim.status == 'pending') ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _cancelClaim(claim),
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Cancel Claim'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                  ),
                ),
              ),
            ],

            if (claim.resolvedAt != null) ...[
              const SizedBox(height: 6),
              Text(
                'Resolved ${_timeAgo(claim.resolvedAt!)}',
                style: TextStyle(
                    fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Card for incoming claims on my items ─────────────────────────────────
  Widget _incomingClaimCard(Claim claim) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Claim on your ${claim.itemType} item',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _timeAgo(claim.createdAt),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                _statusChip(claim.status),
              ],
            ),

            const SizedBox(height: 12),

            // Claimant's answers
            if (claim.securityAnswers != null &&
                claim.securityAnswers!.isNotEmpty) ...[
              const Text(
                'Their answers:',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: claim.securityAnswers!.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.key,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.value.toString(),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ).toList(),
                ),
              ),
            ],

            if (claim.message != null && claim.message!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Message from claimant:',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"${claim.message}"',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade800,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ],

            // Approve / Reject buttons for pending claims
            if (claim.status == 'pending') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectClaim(claim),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveClaim(claim),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (claim.resolvedAt != null) ...[
              const SizedBox(height: 6),
              Text(
                'Resolved ${_timeAgo(claim.resolvedAt!)}',
                style: TextStyle(
                    fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'cancelled':
        color = Colors.grey;
        break;
      default:
        color = Colors.orange;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status.capitalize(),
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _badge(int count) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

extension StringExtension on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}