# Flutter course labs (Mobile Development, KBTU)

The `labs/*.docx` files are the assignments, and they are the source of truth. Read one as text with
`textutil -convert txt -output /tmp/x.txt "labs/<file>.docx"`. Each lab folder is a **separate project with its own
git repo**, because each is submitted as its own GitHub repo. No remotes are set, so the student pushes them.

## Environment (macOS arm64)

| Tool | State |
|---|---|
| Flutter 3.47.7 / Dart 3.13.5 | `brew install --cask flutter` → `/opt/homebrew/share/flutter`, `flutter`/`dart` on PATH |
| Web (Chrome) | ✓ works. Quickest way to run: `flutter run -d chrome` |
| Android SDK | ✓ `~/Library/Android/sdk`: API 36, build-tools 36, emulator, AVD `flutter_pixel` (`flutter emulators --launch flutter_pixel`), licenses accepted. `flutter build apk --debug` verified. cmdline-tools is a **copy** (not a symlink) of the brew `android-commandlinetools` cask, because a symlink makes sdkmanager/avdmanager resolve the SDK root to the brew path |
| Xcode / CocoaPods | **not installed**: install Xcode from the App Store, then run `tools/setup_needs_sudo.sh` |

`tools/emulator.command [project]` boots `flutter_pixel` (and runs the project). `tools/setup_needs_sudo.sh` holds every step that needs a password or a GUI. The user runs it, not the agent.

## Projects

| Folder | Lab | Kind | Status |
|---|---|---|---|
| `practice_02_library_catalogue/` | Practice 2: Dart domain modeling | pure Dart (`dart run lib/week02/main.dart`) | done |
| `practice_03_profile_screen/` | Practice 3: own StatelessWidgets, asset image + font | Flutter (`profile_screen`) | done, but the photo is a placeholder |
| `practice_04_reactive_screen/` | Practice 4: StatefulWidget, setState, Timer, mounted | Flutter (`reactive_screen`) | done |
| `practice_05_never_overflows/` | Practice 5: constraints, Expanded, ListView.separated, Stack badge, dark theme | Flutter (`never_overflows`) | done |
| `practice_06_screens_lead/` | Practice 6: push/pop, return value, named routes, PopScope | Flutter (`screens_lead`) | done |
| `lab_01_game_nights/` | Lab 1: "Your App", R1–R41, defended live | Flutter (`game_nights`) | done, 19 commits. Its README has the Decisions section, the R# → file map and a defence-pool cheat-sheet |
| `practice_11_12_users_api/` | Practices 11 (real server, sealed errors, POST form) + 12 (prefs, secure token, offline cache, photo + permissions, links) + 13 redone on top (one move per commit, interface + Http/Fake repos, 10 tests, real emulator trace) + 14 (Env, signing, icon/splash, release `releases/1.0.1+2`, gitignored) | Flutter (`users_api`, `kz.magzum.users`), JSONPlaceholder | done; tags `practice-11`, `practice-12`, `practice-13-full`, `practice-14-full` (`practice-13`/`-14` are taken by the stand-in below). Run on the emulator: path_provider/dart:io don't work in Chrome |
| `practice_13_14_users_api/` | Practices 13 (feature-first, fakes, tests) + 14 (env, signing, icon, release) | Flutter (`users_api`), JSONPlaceholder | **superseded** by `practice_11_12_users_api` for both practices; tags `practice-13`, `practice-14`. Its first commit is a minimal flat stand-in written before P11–12 existed (no P12 cache/auth/profile); the full P11–12 app is the separate folder above |
| `lab_02_wishlist/` | Lab 2: REST API client, R1–R45, pair work | Flutter (`wishlist`), dummyjson + MockAPI | done; tags `lab2-v1.0.0`, `lab2-v1.0.1`; 32 tests |
| `practice_15_interview_day/` | Practice 15: INTERVIEW.md, NOTES.md, `warmups/` (3 warm-ups, `flutter run -t lib/warmupN/main.dart`) | docs + Flutter | drafts; the human parts are TODOs in NOTES.md |

Every project passes `flutter analyze` (or `dart analyze`) with "No issues found!", and `dart format .` leaves no diff.
The screenshots each lab asks for are committed in the project root (Lab 1 keeps them in `screenshots/`).

## Rules the labs enforce (keep them when editing)

- **No packages** beyond the SDK and `flutter_lints`/`lints` (Practices 2–6, Lab 1; from Practice 13 on, the labs require packages).
- `analyze` must stay clean and `dart format .` must be run. Use trailing commas.
- `lib/main.dart` stays **under 40 lines** (Practices 3–6). Starter code given in a lab is pasted as-is.
- **No literal colours** (`Colors.*`/`Color(...)`) except the single `seedColor`. **No typed font sizes**: use
  `Theme.of(context).colorScheme` roles and `textTheme` styles.
