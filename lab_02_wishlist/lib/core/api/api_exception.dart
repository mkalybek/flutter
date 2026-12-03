/// Every way a request can fail. Sealed: a `switch` over it must name every
/// subclass, so adding one breaks the build until every screen handles it.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// SocketException or TimeoutException: the request never got an answer.
final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Unauthorized');
}

final class NotFoundException extends ApiException {
  const NotFoundException(super.message);
}

/// Any other 4xx; [message] is the server's own message when it sent one.
final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode, super.message);
  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error');
  final int statusCode;
}

/// The answer arrived but broke the contract: not JSON, wrong type, wrong status.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
