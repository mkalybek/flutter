/// Every way a request can fail. Sealed, so a `switch` over it must name
/// every subclass and the compiler tells us when a new one appears.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Unauthorized');
}

final class NotFoundException extends ApiException {
  const NotFoundException(super.message);
}

final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode) : super('Request rejected');
  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error');
  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
