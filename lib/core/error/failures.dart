/// An error the UI can show. It is safe to print [message] to the user.
abstract class Failure implements Exception {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// The server answered with an error.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// The app could not reach the server.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// The input is not valid. No API call is made.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// The saved login is not valid or is missing.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.statusCode});
}
