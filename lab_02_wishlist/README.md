# Wishlist: a Flutter REST client

A shopping planner. Browse a public product catalogue, then keep your own wishlist (quantity, priority, buy-by date, notes) on a CRUD backend.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed (the defence mode)
flutter run --dart-define-from-file=env/local.json
flutter run --dart-define-from-file=env/prod.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```
Test login: `emilys` / `emilyspass` (dummyjson). With fakes, any password works except `wrong`.
Before using the real collection, put your MockAPI host into `env/*.json` → `COLLECTION_HOST` (see TEAM.md).
Release APK (arm64): see **Releases** → v1.0.1. It installs on any Android phone.

## Architecture (five lines)
- `features/<name>/`: screen, ChangeNotifier, repository (+ Fake), models, per feature (catalogue, wishlist, auth, settings, about)
- `core/api/`: ApiClient: Uri.https, 10 s timeout, Bearer token from SecureStore, sealed ApiException, `parseOrThrow`
- repositories behind interfaces; `main.dart` is the only composition root; fakes for tests and `USE_FAKES`
- storage: shared_preferences (settings), flutter_secure_storage (token), JSON file cache in documents (catalogue)
- `flutter test`: **32 tests**: models, error mapping, model rules, validators, one widget test per list

## Team
| Area | Owner | Reviewer |
|---|---|---|
| catalogue, core/api, settings, release | [A] | [B] |
| wishlist, auth, core/storage, core/app | [B] | [A] |

Full table, workflow and backend: [TEAM.md](TEAM.md). Changes: [CHANGELOG.md](CHANGELOG.md). Packages: [docs/packages.md](docs/packages.md). Trace: [docs/trace.md](docs/trace.md).

## Decisions
1. The catalogue is dummyjson, because REST Countries v3 is deprecated; it also gives a real login with a JWT and a real 400 for a wrong password. ([A])
2. `ApiClient` is the only class that imports `package:http` besides the repositories and `main.dart`; `tool/check_layers.sh` proves it. ([A])
3. `ApiException` is sealed with six subclasses, so a new one (say, 429) does not compile until `ErrorView.messageFor` handles it. ([A])
4. A failed cast in `fromJson` is caught in the repository by `parseOrThrow` and becomes `BadResponseException` naming the resource, because #0 is where it breaks but the repository is where it can be reported. ([A])
5. The offline cache belongs to the catalogue repository; the model only reads `stale` and the screen shows the banner only then. ([A])
6. Search runs on Done, not per keystroke, and a generation counter drops answers to older searches. ([A])
7. Every repository takes its `ApiClient` and every model takes its repository through the constructor, so tests swap in fakes and `MockClient`. ([B])
8. The wishlist shows the server's answer: `save` replaces our item with the returned one, and `delete` removes the row only after the server agreed. ([B])
9. "A product cannot be added twice" is a model rule with its own exception and test, not only a disabled button. ([B])
10. The token is written by `AuthModel` to secure storage and read only by `ApiClient`; nothing logs headers. ([B])
11. `WishCountBadge` uses `select` so the badge rebuilds only when the count changes. ([B])
12. The first route depends on the stored token, and `onGenerateInitialRoutes` keeps `/login` from pushing `/` underneath. ([B])

## Quality (R37)
```
$ flutter analyze
No issues found! (ran in 2.2s)

$ dart format .
Formatted 63 files (0 changed) in 0.04 seconds.

$ flutter test
+32: All tests passed!

$ tool/check_layers.sh
(no output)
```

## Pre-release checklist (R44)
- [x] applicationId `kz.magzum.wishlist`: `android/app/build.gradle.kts`
- [x] versionCode / versionName from `flutter.*`; pubspec bumped to `1.0.1+2`
- [x] `*.jks`, `*.keystore`, `android/key.properties` gitignored and never in history: `git log --all --diff-filter=A --name-only`
- [x] Release signed with our upload key: `docs/signing.md`
- [ ] Keystore backed up off the laptop: TODO
- [x] `fromEnvironment` only in `lib/core/env.dart`; `env/prod.json` used for release
- [x] About: version, build, mode, ENV, hosts, licences: `lib/features/about/about_screen.dart`
- [x] Own adaptive icon + splash (Android 12): `assets/icon/`
- [x] App name "Wishlist"; INTERNET + CAMERA only; iOS usage strings: `AndroidManifest.xml`, `Info.plist`
- [x] `--obfuscate --split-debug-info`, symbols archived in `releases/1.0.1+2/` (outside git)
- [x] `flutter analyze` 0, `dart format` clean, 32 tests green, layer grep empty: above
- [ ] Installed from the file on a real phone over mobile data: TODO
- [ ] GitHub Releases v1.0.0 and v1.0.1 with the arm64 APK: TODO
- [ ] Postman screenshots of both APIs in `docs/`: TODO
