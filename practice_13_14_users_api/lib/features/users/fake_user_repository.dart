import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

/// Deterministic, offline. Used by the tests and by the demo mode in main.dart.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static const users = [
    User(
      id: 1,
      name: 'Leanne Graham',
      username: 'Bret',
      email: 'Sincere@april.biz',
      address: Address(
        street: 'Kulas Light',
        city: 'Gwenborough',
        geo: Geo(lat: -37.3159, lng: 81.1496),
      ),
    ),
    User(
      id: 2,
      name: 'Ervin Howell',
      username: 'Antonette',
      email: 'Shanna@melissa.tv',
      address: Address(
        street: 'Victor Plains',
        city: 'Wisokyburgh',
        geo: Geo(lat: -43.9509, lng: -34.4618),
      ),
    ),
  ];

  Future<void> _wait() async {
    // No timer when there is no delay, so widget tests leave nothing pending.
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<User>> getAll() async {
    await _wait();
    return users;
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw NotFoundException('/users/$id'),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return draft;
  }
}
