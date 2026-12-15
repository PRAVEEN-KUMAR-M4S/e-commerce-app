/// Thrown by the data layer only. The repository turns it into a Failure.
class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

/// The request did not reach the server.
class NetworkException implements Exception {
  const NetworkException([
    this.message = 'Cannot reach the server. Check the URL and your Wi-Fi.',
  ]);

  final String message;
}
