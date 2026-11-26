import 'package:flutter/material.dart';
import '../../data/models/order_model.dart';
import '../../data/repositories/order_repository.dart';

/// State controller managing checkout and order history.
class OrderController extends ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();

  bool _isLoading = false;
  bool _isPlacingOrder = false;
  String? _errorMessage;
  List<OrderModel> _orders = [];

  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;
  String? get errorMessage => _errorMessage;
  List<OrderModel> get orders => _orders;

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _orderRepository.getOrders();
    _isLoading = false;

    if (response.isSuccess && response.data != null) {
      _orders = response.data!;
    }
    notifyListeners();
  }

  Future<bool> placeOrder({
    required String paymentMethod,
    required ShippingAddress shippingAddress,
    String? redirectUrl,
  }) async {
    _isPlacingOrder = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _orderRepository.createOrder(
      paymentMethod: paymentMethod,
      shippingAddress: shippingAddress,
      redirectUrl: redirectUrl,
    );

    _isPlacingOrder = false;

    if (response.isSuccess) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    final response = await _orderRepository.cancelOrder(orderId);
    if (response.isSuccess) {
      await loadOrders();
      return true;
    }
    return false;
  }
}
