/// Custom exception hierarchy for network and parsing errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException([super.message = 'Unable to connect to server. Please check your internet connection.']);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([String message = 'Session expired or invalid credentials.'])
      : super(message, 401);
}

class ServerException extends ApiException {
  const ServerException([String message = 'Server error occurred. Please try again later.'])
      : super(message, 500);
}
