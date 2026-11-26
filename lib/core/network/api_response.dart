/// Standard wrapper for all API responses across repositories.
class ApiResponse<T> {
  final bool isSuccess;
  final int statusCode;
  final String? message;
  final T? data;

  const ApiResponse({
    required this.isSuccess,
    required this.statusCode,
    this.message,
    this.data,
  });

  factory ApiResponse.success(T? data, {int statusCode = 200, String? message}) {
    return ApiResponse(
      isSuccess: true,
      statusCode: statusCode,
      data: data,
      message: message,
    );
  }

  factory ApiResponse.error({
    required String message,
    int statusCode = 400,
    T? data,
  }) {
    return ApiResponse(
      isSuccess: false,
      statusCode: statusCode,
      message: message,
      data: data,
    );
  }
}
