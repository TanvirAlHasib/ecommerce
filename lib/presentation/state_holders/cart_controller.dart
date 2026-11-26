import 'package:flutter/material.dart';
import '../../data/models/cart_model.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/cart_repository.dart';

/// State controller managing shopping cart items, quantities, and totals.
class CartController extends ChangeNotifier {
  final CartRepository _cartRepository = CartRepository();

  bool _isLoading = false;
  String? _errorMessage;
  List<CartItemModel> _cartItems = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CartItemModel> get cartItems => _cartItems;

  double get totalPrice {
    double total = 0.0;
    for (var item in _cartItems) {
      total += item.totalPrice;
    }
    return total;
  }

  int get itemCount => _cartItems.length;

  Future<void> loadCartItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _cartRepository.getCartItems();
    _isLoading = false;

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _cartItems = response.data!;
    } else {
      // Demo cart items matching the mockup if server is empty
      if (_cartItems.isEmpty) {
        _cartItems = [
          const CartItemModel(
            id: 'cart_1',
            productId: 'p1',
            product: ProductModel(
              id: 'p1',
              title: 'New Year Special Shoe',
              slug: 'new-year-special-shoe',
              currentPrice: 100.0,
              photos: ['https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg'],
            ),
            quantity: 1,
            color: 'Blue',
            size: 'M',
          ),
          const CartItemModel(
            id: 'cart_2',
            productId: 'p2',
            product: ProductModel(
              id: 'p2',
              title: 'New Year Special Shoe Pro',
              slug: 'new-year-special-shoe-pro',
              currentPrice: 120.0,
              photos: ['https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg'],
            ),
            quantity: 2,
            color: 'Red',
            size: 'L',
          ),
        ];
      }
    }
    notifyListeners();
  }

  Future<void> updateItemQuantity(String cartItemId, int newQuantity) async {
    final index = _cartItems.indexWhere((item) => item.id == cartItemId);
    if (index == -1) return;

    final oldQuantity = _cartItems[index].quantity;
    _cartItems[index] = _cartItems[index].copyWith(quantity: newQuantity);
    notifyListeners();

    final response = await _cartRepository.updateQuantity(
      cartItemId: cartItemId,
      quantity: newQuantity,
    );

    if (!response.isSuccess) {
      // Rollback on failure
      _cartItems[index] = _cartItems[index].copyWith(quantity: oldQuantity);
      notifyListeners();
    }
  }

  Future<bool> deleteCartItem(String cartItemId) async {
    final index = _cartItems.indexWhere((item) => item.id == cartItemId);
    if (index == -1) return false;

    final removedItem = _cartItems[index];
    _cartItems.removeAt(index);
    notifyListeners();

    final response = await _cartRepository.deleteCartItem(cartItemId);
    if (!response.isSuccess) {
      // Rollback on error
      _cartItems.insert(index, removedItem);
      notifyListeners();
      return false;
    }
    return true;
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}
