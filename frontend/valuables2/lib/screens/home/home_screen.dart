import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../claims/item_detail_screen.dart';
import 'recommendations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const List<Map<String, dynamic>> _categories = [
    {'label': 'All', 'icon': Icons.grid_view},
    {'label': 'Keys', 'icon': Icons.key},
    {'label': 'Wallet', 'icon': Icons.account_balance_wallet},
    {'label': 'Phone', 'icon': Icons.phone_android},
    {'label': 'Laptop', 'icon': Icons.laptop},
    {'label': 'Backpack', 'icon': Icons.backpack},
    {'label': 'Glasses', 'icon': Icons.remove_red_eye},
    {'label': 'Watch', 'icon': Icons.watch},
    {'label': 'Clothing', 'icon': Icons.checkroom},
    {'label': 'Other', 'icon': Icons.category},
  ];

  /// Fetches all active items AND a rating map for every poster in one go.
  Future<({List<Map<String, dynamic>> items, Map<String, double> ratings})>
      _fetchItemsWithRatings() async {
    final client = Supabase.instance.client;

    final foundRes = await client
        .from('found_item_pin')
        .select()
        .eq('status', 'active')
        .order('created_at', ascending: false)
        .limit(20);

    final lostRes = await client
        .from('lost_item_pin')
        .select()
        .eq('status', 'active')
        .order('created_at', ascending: false)
        .limit(20);

    final found = (foundRes as List)
        .map((e) => <String, dynamic>{...(e as Map<String, dynamic>), '_table': 'found'})
        .toList();
    final lost = (lostRes as List)
        .map((e) => <String, dynamic>{...(e as Map<String, dynamic>), '_table': 'lost'})
        .toList();

    final all = [...found, ...lost];
    all.sort((a, b) =>
        DateTime.parse(b['created_at']).compareTo(DateTime.parse(a['created_at'])));

    // Collect unique poster IDs (user_id field on items)
    final posterIds = all
        .map((item) => item['user_id'] as String?)
        .where((id) => id != null)
        .toSet()
        .cast<String>()
        .toList();

    // Batch-fetch ratings for all posters in one query
    final Map<String, double> ratings = {};
    if (posterIds.isNotEmpty) {
      final usersRes = await client
          .from('users')
          .select('id, rating')
          .inFilter('id', posterIds);

      for (final row in (usersRes as List)) {
        final id = row['id'] as String?;
        final raw = row['rating'];
        if (id != null && raw != null) {
          ratings[id] = (raw as num).toDouble();
        }
      }
    }

    return (items: all, ratings: ratings);
  }

  List<Map<String, dynamic>> _filter(List<Map<String, dynamic>> items) {
    return items.where((item) {
      final type = (item['item_type'] as String? ?? '').toLowerCase();
      final desc = (item['item_description'] as String? ?? '').toLowerCase();
      final matchCat =
          _selectedCategory == 'All' ||
          type.contains(_selectedCategory.toLowerCase());
      final matchSearch =
          _searchQuery.isEmpty ||
          type.contains(_searchQuery.toLowerCase()) ||
          desc.contains(_searchQuery.toLowerCase());
      return matchCat && matchSearch;
    }).toList();
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  /// Compact inline rating chip: ⭐ 4.3
  Widget _ratingChip(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 12),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<
            ({List<Map<String, dynamic>> items, Map<String, double> ratings})>(
          future: _fetchItemsWithRatings(),
          builder: (context, snapshot) {
            return CustomScrollView(
              slivers: [
                // ── Header row ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Lost & Found',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RecommendationsScreen()),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: Colors.orange.shade200),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome,
                                    size: 16,
                                    color: Colors.orange.shade700),
                                const SizedBox(width: 5),
                                Text(
                                  'Matches',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Search bar ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(
                                hintText: 'Search lost & found items...',
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (val) =>
                                  setState(() => _searchQuery = val),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Category chips ───────────────────────────────────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 52,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _categories.length,
                      itemBuilder: (context, i) {
                        final cat = _categories[i];
                        final selected = _selectedCategory == cat['label'];
                        return GestureDetector(
                          onTap: () => setState(
                              () => _selectedCategory = cat['label'] as String),
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  selected ? Colors.black : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? Colors.black
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cat['icon'] as IconData,
                                  size: 14,
                                  color: selected
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  cat['label'] as String,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ── Item list ────────────────────────────────────────────
                if (snapshot.connectionState == ConnectionState.waiting)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  const SliverFillRemaining(
                    child: Center(child: Text('Error loading items')),
                  )
                else
                  Builder(
                    builder: (context) {
                      final data = snapshot.data!;
                      final items = _filter(data.items);
                      final ratings = data.ratings;

                      if (items.isEmpty) {
                        return const SliverFillRemaining(
                          child: Center(child: Text('No items found')),
                        );
                      }

                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = items[index];
                            final isFound = item['_table'] == 'found';
                            final imageUrl = item['image_url'] as String?;
                            final posterId = item['user_id'] as String?;
                            final posterRating = posterId != null
                                ? ratings[posterId]
                                : null;

                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ItemDetailScreen(item: item),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // Card image with overlaid badges
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: imageUrl != null &&
                                                  imageUrl.isNotEmpty
                                              ? Image.network(
                                                  imageUrl,
                                                  height: 220,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (context, e, st) =>
                                                          _imagePlaceholder(),
                                                )
                                              : _imagePlaceholder(),
                                        ),

                                        // Found / Lost badge (top-left)
                                        Positioned(
                                          top: 12,
                                          left: 12,
                                          child: Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isFound
                                                  ? Colors.green.shade600
                                                  : Colors.red.shade600,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              isFound ? 'Found' : 'Lost',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Poster rating badge (top-right)
                                        if (posterRating != null &&
                                            posterRating > 0)
                                          Positioned(
                                            top: 12,
                                            right: 12,
                                            child: _ratingChip(posterRating),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    // Item type + time
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item['item_type'] ?? 'Unknown',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          _timeAgo(item['created_at']),
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),

                                    // Description
                                    Text(
                                      item['item_description'] ?? '',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: items.length,
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.image, size: 60, color: Colors.grey),
    );
  }
}