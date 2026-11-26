import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/review_model.dart';

/// Repository for handling customer product reviews.
class ReviewRepository {
  /// Fetch reviews for a specific product
  Future<ApiResponse<List<ReviewModel>>> getReviews({
    required String productId,
    int? count,
    int? page,
  }) async {
    final queryParams = <String, dynamic>{
      'product': productId,
    };
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;

    final response = await ApiClient.get(
      ApiConstants.reviews,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<ReviewModel> reviews = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            reviews.add(ReviewModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(reviews, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load reviews.',
      statusCode: response.statusCode,
    );
  }

  /// Create a new review for a product
  Future<ApiResponse<ReviewModel>> createReview({
    required String productId,
    required String comment,
    required double rating,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.review,
      body: {
        'product': productId,
        'comment': comment,
        'rating': rating,
      },
    );

    if (response.isSuccess && response.data != null) {
      Map<String, dynamic> data = {};
      if (response.data is Map<String, dynamic>) {
        data = response.data['data'] is Map<String, dynamic>
            ? response.data['data']
            : response.data;
      }
      return ApiResponse.success(ReviewModel.fromJson(data), statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to submit review.',
      statusCode: response.statusCode,
    );
  }
}
