// this file creates the map screen on our app with
// markers from Supabase, location tracking, and search functionality
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _ValuablesMapScreenState();
}

class _ValuablesMapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<Marker> markers = [];
  LatLng? userLocation;
  final TextEditingController searchController = TextEditingController();

  // Seattle coordinates
  static const LatLng seattleCenter = LatLng(47.6062, -122.3321);

  // ------------------------------
  // 1. LOAD MARKERS FROM SUPABASE
  // ------------------------------
  Future<void> loadMarkers() async {
    try {
      final response =
      await Supabase.instance.client.from('lost_item_pin').select();

      List<Marker> loaded = [];

      for (var item in response) {
        loaded.add(
          Marker(
            point: LatLng(
              (item['x_coord'] as num).toDouble(),
              (item['y_coord'] as num).toDouble(),
            ),
            width: 40,
            height: 40,
            child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
          ),
        );
      }

      if (mounted) {
        setState(() => markers = loaded);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading markers: $e')),
        );
      }
    }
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

    // Fixed: Removed space before $query
    final url =
        "https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1";

    try {
      final res = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'ValuablesApp/1.0',
        },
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
                  // Fixed: Removed space in URL template
                  urlTemplate:
                  "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.valuables2',
                ),

                MarkerLayer(markers: markers),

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
            onPressed: () => setState(() => markers.clear()),
            tooltip: "Clear Markers",
            child: const Icon(Icons.delete),
          ),
        ],
      ),
    );
  }
}