// this file creates the list of found items on the homescreen
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/found_item.dart';
// TODO: Import for claim button integration:
// import '../../widgets/security_question_dialog.dart';

class FoundItemsList extends StatelessWidget {
  const FoundItemsList({super.key});

  Future<List<FoundItem>> fetchFoundItems() async {
    final response = await Supabase.instance.client
        .from('found_item_pin')
        .select()
        .neq('status', 'verified')
        .order('created_at', ascending: false)
        .limit(10);

    return (response as List<dynamic>)
        .map((json) => FoundItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoundItem>>(
      future: fetchFoundItems(),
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
              child: Text('Recently Added',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(
              height: 200,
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
                          Image.network(
                            item.imageUrl, // fallback to empty string or placeholder
                            height: 100,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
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
                              '${_timeAgo(item.createdAt)} ago',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                            ),
                          ),
                          // TODO: Add a Claim button at the bottom of each card.
                          // When tapped, show the SecurityQuestionDialog:
                          //
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 8),
                          //   child: SizedBox(
                          //     width: double.infinity,
                          //     child: ElevatedButton(
                          //       onPressed: () async {
                          //         final question = (item.securityQuestions.isNotEmpty)
                          //             ? (item.securityQuestions.first is Map
                          //                 ? item.securityQuestions.first['question'] ?? ''
                          //                 : item.securityQuestions.first.toString())
                          //             : '';
                          //         final claimed = await SecurityQuestionDialog.show(
                          //           context: context,
                          //           itemId: item.id,
                          //           itemType: 'found',
                          //           posterId: item.userId,
                          //           securityQuestion: question,
                          //         );
                          //         if (claimed == true) {
                          //           // Navigate to chat with item.userId
                          //         }
                          //       },
                          //       child: const Text('Claim'),
                          //     ),
                          //   ),
                          // ),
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
