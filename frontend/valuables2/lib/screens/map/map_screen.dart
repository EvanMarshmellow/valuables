// this file creates the map screen on our app with
// markers from Supabase, location tracking, and search functionality
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class _ItemData {
  final LatLng point;
  final String itemType;
  final String description;
  final String? imageUrl;
  final bool isLost;

  const _ItemData({
    required this.point,
    required this.itemType,
    required this.description,
    this.imageUrl,
    required this.isLost,
  });
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _ValuablesMapScreenState();
}

class _ValuablesMapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<_ItemData> _allItems = [];
  List<Marker> _markers = [];
  LatLng? userLocation;
  final TextEditingController searchController = TextEditingController();
  bool _showLost = true;
  bool _showFound = true;

  static const LatLng seattleCenter = LatLng(47.6062, -122.3321);

  // ------------------------------
  // 1. LOAD MARKERS FROM SUPABASE
  // ------------------------------
  Future<void> loadMarkers() async {
    try {
      final lostResponse = await Supabase.instance.client
          .from('lost_item_pin')
          .select()
          .neq('status', 'resolved');
      final foundResponse = await Supabase.instance.client
          .from('found_item_pin')
          .select()
          .neq('status', 'resolved');

      final List<_ItemData> items = [];

      for (var item in lostResponse) {
        final x = item['x_coord'];
        final y = item['y_coord'];
        if (x == null || y == null) continue;
        items.add(_ItemData(
          point: LatLng((x as num).toDouble(), (y as num).toDouble()),
          itemType: item['item_type'] ?? 'Unknown',
          description: item['item_description'] ?? '',
          imageUrl: item['image_url'] as String?,
          isLost: true,
        ));
      }

      for (var item in foundResponse) {
        final x = item['x_coord'];
        final y = item['y_coord'];
        if (x == null || y == null) continue;
        items.add(_ItemData(
          point: LatLng((x as num).toDouble(), (y as num).toDouble()),
          itemType: item['item_type'] ?? 'Unknown',
          description: item['item_description'] ?? '',
          imageUrl: item['image_url'] as String?,
          isLost: false,
        ));
      }

      if (mounted) {
        setState(() {
          _allItems = items;
          _applyFilter();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading markers: $e')),
        );
      }
    }
  }

  void _applyFilter() {
    final filtered = _allItems.where((item) {
      if (item.isLost && !_showLost) return false;
      if (!item.isLost && !_showFound) return false;
      return true;
    }).toList();
    _markers = _buildMarkers(filtered);
  }

  static IconData _iconForType(String itemType) {
    final t = itemType.toLowerCase();
    if (t.contains('key')) return Icons.key;
    if (t.contains('wallet')) return Icons.account_balance_wallet;
    if (t.contains('phone')) return Icons.phone_android;
    if (t.contains('laptop')) return Icons.laptop;
    if (t.contains('backpack')) return Icons.backpack;
    if (t.contains('glasses') || t.contains('sunglasses')) return Icons.remove_red_eye;
    if (t.contains('watch')) return Icons.watch;
    if (t.contains('clothing') || t.contains('jacket') || t.contains('shirt')) return Icons.checkroom;
    if (t.contains('headphone') || t.contains('airpod') || t.contains('earbud')) return Icons.headphones;
    if (t.contains('book')) return Icons.menu_book;
    if (t.contains('bike') || t.contains('bicycle')) return Icons.directions_bike;
    if (t.contains('skateboard')) return Icons.skateboarding;
    if (t.contains('umbrella')) return Icons.umbrella;
    if (t.contains('bottle') || t.contains('water')) return Icons.water_drop;
    if (t.contains('jewelry') || t.contains('ring') || t.contains('necklace')) return Icons.diamond;
    if (t.contains('id') || t.contains('card')) return Icons.credit_card;
    return Icons.category;
  }

  List<Marker> _buildMarkers(List<_ItemData> items) {
    return items.map((item) {
      final color = item.isLost ? const Color(0xFFE53935) : const Color(0xFF2E7D32);
      final icon = _iconForType(item.itemType);
      final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;

      return Marker(
        point: item.point,
        width: 54,
        height: 64,
        child: GestureDetector(
          onTap: () => _showItemDetail(item),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: hasImage
                    ? ClipOval(
                  child: Image.network(
                    item.imageUrl!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Icon(icon, color: Colors.white, size: 24),
                  ),
                )
                    : Icon(icon, color: Colors.white, size: 24),
              ),
              CustomPaint(
                size: const Size(12, 8),
                painter: _TrianglePainter(color),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  void _showItemDetail(_ItemData item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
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

                // Badge + title row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: item.isLost
                            ? Colors.red.shade50
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.isLost ? Colors.red : Colors.green,
                        ),
                      ),
                      child: Text(
                        item.isLost ? 'Lost' : 'Found',
                        style: TextStyle(
                          color: item.isLost ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.itemType,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Image — fixed height, letterboxed with black bars
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.black,
                      child: Image.network(
                        item.imageUrl!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (context, e, st) => Container(
                          height: 200,
                          color: Colors.grey.shade100,
                          alignment: Alignment.center,
                          child: Icon(Icons.broken_image,
                              color: Colors.grey.shade400, size: 48),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Description
                if (item.description.isNotEmpty) ...[
                  const Text(
                    'Description',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------
  // 2. LOCATION TRACKING
  // ------------------------------
  Future<void> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    try {
      Position pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          userLocation = LatLng(pos.latitude, pos.longitude);
        });
        _mapController.move(userLocation!, 15);
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  // ------------------------------
  // 3. SEARCH USING NOMINATIM
  // ------------------------------
  Future<void> searchPlace(String query) async {
    if (query.trim().isEmpty) return;

    final url =
        "https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1";

    try {
      final res = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'ValuablesApp/1.0'},
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          double lat = double.parse(data[0]['lat']);
          double lon = double.parse(data[0]['lon']);
          _mapController.move(LatLng(lat, lon), 15);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Place not found')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search error: $e')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadMarkers();
    getLocation();
  }

  @override
  void dispose() {
    searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ------------------------------
  // UI
  // ------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text(
          "Valuables Map",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search place...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) => searchPlace(value),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FILTER CHIPS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Lost',
                  icon: Icons.help_outline,
                  active: _showLost,
                  activeColor: const Color(0xFFE53935),
                  onTap: () => setState(() {
                    _showLost = !_showLost;
                    _applyFilter();
                  }),
                ),
                const SizedBox(width: 10),
                _FilterChip(
                  label: 'Found',
                  icon: Icons.search,
                  active: _showFound,
                  activeColor: const Color(0xFF2E7D32),
                  onTap: () => setState(() {
                    _showFound = !_showFound;
                    _applyFilter();
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: seattleCenter,
                initialZoom: 12,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.valuables2',
                ),
                MarkerLayer(markers: _markers),
                if (userLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: userLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.my_location,
                            color: Colors.blue, size: 35),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "loc",
            onPressed: getLocation,
            tooltip: "My Location",
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "reload",
            onPressed: loadMarkers,
            tooltip: "Reload Markers",
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}

// ── Triangle pointer below each pin circle ─────────────────────────────────
class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

// ── Filter toggle chip ─────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? activeColor : Colors.grey.shade300,
          ),
          boxShadow: active
              ? [BoxShadow(
              color: activeColor.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2))]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: active ? Colors.white : Colors.grey.shade600),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}