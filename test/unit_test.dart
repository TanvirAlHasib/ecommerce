import 'package:flutter_test/flutter_test.dart';
import 'package:crafty_bay/data/models/product_model.dart';
import 'package:crafty_bay/data/models/category_model.dart';
import 'package:crafty_bay/data/models/cart_model.dart';
import 'package:crafty_bay/presentation/state_holders/main_nav_controller.dart';

void main() {
  group('CraftyBay Models & Architecture Unit Tests', () {
    test('ProductModel JSON deserialization works properly', () {
      final json = {
        '_id': '101',
        'title': 'Nike Air Zoom',
        'slug': 'nike-air-zoom',
        'current_price': '120.50',
        'regular_price': '150.00',
        'photos': ['https://example.com/shoe.jpg'],
        'colors': ['Red', 'Blue'],
        'sizes': ['M', 'L'],
        'rating': '4.9',
      };

      final product = ProductModel.fromJson(json);
      expect(product.id, '101');
      expect(product.title, 'Nike Air Zoom');
      expect(product.currentPrice, 120.50);
      expect(product.regularPrice, 150.00);
      expect(product.colors.length, 2);
      expect(product.sizes.length, 2);
      expect(product.rating, 4.9);
      expect(product.primaryPhoto, 'https://example.com/shoe.jpg');
    });

    test('CategoryModel JSON deserialization works properly', () {
      final json = {
        '_id': 'cat_1',
        'title': 'Electronics',
        'slug': 'electronics',
      };

      final category = CategoryModel.fromJson(json);
      expect(category.id, 'cat_1');
      expect(category.title, 'Electronics');
      expect(category.slug, 'electronics');
    });

    test('CartItemModel computes total price correctly', () {
      const product = ProductModel(
        id: 'p1',
        title: 'Running Shoe',
        slug: 'running-shoe',
        currentPrice: 80.0,
      );

      const cartItem = CartItemModel(
        id: 'cart_1',
        productId: 'p1',
        product: product,
        quantity: 3,
      );

      expect(cartItem.unitPrice, 80.0);
      expect(cartItem.totalPrice, 240.0);
    });

    test('MainNavController changes tab index properly', () {
      final nav = MainNavController();
      expect(nav.selectedIndex, 0);

      nav.selectCategories();
      expect(nav.selectedIndex, 1);

      nav.selectCart();
      expect(nav.selectedIndex, 2);

      nav.selectWishlist();
      expect(nav.selectedIndex, 3);

      nav.selectHome();
      expect(nav.selectedIndex, 0);
    });
  });
}
