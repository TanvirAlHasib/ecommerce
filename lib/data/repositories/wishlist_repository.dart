import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/wishlist_model.dart';

/// Repository for handling wishlist operations.
class WishlistRepository {
  /// Fetch user's wishlist
  Future<ApiResponse<List<WishlistItemModel>>> getWishlistItems({
    int? count,
    int? page,
  }) async {
    final queryParams = <String, dynamic>{};
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;

    final response = await ApiClient.get(
      ApiConstants.wishlist,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<WishlistItemModel> items = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            items.add(WishlistItemModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(items, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load wishlist.',
      statusCode: response.statusCode,
    );
  }

  /// Add product to wishlist
  Future<ApiResponse<WishlistItemModel>> addToWishlist(String productId) async {
    final response = await ApiClient.post(
      ApiConstants.wishlist,
      body: {'product': productId},
    );

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(WishlistItemModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to add to wishlist.',
      statusCode: response.statusCode,
    );
  }

  /// Remove item from wishlist
  Future<ApiResponse<bool>> deleteWishlistItem(String wishlistItemId) async {
    final response = await ApiClient.delete(ApiConstants.wishlistItemById(wishlistItemId));

    if (response.isSuccess) {
      return ApiResponse.success(true, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to remove from wishlist.',
      statusCode: response.statusCode,
    );
  }
}
