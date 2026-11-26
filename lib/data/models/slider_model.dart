/// Slider/Banner data model used for promotional carousels.
class SliderModel {
  final String id;
  final String photoUrl;
  final String? description;
  final String? productId;
  final String? brandId;
  final String? categoryId;

  const SliderModel({
    required this.id,
    required this.photoUrl,
    this.description,
    this.productId,
    this.brandId,
    this.categoryId,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['_id'] ?? json['id'] ?? '',
      photoUrl: json['photo_url'] ?? json['photo'] ?? json['image'] ?? '',
      description: json['description'] ?? 'Happy New Year Special Deal Save 30%',
      productId: json['product'] is Map ? json['product']['_id'] : json['product']?.toString(),
      brandId: json['brand'] is Map ? json['brand']['_id'] : json['brand']?.toString(),
      categoryId: json['category'] is Map ? json['category']['_id'] : json['category']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'photo_url': photoUrl,
      if (description != null) 'description': description,
      if (productId != null) 'product': productId,
      if (brandId != null) 'brand': brandId,
      if (categoryId != null) 'category': categoryId,
    };
  }
}
