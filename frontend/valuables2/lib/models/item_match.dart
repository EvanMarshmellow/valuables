class ItemMatch {
  final Map<String, dynamic> lostItem;
  final Map<String, dynamic> foundItem;
  final int score; // 0–100
  final String reason; // e.g. "Same type · Nearby"

  const ItemMatch({
    required this.lostItem,
    required this.foundItem,
    required this.score,
    required this.reason,
  });
}
