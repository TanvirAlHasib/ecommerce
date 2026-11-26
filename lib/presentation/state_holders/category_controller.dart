import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/product_repository.dart';

/// State controller for category browsing and category product lists.
class CategoryController extends ChangeNotifier {
  final CategoryRepository _categoryRepository = CategoryRepository();
  final ProductRepository _productRepository = ProductRepository();

  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> _categories = [];
  List<ProductModel> _categoryProducts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CategoryModel> get categories => _categories;
  List<ProductModel> get categoryProducts => _categoryProducts;

  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _categoryRepository.getCategories();
    _isLoading = false;

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _categories = response.data!;
    } else {
      _categories = const [
        CategoryModel(id: 'c1', title: 'Electronics', slug: 'electronics'),
        CategoryModel(id: 'c2', title: 'Food', slug: 'food'),
        CategoryModel(id: 'c3', title: 'Fashion', slug: 'fashion'),
        CategoryModel(id: 'c4', title: 'Furniture', slug: 'furniture'),
        CategoryModel(id: 'c5', title: 'Shoes', slug: 'shoes'),
        CategoryModel(id: 'c6', title: 'Beauty', slug: 'beauty'),
        CategoryModel(id: 'c7', title: 'Sports', slug: 'sports'),
        CategoryModel(id: 'c8', title: 'Jewelry', slug: 'jewelry'),
      ];
    }
    notifyListeners();
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _productRepository.getProducts(category: categoryId);
    _isLoading = false;

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _categoryProducts = response.data!;
    } else {
      // Fallback preview products for this category
      _categoryProducts = List.generate(
        6,
        (index) => ProductModel(
          id: 'cat_prod_${categoryId}_$index',
          title: 'Premium Category Item $index',
          slug: 'category-item-$index',
          currentPrice: 120.0 + (index * 15),
          rating: 4.7,
          description: 'High quality product designed for modern everyday use.',
          photos: const [
            'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg',
          ],
          colors: const ['Red', 'Green', 'Blue', 'Black'],
          sizes: const ['X', 'M', 'L', 'XL'],
        ),
      );
    }
    notifyListeners();
  }
}
