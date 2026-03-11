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
  String _selectedItemTab = 'found';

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

  Future<({List<Map<String, dynamic>> items, Map<String, double> ratings})>
  _fetchItemsWithRatings() async {
    final client = Supabase.instance.client;

    final foundRes = await client
        .from('found_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(20);

    final lostRes = await client
        .from('lost_item_pin')
        .select()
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

    final posterIds = all
        .map((item) => item['user_id'] as String?)
        .where((id) => id != null)
        .toSet()
        .cast<String>()
        .toList();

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

  Widget _ratingChip(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 10),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(
      Map<String, dynamic> item,
      Map<String, double> ratings,
      ) {
    final isFound = item['_table'] == 'found';
    final imageUrl = item['image_url'] as String?;
    final posterId = item['user_id'] as String?;
    final posterRating = posterId != null ? ratings[posterId] : null;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
      ),
      child: ClipRect(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Square image with letterboxing
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    color: Colors.black,
                    child: hasImage
                        ? Image.network(
                      imageUrl,
                      fit: BoxFit.contain, // letterbox, no crop/stretch
                      errorBuilder: (_, _, _) => _gridPlaceholder(),
                    )
                        : _gridPlaceholder(),
                  ),
                ),
              ),

              // Found / Lost badge
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // Rating badge
              if (posterRating != null && posterRating > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: _ratingChip(posterRating),
                ),
            ],
          ),

          const SizedBox(height: 3),

          // Item type
          Text(
            item['item_type'] ?? 'Unknown',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // Description
          Text(
            item['item_description'] ?? '',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // Time ago
          Text(
            _timeAgo(item['created_at']),
            style: TextStyle(color: Colors.grey.shade400, fontSize: 9),
          ),
        ],
      ),
      ),
    );
  }

  Widget _gridPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.image, size: 40, color: Colors.grey),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _itemsGrid(
    List<Map<String, dynamic>> items,
    Map<String, double> ratings,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.65,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildGridItem(items[index], ratings),
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _emptySectionMessage(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
    );
  }

  Widget _itemTypeTabs() {
    Widget tab(String label, String value) {
      final selected = _selectedItemTab == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _selectedItemTab = value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? Colors.black : Colors.grey.shade300,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(
        children: [
          tab('Found Items', 'found'),
          const SizedBox(width: 10),
          tab('Lost Items', 'lost'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        title: const Text(
          'Lost & Found',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RecommendationsScreen(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 16, color: Colors.orange.shade700),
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
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<
            ({List<Map<String, dynamic>> items, Map<String, double> ratings})>(
          future: _fetchItemsWithRatings(),
          builder: (context, snapshot) {
            return CustomScrollView(
              slivers: [
                // ── Search bar ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                              color: selected ? Colors.black : Colors.white,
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
                                  color:
                                  selected ? Colors.white : Colors.black,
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

                SliverToBoxAdapter(child: _itemTypeTabs()),

                // ── Grid sections ───────────────────────────────────────
                if (snapshot.connectionState == ConnectionState.waiting)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  const SliverFillRemaining(
                    child: Center(child: Text('Error loading items')),
                  )
                else
                  ...() {
                    final data = snapshot.data!;
                    final items = _filter(data.items);
                    final ratings = data.ratings;

                    if (items.isEmpty) {
                      return <Widget>[
                        const SliverFillRemaining(
                          child: Center(child: Text('No items found')),
                        ),
                      ];
                    }

                    final foundItems =
                        items.where((item) => item['_table'] == 'found').toList();
                    final lostItems =
                        items.where((item) => item['_table'] == 'lost').toList();

                    final visibleItems = _selectedItemTab == 'found'
                        ? foundItems
                        : lostItems;
                    final visibleTitle = _selectedItemTab == 'found'
                        ? 'Found Items'
                        : 'Lost Items';

                    return <Widget>[
                      SliverToBoxAdapter(child: _sectionHeader(visibleTitle)),
                      if (visibleItems.isNotEmpty)
                        _itemsGrid(visibleItems, ratings)
                      else
                        SliverToBoxAdapter(
                          child: _emptySectionMessage(
                            _selectedItemTab == 'found'
                                ? 'No found items match your filters.'
                                : 'No lost items match your filters.',
                          ),
                        ),
                    ];
                  }(),
              ],
            );
          },
        ),
      ),
    );
  }
}