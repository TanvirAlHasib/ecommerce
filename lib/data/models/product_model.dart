/// Product data model containing detailed specs, pricing, photos, and variants.
class ProductModel {
  final String id;
  final String title;
  final String slug;
  final String? brandId;
  final String? brandName;
  final List<String> categories;
  final double currentPrice;
  final double? regularPrice;
  final String? description;
  final String? metaDescription;
  final List<String> photos;
  final List<String> colors;
  final List<String> sizes;
  final List<String> tags;
  final int quantity;
  final double rating;

  const ProductModel({
    required this.id,
    required this.title,
    required this.slug,
    this.brandId,
    this.brandName,
    this.categories = const [],
    required this.currentPrice,
    this.regularPrice,
    this.description,
    this.metaDescription,
    this.photos = const [],
    this.colors = const [],
    this.sizes = const [],
    this.tags = const [],
    this.quantity = 0,
    this.rating = 4.8,
  });

  String get primaryPhoto {
    if (photos.isNotEmpty && photos.first.isNotEmpty) {
      return photos.first;
    }
    return 'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Parse photos safely
    List<String> parsedPhotos = [];
    if (json['photos'] is List) {
      parsedPhotos = (json['photos'] as List).map((e) => e.toString()).toList();
    } else if (json['photo'] != null) {
      parsedPhotos = [json['photo'].toString()];
    } else if (json['image'] != null) {
      parsedPhotos = [json['image'].toString()];
    }

    // Parse colors safely
    List<String> parsedColors = [];
    if (json['colors'] is List) {
      parsedColors = (json['colors'] as List).map((e) => e.toString()).toList();
    } else if (json['color'] != null) {
      parsedColors = [json['color'].toString()];
    }
    if (parsedColors.isEmpty) {
      parsedColors = ['Red', 'Green', 'Blue', 'Black'];
    }

    // Parse sizes safely
    List<String> parsedSizes = [];
    if (json['sizes'] is List) {
      parsedSizes = (json['sizes'] as List).map((e) => e.toString()).toList();
    } else if (json['size'] != null) {
      parsedSizes = [json['size'].toString()];
    }
    if (parsedSizes.isEmpty) {
      parsedSizes = ['S', 'M', 'L', 'XL', 'XXL'];
    }

    // Parse categories
    List<String> parsedCategories = [];
    if (json['categories'] is List) {
      parsedCategories = (json['categories'] as List).map((e) {
        if (e is Map) return (e['_id'] ?? e['id'] ?? '').toString();
        return e.toString();
      }).toList();
    }

    // Parse brand
    String? brandId;
    String? brandName;
    if (json['brand'] is Map) {
      brandId = json['brand']['_id']?.toString();
      brandName = json['brand']['title']?.toString();
    } else if (json['brand'] != null) {
      brandId = json['brand'].toString();
    }

    // Parse prices safely
    double currentPrice = 0.0;
    if (json['current_price'] != null) {
      currentPrice = double.tryParse(json['current_price'].toString()) ?? 0.0;
    } else if (json['price'] != null) {
      currentPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }

    double? regularPrice;
    if (json['regular_price'] != null) {
      regularPrice = double.tryParse(json['regular_price'].toString());
    }

    return ProductModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Product',
      slug: json['slug'] ?? '',
      brandId: brandId,
      brandName: brandName,
      categories: parsedCategories,
      currentPrice: currentPrice,
      regularPrice: regularPrice,
      description: json['description'],
      metaDescription: json['meta_description'],
      photos: parsedPhotos,
      colors: parsedColors,
      sizes: parsedSizes,
      tags: json['tags'] is List ? (json['tags'] as List).map((e) => e.toString()).toList() : [],
      quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      rating: double.tryParse(json['rating']?.toString() ?? '4.8') ?? 4.8,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'slug': slug,
      if (brandId != null) 'brand': brandId,
      'categories': categories,
      'current_price': currentPrice,
      if (regularPrice != null) 'regular_price': regularPrice,
      if (description != null) 'description': description,
      'photos': photos,
      'colors': colors,
      'sizes': sizes,
      'tags': tags,
      'quantity': quantity,
    };
  }
}
