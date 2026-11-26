import '../../app/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../models/order_model.dart';

/// Repository for handling checkout and order management.
class OrderRepository {
  /// Fetch list of orders
  Future<ApiResponse<List<OrderModel>>> getOrders({
    int? count,
    int? page,
  }) async {
    final queryParams = <String, dynamic>{};
    if (count != null) queryParams['count'] = count;
    if (page != null) queryParams['page'] = page;

    final response = await ApiClient.get(
      ApiConstants.orders,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final List<OrderModel> orders = [];
      dynamic listData = response.data;

      if (response.data is Map && response.data['data'] != null) {
        listData = response.data['data'];
      }

      if (listData is List) {
        for (var item in listData) {
          if (item is Map<String, dynamic>) {
            orders.add(OrderModel.fromJson(item));
          }
        }
      }

      return ApiResponse.success(orders, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to load orders.',
      statusCode: response.statusCode,
    );
  }

  /// Create a new order
  Future<ApiResponse<dynamic>> createOrder({
    required String paymentMethod,
    required ShippingAddress shippingAddress,
    String? redirectUrl,
  }) async {
    final response = await ApiClient.post(
      ApiConstants.order,
      body: {
        'payment_method': paymentMethod,
        'shipping_address': shippingAddress.toJson(),
        if (redirectUrl != null) 'redirect_url': redirectUrl,
      },
    );

    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to place order.',
      statusCode: response.statusCode,
    );
  }

  /// Cancel an existing order
  Future<ApiResponse<bool>> cancelOrder(String orderId) async {
    final response = await ApiClient.patch(ApiConstants.cancelOrder(orderId));

    if (response.isSuccess) {
      return ApiResponse.success(true, statusCode: response.statusCode);
    }

    return ApiResponse.error(
      message: response.message ?? 'Failed to cancel order.',
      statusCode: response.statusCode,
    );
  }
}
