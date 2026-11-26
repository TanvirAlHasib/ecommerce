/// Product Review data model.
class ReviewModel {
  final String id;
  final String productId;
  final String comment;
  final double rating;
  final String? reviewerName;
  final String? reviewerAvatar;
  final DateTime? createdAt;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.comment,
    required this.rating,
    this.reviewerName,
    this.reviewerAvatar,
    this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    String? name;
    String? avatar;
    if (json['user'] is Map) {
      final user = json['user'];
      final first = user['first_name'] ?? '';
      final last = user['last_name'] ?? '';
      name = '$first $last'.trim();
      avatar = user['avatar_url'];
    } else if (json['first_name'] != null) {
      name = '${json['first_name']} ${json['last_name'] ?? ''}'.trim();
    }

    return ReviewModel(
      id: json['_id'] ?? json['id'] ?? '',
      productId: json['product'] is Map ? json['product']['_id'] : (json['product']?.toString() ?? ''),
      comment: json['comment'] ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
      reviewerName: (name != null && name.isNotEmpty) ? name : 'Verified Buyer',
      reviewerAvatar: avatar,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'product': productId,
      'comment': comment,
      'rating': rating,
    };
  }
}
