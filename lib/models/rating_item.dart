class RatingItem {
  final String id;
  final String userName;
  final int stars;
  final String? comment;
  final DateTime createdAt;

  RatingItem({
    required this.id,
    required this.userName,
    required this.stars,
    this.comment,
    required this.createdAt,
  });

  factory RatingItem.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? {};
    final rawName = (user['name'] as String?)?.trim() ?? '';
    final rawEmail = (user['email'] as String?) ?? '';

    final displayName = rawName.isNotEmpty
        ? rawName
        : (rawEmail.isNotEmpty ? rawEmail.split('@').first : 'Client');

    return RatingItem(
      id: json['_id'] as String,
      userName: displayName,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String?,
      createdAt:
      DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class RatingListResponse {
  final List<RatingItem> items;
  final int count;
  final double avg;

  const RatingListResponse({
    required this.items,
    required this.count,
    required this.avg,
  });
}
