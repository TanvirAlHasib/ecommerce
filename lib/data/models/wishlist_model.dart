import 'product_model.dart';

/// Wishlist item data model.
class WishlistItemModel {
  final String id;
  final String productId;
  final ProductModel? product;

  const WishlistItemModel({
    required this.id,
    required this.productId,
    this.product,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    ProductModel? productObj;
    String prodId = '';

    if (json['product'] is Map) {
      productObj = ProductModel.fromJson(json['product']);
      prodId = productObj.id;
    } else if (json['product'] != null) {
      prodId = json['product'].toString();
    }

    return WishlistItemModel(
      id: json['_id'] ?? json['id'] ?? '',
      productId: prodId,
      product: productObj,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'product': productId,
    };
  }
}
