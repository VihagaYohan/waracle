class NetworkException implements Exception {
  final String message;

  const NetworkException([
    this.message = "No internet connection. Please check your network"
  ]);

  @override
  String toString() => message;
}

class ServerException implements Exception {
  final int statusCode;

  const ServerException(this.statusCode);

  @override
  String toString() => "Server error (HTTP $statusCode)";
}