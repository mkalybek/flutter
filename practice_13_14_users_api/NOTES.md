# Notes — Practices 13–14

## Practice 13

### Level 2 — why the old model could not be tested
Against the old `UsersModel` (it did `final _repo = HttpUserRepository(ApiClient());` itself),
the first line of "NoConnection sets error" I cannot write is the **arrange** step: there is no
way to hand the model a repository that fails, so the only way to get `NoConnectionException`
is to switch the Wi-Fi off — and then it is not a unit test.

### Level 4 — a widget, not a `_buildHeader()` method
A widget can be `const` (Flutter skips rebuilding it), has its own `BuildContext` and rebuild scope,
shows up by name in DevTools, and can be pumped alone in a test; a method is just more lines of the parent's `build()`.

### Level 5 — the planted `lat` bug, read in thirty seconds
Data that went in: user 1 (Leanne Graham), field `address.geo.lat` sent as the number `-37.3159`
instead of the string `"-37.3159"`.

```
type 'double' is not a subtype of type 'String' in type cast            <- 1. the message
#0      new Geo.fromJson (package:users_api/features/users/user.dart:69:35)   <- 2. my first frame: line 69, column 35 = `json['lat'] as String`
#1      new Address.fromJson (package:users_api/features/users/user.dart:51:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:22:22)
#3      HttpUserRepository.getAll (package:users_api/features/users/user_repository.dart:19:40)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:26:15)   <- 3. the path ends here: load() only catches ApiException
<asynchronous suspension>
```

#0 is the right place to **throw**, because that is the exact line where the data broke the contract. It is the wrong place to **fix**,
because `fromJson` cannot show an error. The repository turns the `TypeError` into `BadResponseException`, which the screen already shows.
Reproduced in `test/features/users/user_test.dart` (TypeError from `Geo.fromJson`). The new behaviour is asserted in
`test/features/users/user_repository_test.dart` ("lat as a number -> BadResponseException").

## Practice 14

### Level 1 — what `1.0.0+1` means
`1.0.0` is the **versionName** (`CFBundleShortVersionString` on iOS). People read it in the store and on the About screen.
`+1` is the **versionCode** (`CFBundleVersion`). Only the store reads it, as an integer that must go up on **every**
upload, or the store rejects the build. Gradle reads both from pubspec through `flutter.versionCode` / `flutter.versionName`.

### Level 3 — the developer host switch
`String.fromEnvironment` is a **compile-time** constant: its value is baked in when the app is built and cannot change
while the app runs. A tester who wants a different host at runtime needs a value read at runtime, from
`shared_preferences`. It is behind `kDebugMode` (a const, so the tile is compiled out of release). A user who
points their app at another host would get a broken app, or a man in the middle.

### Level 2 — the upload key
- The keystore is `~/upload-keystore.jks`, outside the project. `android/key.properties` points to it, and both are gitignored.
  **Back it up** somewhere that is not this laptop: _where: TODO (you)_.
- Signed release, checked with `apksigner verify --print-certs` (`keytool -printcert -jarfile` prints "Not a signed jar file"
  because minSdk ≥ 24 builds are signed with APK Signature Scheme v2 only, and keytool reads only v1 JAR signatures):
  ```
  Signer #1 certificate DN: CN=Magzum, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ
  Signer #1 certificate SHA-256 digest: e96c993ee5e564e3512f0a2fb81c98864ebc09026c036da46d321e047ad9607a
  ```
- With my committed key and applicationId, a classmate could sign their own APK as an "update" of my app. Android would
  install it over mine and give it my app's data. Play App Signing changes this: Google holds the real app-signing key, and
  mine is only an **upload** key, which Google can reset if it leaks.
- Scrub a file from history: `git filter-repo --invert-paths --path android/key.properties`, then
  `git push --force --all`. And treat the key as burned anyway: rotate it.

### Level 5 — the release
- `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json`
- Sizes: `app-arm64-v8a-release.apk` **17.3 MB** vs `app-debug.apk` **159 MB** (debug has the JIT, all ABIs and no tree shaking).
- Archived in `releases/1.0.1+2/` (gitignored): the arm64 APK + `symbols/`. Without the symbols, an obfuscated crash
  log shows frames like `#0 a.b (…)` with no file names. They come back with:
  `flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`
- Real phone, from the file, over mobile data: _TODO (you)_. `flutter build appbundle --release --dart-define-from-file=env/prod.json`
  once, to see the `.aab`: _TODO (you)_.
