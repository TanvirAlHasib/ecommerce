/// Centralized API URLs and Endpoints based on the backend specification.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://ecom-rs8e.onrender.com/api';

  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String signup = '$baseUrl/auth/signup';
  static const String verifyOtp = '$baseUrl/auth/verify-otp';
  static const String resendOtp = '$baseUrl/auth/resend-otp';
  static const String profile = '$baseUrl/auth/profile';

  // Category endpoints
  static const String categories = '$baseUrl/categories';
  static String categoryById(String id) => '$baseUrl/categories/$id';

  // Brand endpoints
  static const String brands = '$baseUrl/brands';
  static String brandById(String id) => '$baseUrl/brands/$id';

  // Product endpoints
  static const String products = '$baseUrl/products';
  static String productBySlug(String slug) => '$baseUrl/products/$slug';
  static String productById(String id) => '$baseUrl/products/id/$id';

  // Slider / Banner endpoints
  static const String slides = '$baseUrl/slides';

  // Review endpoints
  static const String review = '$baseUrl/review';
  static const String reviews = '$baseUrl/reviews';
  static String reviewById(String id) => '$baseUrl/reviews/$id';

  // Cart endpoints
  static const String cart = '$baseUrl/cart';
  static String cartItemById(String id) => '$baseUrl/cart/$id';

  // Wishlist endpoints
  static const String wishlist = '$baseUrl/wishlist';
  static String wishlistItemById(String id) => '$baseUrl/wishlist/$id';

  // Order endpoints
  static const String order = '$baseUrl/order';
  static const String orders = '$baseUrl/orders';
  static String orderById(String id) => '$baseUrl/orders/$id';
  static String cancelOrder(String id) => '$baseUrl/orders/$id/cancel';
}
