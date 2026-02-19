// // lib/widgets/lost_items_list.dart
// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../../models/lost_item.dart';

// class LostItemsList extends StatelessWidget {
//   const LostItemsList({super.key});

//   Future<List<LostItem>> fetchLostItems() async {
//     final response = await Supabase.instance.client
//         .from('lost_item_pin') // ensure this matches your actual table name
//         .select()
//         .order('created_at', ascending: false)
//         .limit(10);

//     return (response as List)
//         .map((json) => LostItem.fromJson(json))
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<List<LostItem>>(
//       future: fetchLostItems(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(child: Text('Error: ${snapshot.error}'));
//         }

//         final items = snapshot.data ?? [];

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Text('Item Bounty',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             ),
//             SizedBox(
//               height: 200,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: items.length,
//                 itemBuilder: (context, index) {
//                   final item = items[index];
//                   return Container(
//                     width: 160,
//                     margin: const EdgeInsets.symmetric(horizontal: 8),
//                     child: Card(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Image.network(
//                             item.imageUrl ?? '', // fallback to empty string or placeholder
//                             height: 100,
//                             width: double.infinity,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(
//                               item.itemType,
//                               style: const TextStyle(
//                                   fontWeight: FontWeight.bold, fontSize: 14),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 8),
//                             child: Text(
//                               item.itemDescription,
//                               maxLines: 2,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(
//                               (item.bounty ?? 0) > 0
//                                   ? '\$${(item.bounty ?? 0).toStringAsFixed(0)} bounty'
//                                   : 'No bounty',
//                               style: const TextStyle(fontSize: 12, color: Colors.green),
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(
//                               '${_timeAgo(item.createdAt)} ago',
//                               style: const TextStyle(
//                                   fontSize: 10, color: Colors.grey),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   String _timeAgo(DateTime date) {
//     final diff = DateTime.now().difference(date);
//     if (diff.inMinutes < 60) return '${diff.inMinutes} minutes';
//     if (diff.inHours < 24) return '${diff.inHours} hours';
//     return '${diff.inDays} days';
//   }
// }

// lib/widgets/lost_items_list.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/lost_item.dart';

class LostItemsList extends StatelessWidget {
  const LostItemsList({super.key});

  Future<List<LostItem>> fetchLostItems() async {
    final response = await Supabase.instance.client
        .from('lost_item_pin')
        .select()
        .order('created_at', ascending: false)
        .limit(10);

    return (response as List)
        .map((json) => LostItem.fromJson(json))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LostItem>>(
      future: fetchLostItems(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final items = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Item Bounty',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: item.imageUrl != null &&
                                    item.imageUrl!.isNotEmpty
                                ? Image.network(
                                    item.imageUrl!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.broken_image),
                                  )
                                : const Icon(Icons.image_not_supported,
                                    size: 100),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            child: Text(
                              '${item.userId} - ${_timeAgo(item.createdAt)} ago',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              item.itemType,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              item.itemDescription,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              (item.bounty ?? 0) > 0
                                  ? '\$${(item.bounty ?? 0).toStringAsFixed(0)} bounty'
                                  : 'No bounty',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes';
    if (diff.inHours < 24) return '${diff.inHours} hours';
    return '${diff.inDays} days';
  }
}

