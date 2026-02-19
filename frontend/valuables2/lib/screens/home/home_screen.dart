// Code for the homescreen is in this file
// Right now this page is connected to the backend
// and displays the mockdata stored in the database
import 'package:flutter/material.dart';
import 'found_items_list.dart';
import 'lost_items_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lost & Found')),
      body: SingleChildScrollView(
        child: Column(
          children: const [
            // FoundItemsList(),
            SizedBox(height: 16),
            LostItemsList(),
          ],
        ),
      ),
    );
  }
}

// // Code for the homescreen is in this file
// // Right now this page is connected to the backend
// // and displays the mockdata stored in the database
// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final supabase = Supabase.instance.client;

//   Future<List<dynamic>> fetchItems() async {
//     final response = await supabase
//         .from('FoundItemPIN')
//         .select()
//         .catchError((e) {
//       print("SUPABASE ERROR: $e");
//     });
//     print("SUPABASE RESPONSE: $response");
//     return response;
//   }

//   // Right now just displaying mock found items
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         title: const Text("Lost & Found Items Display"),
//       ),
//       body: FutureBuilder<List<dynamic>>(
//         future: fetchItems(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (snapshot.hasError) {
//             return Center(child: Text("Error: ${snapshot.error}"));
//           }

//           final items = snapshot.data ?? [];

//           if (items.isEmpty) {
//             return const Center(child: Text("No items found"));
//           }

//           return ListView.builder(
//             itemCount: items.length,
//             itemBuilder: (context, index) {
//               final item = items[index];

//               return ListTile(
//                 title: Text(item['item_type'] ?? "No type"),
//                 subtitle: Text(item['item_description'] ?? "No description"),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
