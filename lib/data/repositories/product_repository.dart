import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/product_model.dart';

/// Repository for handling product catalog, filtering, and single-item retrieval.
class ProductRepository {
  /// Fetch products with optional filters (brand, category, tag, pagination)
  Future<ApiResponse<List<ProductModel>>> getProducts({
    int? count,
    int? page,
    String? brand,
    String? category,
    String? tag,
  }) async {
    final queryParams = <String, dynamic>{};
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (tag != null && tag.isNotEmpty) queryParams['tag'] = tag;

    final response = await ApiClient.get(
      ApiConstants.products,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<ProductModel> products = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            products.add(ProductModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(products, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load products.',
      statusCode: response.statusCode,
    );
  }

  /// Get product by ID
  Future<ApiResponse<ProductModel>> getProductById(String id) async {
    final response = await ApiClient.get(ApiConstants.productById(id));

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(ProductModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Product not found.',
      statusCode: response.statusCode,
    );
  }

  /// Get product by slug
  Future<ApiResponse<ProductModel>> getProductBySlug(String slug) async {
    final response = await ApiClient.get(ApiConstants.productBySlug(slug));

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(ProductModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Product not found.',
      statusCode: response.statusCode,
    );
  }
}
