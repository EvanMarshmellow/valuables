import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/supabase_service.dart';
import '../../models/user.dart';
import '../../models/found_item.dart';
import '../../models/lost_item.dart';
import '../claims/my_claims_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late SupabaseService _supabaseService;
  User? _profile;
  double? _liveRating; // fetched live from ratings table
  bool _isLoading = true;
  bool _isEditingUsername = false;
  bool _isUploadingPic = false;
  final _usernameController = TextEditingController();

  // My Items state
  List<FoundItem> _myFoundItems = [];
  List<LostItem> _myLostItems = [];
  bool _itemsLoading = false;
  bool _itemsExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _supabaseService = context.read<SupabaseService>();
      _loadProfile();
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = _supabaseService.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      return;
    }

    final profile = await _supabaseService.getUserProfile(user.id);
    // Fetch live rating directly from ratings table — more reliable than users.rating
    final liveRating = await _supabaseService.getUserRating(user.id);

    if (!mounted) return;
    setState(() {
      _profile = profile;
      _liveRating = liveRating;
      _usernameController.text = profile?.username ?? '';
      _isLoading = false;
    });
  }

  Future<void> _loadMyItems() async {
    setState(() => _itemsLoading = true);
    final found = await _supabaseService.fetchMyFoundItems();
    final lost = await _supabaseService.fetchMyLostItems();
    if (!mounted) return;
    setState(() {
      _myFoundItems = found;
      _myLostItems = lost;
      _itemsLoading = false;
    });
  }

  Future<void> _saveUsername() async {
    try {
      await _supabaseService.updateUsername(_usernameController.text.trim());
      await _loadProfile();
      if (!mounted) return;
      setState(() => _isEditingUsername = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username updated!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _pickAndUploadProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() => _isUploadingPic = true);

    try {
      final bytes = await picked.readAsBytes();
      await _supabaseService.uploadProfilePicture(bytes);
      await _loadProfile(); // reload to get new URL
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile picture updated!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPic = false);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _supabaseService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  Future<void> _deleteFoundItem(FoundItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.itemDescription}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _supabaseService.deleteFoundItem(item.id);
      await _loadMyItems();
    }
  }

  Future<void> _deleteLostItem(LostItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.itemDescription}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _supabaseService.deleteLostItem(item.id);
      await _loadMyItems();
    }
  }

  Widget _buildStarRow(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = i + 1;
        IconData icon;
        if (rating >= starValue) {
          icon = Icons.star;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }
        return Icon(icon, color: Colors.amber, size: 20);
      }),
    );
  }

  Widget _buildProfileAvatar() {
    final picUrl = _profile?.profilePic;

    return GestureDetector(
      onTap: _isUploadingPic ? null : _pickAndUploadProfilePicture,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: picUrl != null && picUrl.isNotEmpty
                ? NetworkImage(picUrl)
                : null,
            child: _isUploadingPic
                ? const CircularProgressIndicator()
                : (picUrl == null || picUrl.isEmpty)
                ? const Icon(Icons.person, size: 48, color: Colors.grey)
                : null,
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildMyItemsSection() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text(
              'My Items',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_itemsLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                Icon(_itemsExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () async {
              final nowExpanded = !_itemsExpanded;
              setState(() => _itemsExpanded = nowExpanded);
              if (nowExpanded &&
                  _myFoundItems.isEmpty &&
                  _myLostItems.isEmpty) {
                await _loadMyItems();
              }
            },
          ),
          if (_itemsExpanded) ...[
            const Divider(height: 1),
            if (_myFoundItems.isEmpty && _myLostItems.isEmpty && !_itemsLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No items posted yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else ...[
              if (_myFoundItems.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 16, color: Colors.green),
                      const SizedBox(width: 6),
                      Text(
                        'Found Items (${_myFoundItems.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                ..._myFoundItems.map(
                  (item) => _buildItemTile(
                    name: item.itemDescription,
                    status: item.status,
                    isFound: true,
                    onDelete: () => _deleteFoundItem(item),
                  ),
                ),
              ],
              if (_myLostItems.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.help_outline,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Lost Items (${_myLostItems.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                ..._myLostItems.map(
                  (item) => _buildItemTile(
                    name: item.itemDescription,
                    status: item.status,
                    isFound: false,
                    onDelete: () => _deleteLostItem(item),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildItemTile({
    required String name,
    required String status,
    required bool isFound,
    required VoidCallback onDelete,
  }) {
    final statusColor = switch (status) {
      'active' => Colors.green,
      'resolved' => Colors.blue,
      'verified' => Colors.purple,
      _ => Colors.grey,
    };

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      leading: Icon(
        isFound ? Icons.search : Icons.help_outline,
        size: 20,
        color: isFound ? Colors.green : Colors.orange,
      ),
      title: Text(name, style: const TextStyle(fontSize: 14)),
      subtitle: Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 11,
            color: statusColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
        onPressed: onDelete,
        tooltip: 'Delete',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final rating = _liveRating; // use live rating, not profile.rating
    final hasRating = rating != null && rating > 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Picture ─────────────────────────────────────────
            Center(child: _buildProfileAvatar()),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Tap to change photo',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
            ),

            const SizedBox(height: 20),

            // ── Username card ───────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Username',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        if (!_isEditingUsername)
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () =>
                                setState(() => _isEditingUsername = true),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (_isEditingUsername)
                      Row(
                        children: [
                          const Text('@', style: TextStyle(fontSize: 24)),
                          Expanded(
                            child: TextField(
                              controller: _usernameController,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: _saveUsername,
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => setState(() {
                              _isEditingUsername = false;
                              _usernameController.text =
                                  _profile?.username ?? '';
                            }),
                          ),
                        ],
                      )
                    else
                      Text(
                        '@${_profile?.username ?? 'unknown'}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Account info card ───────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Account Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.email, color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(
                          _profile?.email ?? 'Not logged in',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ── Rating card ─────────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_border, size: 28),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rating',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (hasRating) ...[
                          Row(
                            children: [
                              _buildStarRow(rating),
                              const SizedBox(width: 8),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                ' / 5.0',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ] else
                          Text(
                            'No ratings yet',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade500,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ── My Items ────────────────────────────────────────────────
            _buildMyItemsSection(),

            const SizedBox(height: 8),

            // ── My Claims ───────────────────────────────────────────────
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment_outlined),
                title: const Text(
                  'My Claims',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyClaimsScreen()),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Logout ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
