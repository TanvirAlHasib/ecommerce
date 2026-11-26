import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/category_model.dart';

/// Repository for handling category operations.
class CategoryRepository {
  /// Fetch list of categories
  Future<ApiResponse<List<CategoryModel>>> getCategories({
    int? count,
    int? page,
  }) async {
    final queryParams = <String, dynamic>{};
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;

    final response = await ApiClient.get(
      ApiConstants.categories,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<CategoryModel> categories = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            categories.add(CategoryModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(categories, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load categories.',
      statusCode: response.statusCode,
    );
  }

  /// Read category details by ID
  Future<ApiResponse<CategoryModel>> getCategoryById(String categoryId) async {
    final response = await ApiClient.get(ApiConstants.categoryById(categoryId));

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(CategoryModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Category not found.',
      statusCode: response.statusCode,
    );
  }
}
