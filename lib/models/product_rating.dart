class ProductRating {
  final String id;
  final String userName;
  final String? userEmail;
  final double stars;
  final String comment;
  final DateTime createdAt;

  ProductRating({
    required this.id,
    required this.userName,
    required this.userEmail,
    required this.stars,
    required this.comment,
    required this.createdAt,
  });

  factory ProductRating.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? {};
    final created = json['createdAt'] as String?;
    return ProductRating(
      id: json['_id']?.toString() ?? '',
      userName: (user['name'] as String?)?.trim().isNotEmpty == true
          ? user['name'] as String
          : (user['email'] as String?)?.split('@').first ?? 'Client',
      userEmail: user['email'] as String?,
      stars: (json['stars'] ?? 0).toDouble(),
      comment: (json['comment'] as String?)?.trim() ?? '',
      createdAt:
      created != null ? DateTime.tryParse(created) ?? DateTime.now() : DateTime.now(),
    );
  }
}
