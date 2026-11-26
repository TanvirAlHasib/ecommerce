import 'product_model.dart';

/// Shopping Cart item model.
class CartItemModel {
  final String id;
  final String productId;
  final ProductModel? product;
  final int quantity;
  final String? color;
  final String? size;

  const CartItemModel({
    required this.id,
    required this.productId,
    this.product,
    required this.quantity,
    this.color,
    this.size,
  });

  double get unitPrice => product?.currentPrice ?? 0.0;
  double get totalPrice => unitPrice * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    ProductModel? productObj;
    String prodId = '';

    if (json['product'] is Map) {
      productObj = ProductModel.fromJson(json['product']);
      prodId = productObj.id;
    } else if (json['product'] != null) {
      prodId = json['product'].toString();
    }

    return CartItemModel(
      id: json['_id'] ?? json['id'] ?? '',
      productId: prodId,
      product: productObj,
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      color: json['color'],
      size: json['size'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'product': productId,
      'quantity': quantity,
      if (color != null) 'color': color,
      if (size != null) 'size': size,
    };
  }

  CartItemModel copyWith({
    String? id,
    String? productId,
    ProductModel? product,
    int? quantity,
    String? color,
    String? size,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      color: color ?? this.color,
      size: size ?? this.size,
    );
  }
}
