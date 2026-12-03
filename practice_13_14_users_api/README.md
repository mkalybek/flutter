# users_api — Practices 13–14

The users app (JSONPlaceholder) from Practices 11–12, restructured feature-first and tested.

```
lib/main.dart                 composition root: the only HttpUserRepository(...)
lib/core/api/                 ApiClient (http.Client injected, 10 s timeout) + sealed ApiException
lib/features/users/           User, UserRepository (+ Http/Fake), UsersModel, screens, widgets/
lib/features/settings/        SettingsModel(SharedPreferencesAsync), SettingsScreen
test/                         mirrors lib/; test/fakes/ re-exports FakeUserRepository
tool/check_layers.sh          the layer rule: prints nothing when it holds
```

Demo mode with no network: in `lib/main.dart` swap the `HttpUserRepository` line for the commented `FakeUserRepository()` line.

## Quality checklist

```
$ flutter analyze
No issues found! (ran in 1.9s)

$ dart format .
Formatted 21 files (0 changed) in 0.03 seconds.

$ flutter test
+10: All tests passed!

$ tool/check_layers.sh
(no output)
```
