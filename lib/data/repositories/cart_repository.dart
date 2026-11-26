import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/cart_model.dart';

/// Repository for handling cart items and order preparation.
class CartRepository {
  /// Fetch user's cart list
  Future<ApiResponse<List<CartItemModel>>> getCartItems({
    int? count,
    int? page,
  }) async {
    final queryParams = <String, dynamic>{};
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;

    final response = await ApiClient.get(
      ApiConstants.cart,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<CartItemModel> items = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            items.add(CartItemModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(items, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load cart items.',
      statusCode: response.statusCode,
    );
  }

  /// Add product to cart
  Future<ApiResponse<CartItemModel>> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.cart,
      body: {
        'product': productId,
        'quantity': quantity,
        if (color != null) 'color': color,
        if (size != null) 'size': size,
      },
    );

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(CartItemModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to add item to cart.',
      statusCode: response.statusCode,
    );
  }

  /// Update cart item quantity
  Future<ApiResponse<bool>> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final response = await ApiClient.patch(
      ApiConstants.cartItemById(cartItemId),
      body: {'quantity': quantity},
    );

    if (response.isSuccess) {
      return ApiResponse.success(true, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to update quantity.',
      statusCode: response.statusCode,
    );
  }

  /// Delete item from cart
  Future<ApiResponse<bool>> deleteCartItem(String cartItemId) async {
    final response = await ApiClient.delete(ApiConstants.cartItemById(cartItemId));

    if (response.isSuccess) {
      return ApiResponse.success(true, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to delete item from cart.',
      statusCode: response.statusCode,
    );
  }
}
