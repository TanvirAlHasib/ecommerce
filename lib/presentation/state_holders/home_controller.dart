import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/slider_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/slider_repository.dart';

/// State holder for loading and caching Home screen content.
class HomeController extends ChangeNotifier {
  final SliderRepository _sliderRepository = SliderRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final ProductRepository _productRepository = ProductRepository();

  bool _isLoading = false;
  String? _errorMessage;

  List<SliderModel> _sliders = [];
  List<CategoryModel> _categories = [];
  List<ProductModel> _popularProducts = [];
  List<ProductModel> _specialProducts = [];
  List<ProductModel> _newProducts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SliderModel> get sliders => _sliders;
  List<CategoryModel> get categories => _categories;
  List<ProductModel> get popularProducts => _popularProducts;
  List<ProductModel> get specialProducts => _specialProducts;
  List<ProductModel> get newProducts => _newProducts;

  Future<void> loadHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        _loadSliders(),
        _loadCategories(),
        _loadPopularProducts(),
        _loadSpecialProducts(),
        _loadNewProducts(),
      ]);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadSliders() async {
    final response = await _sliderRepository.getSliders();
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _sliders = response.data!;
    } else {
      // Default fallback promotional banners
      _sliders = [
        const SliderModel(
          id: '1',
          photoUrl: 'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg',
          description: 'Happy New Year Special Deal Save 30%',
        ),
        const SliderModel(
          id: '2',
          photoUrl: 'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg',
          description: 'Winter Mega Clearance Sale Up to 50% Off',
        ),
      ];
    }
  }

  Future<void> _loadCategories() async {
    final response = await _categoryRepository.getCategories(count: 8);
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _categories = response.data!;
    } else {
      // Default fallback categories matching design
      _categories = const [
        CategoryModel(id: 'c1', title: 'Electronics', slug: 'electronics', icon: 'https://cdn.ostad.app/public/upload/2023-06-22T06-40-41.054Z-code-box-line.png'),
        CategoryModel(id: 'c2', title: 'Food', slug: 'food', icon: 'https://cdn.ostad.app/public/upload/2023-06-22T06-40-41.054Z-code-box-line.png'),
        CategoryModel(id: 'c3', title: 'Fashion', slug: 'fashion', icon: 'https://cdn.ostad.app/public/upload/2023-06-22T06-40-41.054Z-code-box-line.png'),
        CategoryModel(id: 'c4', title: 'Furniture', slug: 'furniture', icon: 'https://cdn.ostad.app/public/upload/2023-06-22T06-40-41.054Z-code-box-line.png'),
      ];
    }
  }

  Future<void> _loadPopularProducts() async {
    final response = await _productRepository.getProducts(tag: 'popular', count: 6);
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _popularProducts = response.data!;
    } else {
      final allResponse = await _productRepository.getProducts(count: 6);
      if (allResponse.isSuccess && allResponse.data != null && allResponse.data!.isNotEmpty) {
        _popularProducts = allResponse.data!;
      } else {
        _popularProducts = _generateDefaultProducts('Popular');
      }
    }
  }

  Future<void> _loadSpecialProducts() async {
    final response = await _productRepository.getProducts(tag: 'special', count: 6);
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _specialProducts = response.data!;
    } else {
      _specialProducts = _generateDefaultProducts('Special');
    }
  }

  Future<void> _loadNewProducts() async {
    final response = await _productRepository.getProducts(tag: 'new', count: 6);
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _newProducts = response.data!;
    } else {
      _newProducts = _generateDefaultProducts('New');
    }
  }

  List<ProductModel> _generateDefaultProducts(String tag) {
    return List.generate(
      4,
      (index) => ProductModel(
        id: 'prod_${tag}_$index',
        title: 'New Year Special Shoe $index',
        slug: 'special-shoe-$index',
        currentPrice: 100.0 + (index * 20),
        regularPrice: 150.0 + (index * 20),
        rating: 4.8,
        description:
            'A premium athletic and lifestyle sneaker crafted with breathable mesh, responsive cushioning, and ergonomic support for all-day comfort.',
        photos: const [
          'https://cdn.ostad.app/course/cover/2024-12-18T15-22-42.948Z-Flutter-Thumbnail.jpg',
        ],
        colors: const ['Red', 'Green', 'Blue', 'Black'],
        sizes: const ['X', 'M', 'L', 'XL'],
      ),
    );
  }
}
