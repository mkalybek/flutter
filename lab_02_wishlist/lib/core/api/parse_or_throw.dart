import 'package:wishlist/core/api/api_exception.dart';

/// R15: a fromJson that fails (#0 in the trace) is the server breaking the
/// contract. Repositories wrap parsing in this so the screen gets a
/// [BadResponseException] naming the resource, not a crash.
T parseOrThrow<T>(String resource, T Function() parse) {
  try {
    return parse();
  } on TypeError catch (e) {
    throw BadResponseException('$resource: $e');
  } on FormatException catch (e) {
    throw BadResponseException('$resource: ${e.message}');
  } on ArgumentError catch (e) {
    throw BadResponseException('$resource: ${e.message}');
  }
}
