/// Shipping address for order fulfillment.
class ShippingAddress {
  final String fullName;
  final String address;
  final String city;
  final String postalCode;
  final String phone;

  const ShippingAddress({
    required this.fullName,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.phone,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      postalCode: json['postal_code'] ?? json['postalCode'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'address': address,
      'city': city,
      'postal_code': postalCode,
      'phone': phone,
    };
  }
}

/// Order entity representing completed or in-progress purchase.
class OrderModel {
  final String id;
  final String paymentMethod;
  final ShippingAddress shippingAddress;
  final String status;
  final double totalAmount;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.paymentMethod,
    required this.shippingAddress,
    this.status = 'pending',
    this.totalAmount = 0.0,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id'] ?? json['id'] ?? '',
      paymentMethod: json['payment_method'] ?? 'cod',
      shippingAddress: json['shipping_address'] is Map
          ? ShippingAddress.fromJson(json['shipping_address'])
          : const ShippingAddress(fullName: '', address: '', city: '', postalCode: '', phone: ''),
      status: json['status'] ?? 'pending',
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? json['amount']?.toString() ?? '0') ?? 0.0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'payment_method': paymentMethod,
      'shipping_address': shippingAddress.toJson(),
      'status': status,
      'total_amount': totalAmount,
    };
  }
}
