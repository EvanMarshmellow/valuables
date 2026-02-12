// The code in this file sets up the MAP page where items will be pinned
//
// Right now just has placeholder text for page to exist
import 'package:flutter/material.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: const Center(child: Text('This is the Map screen')),
    );
  }
}
