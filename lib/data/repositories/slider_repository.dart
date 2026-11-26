import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/slider_model.dart';

/// Repository for handling home screen promotional sliders/banners.
class SliderRepository {
  /// Fetch list of sliders
  Future<ApiResponse<List<SliderModel>>> getSliders() async {
    final response = await ApiClient.get(ApiConstants.slides);

    if (response.isSuccess && response.data != null) {
      final List<SliderModel> sliders = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            sliders.add(SliderModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(sliders, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load sliders.',
      statusCode: response.statusCode,
    );
  }
}
