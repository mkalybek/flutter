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

## Run it (Practice 14)
```
flutter run                                              # defaults: local, jsonplaceholder
flutter run --dart-define=USE_FAKES=true                 # no network: two fake users
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Pre-release checklist (Practice 14)
- [x] applicationId `kz.magzum.users`, reverse-domain, ours: `android/app/build.gradle.kts`
- [x] versionCode / versionName from `flutter.*`, pubspec bumped to `1.0.1+2`
- [x] `.gitignore` covers `*.jks`, `*.keystore`, `android/key.properties`: `git check-ignore`
- [x] Release signed with our upload key, not debug: `apksigner verify --print-certs` (NOTES.md)
- [ ] Keystore backed up off this laptop: TODO (you)
- [x] Host and fakes from `--dart-define`; `fromEnvironment` only in `lib/core/env.dart`: `grep`
- [x] `env/prod.json` used for the release build
- [x] About screen: version, build number, mode, ENV, host, licences: `lib/features/about/about_screen.dart`
- [x] Developer host switch only behind `kDebugMode`: `settings_screen.dart`
- [x] Own adaptive icon + splash incl. Android 12: `assets/icon/`, `dart run flutter_launcher_icons`
- [x] App name "Users" (AndroidManifest + Info.plist); INTERNET in the main manifest
- [x] `--obfuscate --split-debug-info`, symbols archived in `releases/1.0.1+2/`
- [ ] Installed from the file on a real phone over mobile data; `screenshot_about_release.png`: TODO (you)
- [ ] GitHub Release v1.0.1 with the arm64 APK; `screenshot_release_page.png`: TODO (you)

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
