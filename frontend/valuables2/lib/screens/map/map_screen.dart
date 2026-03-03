// this file creates the map screen on our app with
// markers from Supabase, location tracking, and search functionality
import 'dart:convert';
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
  List<Marker> _markers = [];
  LatLng? userLocation;
  final TextEditingController searchController = TextEditingController();

  static const LatLng seattleCenter = LatLng(47.6062, -122.3321);

  // ------------------------------
  // 1. LOAD MARKERS FROM SUPABASE
  // ------------------------------
  Future<void> loadMarkers() async {
    try {
      // Filter out resolved items so they no longer appear on the map
      final lostResponse =
          await Supabase.instance.client.from('lost_item_pin').select().neq('status', 'resolved');
      final foundResponse =
          await Supabase.instance.client.from('found_item_pin').select().neq('status', 'resolved');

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
          _markers = _buildMarkers(items);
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

  List<Marker> _buildMarkers(List<_ItemData> items) {
    return items.map((item) {
      return Marker(
        point: item.point,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showItemDetail(item),
          child: Icon(
            Icons.location_pin,
            color: item.isLost ? Colors.red : Colors.green,
            size: 40,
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

                // Badge row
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

                // Image
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl!,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, e, st) => Container(
                        height: 220,
                        color: Colors.grey.shade100,
                        alignment: Alignment.center,
                        child: Icon(Icons.broken_image,
                            color: Colors.grey.shade400, size: 48),
                      ),
                    ),
                  ),
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  const SizedBox(height: 16),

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
      appBar: AppBar(title: const Text("Valuables Map")),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: "Search place",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) => searchPlace(value),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => searchPlace(searchController.text),
                )
              ],
            ),
          ),

          // LEGEND
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.location_pin, color: Colors.red, size: 18),
                const SizedBox(width: 4),
                Text('Lost', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(width: 16),
                const Icon(Icons.location_pin, color: Colors.green, size: 18),
                const SizedBox(width: 4),
                Text('Found', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              ],
            ),
          ),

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

      // BUTTONS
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
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "clear",
            onPressed: () => setState(() {
              _markers = [];
            }),
            tooltip: "Clear Markers",
            child: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }
}
