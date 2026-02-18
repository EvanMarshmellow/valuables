import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/supabase_service.dart';
import '../../models/found_item.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<Marker> _markers = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Default center: University of Washington campus
  static const LatLng _defaultCenter = LatLng(47.6553, -122.3035);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final foundItems = await _supabaseService.fetchFoundItems();
      final markers = <Marker>[];

      for (final item in foundItems) {
        if (item.xCoord == 0.0 && item.yCoord == 0.0) continue;

        markers.add(
          Marker(
            point: LatLng(item.xCoord, item.yCoord),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showItemInfo(item),
              child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
            ),
          ),
        );
      }

      if (mounted) {
        setState(() {
          _markers = markers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load items: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _showItemInfo(FoundItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.itemType, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(item.itemDescription),
            const SizedBox(height: 8),
            Text('Found: ${item.dateFound.month}/${item.dateFound.day}/${item.dateFound.year}',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadItems();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return FlutterMap(
      options: MapOptions(
        initialCenter: _defaultCenter,
        initialZoom: 15.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.valuables2',
        ),
        MarkerLayer(markers: _markers),
      ],
    );
  }
}