- Practice 2: **zero `!`** and zero `dynamic` outside `Book.fromJson`'s parameter. Lab 1: no `!` unless a comment says why.
- Practice 5: no StatefulWidget/setState. Practice 3: no StatefulWidget/buttons.
- Navigation: never write `BackButton` or `leading:` on an AppBar. No `'/...'` string outside `routes.dart`.
  After every `await push...`: null check, then `mounted` check, then `setState`.
- `setState` wraps only the change: no `await`, dialog or navigation inside it.
- Timers are cancelled in `dispose()`. `super.dispose()` comes last.
- The labs expect the student to defend the code, so keep it simple and explainable and comment the *why* at
  non-obvious spots. Lab 1 tags requirement sites with `// R##`.

## Gotchas found while building

- Inside a `State`, write `if (!mounted)` after an await, not `context.mounted`. The
  `use_build_context_synchronously` lint flags `context.mounted` there as "unrelated", even though Practice 6's text says `context.mounted`.
- A widget test that types into a field and then presses back needs `await tester.pump()` in between.
  Otherwise `PopScope.canPop` hasn't rebuilt and the pop goes through without the dialog.
- The repo hooks block `curl` and `gh api .../contents` for GitHub URLs. Fetch Google Fonts TTFs through the CSS API:
  `curl -A "Mozilla/4.0" "https://fonts.googleapis.com/css2?family=<Name>"`, then download the `.ttf` URL it returns.
- zsh doesn't word-split `$var`, so `set -- $pair` loops break. Use `${pair%%:*}`.
- REST Countries v3 is deprecated (301 to an error JSON). Lab 2 uses dummyjson (`/products/search`, `/auth/login`).
- `permission_handler` 13.x needs compileSdk 37; the SDK has API 36, so Lab 2 pins `^12.0.1`.
- `keytool -printcert -jarfile` says "Not a signed jar file" on minSdk ≥ 24 APKs (v2 signing only). Use
  `~/Library/Android/sdk/build-tools/*/apksigner verify --print-certs`.
- The upload key is `~/upload-keystore.jks` (alias `upload`). Its password is only in the gitignored
  `android/key.properties` of `practice_11_12_users_api`, `practice_13_14_users_api` and `lab_02_wishlist`.
- The layer grep exempts `lib/main.dart`: the composition root has to build the `http.Client`.

## Producing screenshots (no device needed)

`tools/shot_helper.dart` loads the real Roboto and MaterialIcons fonts from the Flutter SDK and sets a phone-sized
view, so screenshots can be made from a **temporary** widget test:
copy it to `<project>/test/`, write a `test/shot_test.dart` that pumps `MyApp`, taps through to the wanted state and
calls `expectLater(find.byType(MaterialApp), matchesGoldenFile('../screenshot.png'))`, then run
`flutter test --update-goldens test/shot_test.dart` and **delete `test/` afterwards** (Practices 3–6 ship without tests).
Load asset fonts with `loadFonts({'Family': 'assets/fonts/x.ttf'})`, and precache images inside `tester.runAsync`. Set
`debugDisableShadows = false` at the start and back to `true` at the end of the test, or cards draw debug outlines.
The Lab 1 screenshots instead came from `flutter build web` plus headless Chrome with a 390 px iframe.

## Left for the student

- Practice 3: replace `assets/images/me.png` with a real photo and check the details in `lib/data.dart`
  (the group `CS-2426` comes from the lab's example).
- Practice 5: run the "remove Expanded" experiment and write the real overflow pixel count N into the TODO comment in
  `lib/contact_card.dart`.
- Push each folder to its own GitHub repo.
- Practice 14 / Lab 2: back up `~/upload-keystore.jks` and its password off the laptop; install the release APK on a real
  phone; create the GitHub Releases (Lab 2: v1.0.0 and v1.0.1) and take the screenshots the labs name.
- Lab 2: create the MockAPI `wishes` resource (schema in TEAM.md) and put its host into `env/*.json`. Fill in the partner
  names in TEAM.md, work through PRs, and add the Postman screenshots to `docs/`. iOS: the Podfile needs the `PERMISSION_CAMERA=1` macro once Xcode is installed.
- Practice 13 (full): the "Track widget rebuilds" look (TODO in NOTES.md).
- Practice 14 (full): real phone over mobile data + phone `screenshot_about_release.png` (the committed one is from the emulator), GitHub Release v1.0.1 + `screenshot_release_page.png`. With `--split-per-abi` About shows `1.0.1 (2002)` (ABI×1000), explained in NOTES.
- Practices 11–12: the timings and DevTools screenshots (`screenshot_timeout.png`, `screenshot_200.png`), the emulator
  permission run, and open-issue counts in NOTES.md. The two committed P12 screenshots are widget-test renders.
- Practice 15: everything in NOTES.md marked TODO (profile, CV, recording, timed warm-ups); replace the draft stories.
- Lab 1: the domain (board game nights) was chosen by the agent. Know the code well enough to change it in 10 minutes
  offline, and use the defence cheat-sheet in `lab_01_game_nights/README.md` to practise.
