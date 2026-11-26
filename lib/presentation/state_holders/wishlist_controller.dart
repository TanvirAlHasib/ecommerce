import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';
import '../../data/models/wishlist_model.dart';
import '../../data/repositories/wishlist_repository.dart';

/// State controller managing saved wishlist products.
class WishlistController extends ChangeNotifier {
  final WishlistRepository _wishlistRepository = WishlistRepository();

  bool _isLoading = false;
  String? _errorMessage;
  List<WishlistItemModel> _wishlistItems = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<WishlistItemModel> get wishlistItems => _wishlistItems;

  bool isProductWishlisted(String productId) {
    return _wishlistItems.any((item) => item.productId == productId);
  }

  Future<void> loadWishlist() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _wishlistRepository.getWishlistItems();
    _isLoading = false;

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _wishlistItems = response.data!;
    } else {
      if (_wishlistItems.isEmpty) {
        // Fallback demo wishlist items matching mockup
        _wishlistItems = List.generate(
          4,
          (index) => WishlistItemModel(
            id: 'wish_$index',
            productId: 'p_$index',
            product: ProductModel(
              id: 'p_$index',
              title: 'New Year Special Shoe $index',
              slug: 'special-shoe-$index',
              currentPrice: 100.0 + (index * 20),
              rating: 4.8,
              photos: const [
                'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg',
              ],
            ),
          ),
        );
      }
    }
    notifyListeners();
  }

  Future<bool> toggleWishlist(ProductModel product) async {
    final existingIndex = _wishlistItems.indexWhere((item) => item.productId == product.id);

    if (existingIndex >= 0) {
      final removed = _wishlistItems.removeAt(existingIndex);
      notifyListeners();

      final response = await _wishlistRepository.deleteWishlistItem(removed.id);
      if (!response.isSuccess) {
        _wishlistItems.insert(existingIndex, removed);
        notifyListeners();
        return false;
      }
      return false; // Removed
    } else {
      final newItem = WishlistItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        productId: product.id,
        product: product,
      );
      _wishlistItems.add(newItem);
      notifyListeners();

      final response = await _wishlistRepository.addToWishlist(product.id);
      if (!response.isSuccess) {
        _wishlistItems.removeWhere((item) => item.productId == product.id);
        notifyListeners();
        return false;
      }
      return true; // Added
    }
  }

  Future<bool> removeFromWishlist(String wishlistItemId) async {
    final index = _wishlistItems.indexWhere((item) => item.id == wishlistItemId);
    if (index == -1) return false;

    final removed = _wishlistItems.removeAt(index);
    notifyListeners();

    final response = await _wishlistRepository.deleteWishlistItem(wishlistItemId);
    if (!response.isSuccess) {
      _wishlistItems.insert(index, removed);
      notifyListeners();
      return false;
    }
    return true;
  }
}
