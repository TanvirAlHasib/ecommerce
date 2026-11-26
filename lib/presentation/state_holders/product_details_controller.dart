import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/product_repository.dart';

/// State controller for Product Details screen, variant options, and Add to Cart action.
class ProductDetailsController extends ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();
  final CartRepository _cartRepository = CartRepository();

  bool _isLoading = false;
  bool _isAddingToCart = false;
  String? _errorMessage;

  ProductModel? _product;
  String _selectedColor = '';
  String _selectedSize = '';
  int _quantity = 1;

  bool get isLoading => _isLoading;
  bool get isAddingToCart => _isAddingToCart;
  String? get errorMessage => _errorMessage;
  ProductModel? get product => _product;
  String get selectedColor => _selectedColor;
  String get selectedSize => _selectedSize;
  int get quantity => _quantity;

  void initializeProduct(ProductModel product) {
    _product = product;
    _selectedColor = product.colors.isNotEmpty ? product.colors.first : 'Blue';
    _selectedSize = product.sizes.isNotEmpty ? product.sizes.first : 'M';
    _quantity = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadProductDetails(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _productRepository.getProductById(productId);
    _isLoading = false;

    if (response.isSuccess && response.data != null) {
      initializeProduct(response.data!);
    } else {
      _errorMessage = response.message ?? 'Failed to load product details.';
      notifyListeners();
    }
  }

  void setColor(String color) {
    _selectedColor = color;
    notifyListeners();
  }

  void setSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void setQuantity(int qty) {
    if (qty >= 1) {
      _quantity = qty;
      notifyListeners();
    }
  }

  /// Add the current variant and quantity to Cart
  Future<bool> addToCart() async {
    if (_product == null) return false;

    _isAddingToCart = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _cartRepository.addToCart(
      productId: _product!.id,
      quantity: _quantity,
      color: _selectedColor,
      size: _selectedSize,
    );

    _isAddingToCart = false;
    notifyListeners();

    if (response.isSuccess) {
      return true;
    } else {
      _errorMessage = response.message;
      return false;
    }
  }
}
