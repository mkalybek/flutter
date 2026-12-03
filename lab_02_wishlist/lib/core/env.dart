/// The only file that calls fromEnvironment (R41). Values are baked in at
/// build time with --dart-define / --dart-define-from-file.
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// Public read-only catalogue + login (dummyjson.com).
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// Your CRUD backend, e.g. a MockAPI project: `<id>.mockapi.io`
  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: 'example.mockapi.io',
  );
  static const collectionPrefix = String.fromEnvironment(
    'COLLECTION_PREFIX',
    defaultValue: '/api/v1',
  );
}
