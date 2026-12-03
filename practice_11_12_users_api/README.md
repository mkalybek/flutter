# users_api

Practices 11–14: users from JSONPlaceholder (sealed errors, POST form), settings, a secure token, an offline cache, a profile photo,
links (Practice 12), then a feature-first tree, repository interfaces with an Http and a Fake implementation, and tests (Practice 13),
then a signed, obfuscated release with its own icon, splash and environments (Practice 14).
Assignment notes, the package verdicts and the annotated trace are in `NOTES.md`.

```
flutter test                # offline, about a second
tool/check_layers.sh        # prints nothing while the layers hold
```

## Run it (Practice 14)
Run on the Android emulator (`../tools/emulator.command`): the cache and the photo need a real file system, not Chrome.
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
- [x] `env/prod.json` used for the release build: About says `prod`
- [x] About screen: version, build number, mode, ENV, host, licences: `screenshot_about_release.png`
- [x] Developer host switch only behind `kDebugMode`: absent from the release build's Settings
- [x] Own adaptive icon + splash incl. Android 12: `assets/icon/`, `dart run flutter_launcher_icons`
- [x] App name "Users" (AndroidManifest + Info.plist); INTERNET in the main manifest: the release loads the list
- [x] `--obfuscate --split-debug-info`, symbols archived in `releases/1.0.1+2/`
- [ ] Installed from the file on a real phone over mobile data; `screenshot_about_release.png` from the phone: TODO (you)
- [ ] GitHub Release v1.0.1 with the arm64 APK; `screenshot_release_page.png`: TODO (you)

## Quality checklist

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 37 files (0 changed).

$ flutter test
+10: All tests passed!

$ tool/check_layers.sh
(nothing)
```
