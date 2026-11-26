import 'package:flutter/material.dart';
import '../data/models/category_model.dart';
import '../data/models/product_model.dart';
import '../presentation/screens/auth/complete_profile_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/verify_otp_screen.dart';
import '../presentation/screens/cart/cart_screen.dart';
import '../presentation/screens/category/category_list_screen.dart';
import '../presentation/screens/checkout/checkout_screen.dart';
import '../presentation/screens/main/main_nav_screen.dart';
import '../presentation/screens/product/product_details_screen.dart';
import '../presentation/screens/product/product_list_by_category_screen.dart';
import '../presentation/screens/review/create_review_screen.dart';
import '../presentation/screens/review/review_list_screen.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/wishlist/wishlist_screen.dart';

/// Centralized route names and route generator.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String mainNav = '/main-nav';
  static const String login = '/login';
  static const String verifyOtp = '/verify-otp';
  static const String completeProfile = '/complete-profile';
  static const String categories = '/categories';
  static const String productListByCategory = '/product-list-by-category';
  static const String productDetails = '/product-details';
  static const String reviews = '/reviews';
  static const String createReview = '/create-review';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String checkout = '/checkout';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case mainNav:
        return MaterialPageRoute(builder: (_) => const MainNavScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case verifyOtp:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(builder: (_) => VerifyOtpScreen(email: email));

      case completeProfile:
        return MaterialPageRoute(builder: (_) => const CompleteProfileScreen());

      case categories:
        return MaterialPageRoute(builder: (_) => const CategoryListScreen());

      case productListByCategory:
        final category = settings.arguments as CategoryModel;
        return MaterialPageRoute(builder: (_) => ProductListByCategoryScreen(category: category));

      case productDetails:
        final product = settings.arguments as ProductModel;
        return MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product));

      case reviews:
        final product = settings.arguments as ProductModel;
        return MaterialPageRoute(builder: (_) => ReviewListScreen(product: product));

      case createReview:
        final product = settings.arguments as ProductModel;
        return MaterialPageRoute(builder: (_) => CreateReviewScreen(product: product));

      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());

      case wishlist:
        return MaterialPageRoute(builder: (_) => const WishlistScreen());

      case checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
