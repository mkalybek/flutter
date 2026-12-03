# Interview prep: Practice 15

The lecture's slides were not available while writing this, so the list below is a reconstruction of the junior question
bank. Questions 10 and 14 match the practice text. **Check the numbering and wording against the slides** and fix what differs.
Each answer has three sentences: definition · where it is in my code (Lab 2, `lab_02_wishlist/`) · one level deeper.
Put ⭐ on the ones that took more than 40 s out loud.

## Twenty questions

1. **StatelessWidget vs StatefulWidget?** A StatelessWidget is a pure function of its constructor arguments; a StatefulWidget keeps a `State` object that survives rebuilds. `LoginScreen` is stateful because it owns two `TextEditingController`s, while `ErrorView` is stateless. The widget itself is still immutable and thrown away on every rebuild; only the `State` lives on, attached to the element.

2. **What does `setState` do?** It marks the element dirty so `build` runs again in the next frame, after running the closure you pass. `HomeScreen` uses it only to switch `_tab`. It should wrap only the change: no `await`, navigation or dialog inside, and never after `dispose` (that is what `mounted` guards).

3. **State lifecycle?** `initState` → `didChangeDependencies` → `build` (many times) → `didUpdateWidget` → `dispose`. `WishFormScreen` creates its controllers once as fields and disposes them in `dispose()`, with `super.dispose()` last. `context` is not usable for inherited widgets in `initState`, which is why `ProductDetailScreen` creates its future in a `late final` field.

4. **What is `BuildContext`?** It is the widget's location in the element tree, and lookups like `Theme.of` or `context.read` walk up from it. In `SettingsScreen._signOut` I take `Navigator.of(context)` *before* the `await`, because the context may be gone after it. After an await inside a `State` I check `mounted`, and in a stateless callback `context.mounted`.

5. **What are keys for?** A key tells Flutter which element belongs to which widget when a list changes order or length. Each `Dismissible` in `WishlistScreen` has `ValueKey(wish.id)`, so swiping one row never removes its neighbour's state. `DateField` uses `ValueKey(date)` on purpose to recreate the field when the date changes.

6. **Constraints?** Constraints go down, sizes go up, and the parent sets the position. `CatalogueScreen` puts the list in `Expanded` inside a `Column`, because a `ListView` in a Column without it gets unbounded height and throws. `ProductGrid` reads the constraints with `LayoutBuilder` and switches to a grid at 600 px.

7. **How does navigation return a value?** `pushNamed<T>` returns a `Future<T?>` that completes with what the next screen passes to `pop`. `ProductDetailScreen._addToWishlist` awaits the form's `Wish`, checks null (cancelled), then `mounted`, then shows a SnackBar. The route must be typed (`MaterialPageRoute<Wish>` in `app.dart`), or the cast inside `pushNamed` fails.

8. **Future, async/await, FutureBuilder?** A Future is a value that arrives later; `await` pauses the function, not the app. `ProductDetailScreen` keeps the future in a field, and `FutureBuilder` only listens to it. Calling the request inside `build` would send a new request on every rebuild, and that bug looks like flickering.

9. **Why ChangeNotifier + provider instead of setState everywhere?** When two screens need the same data, it moves up into a model that notifies listeners. `WishlistModel` is used by the list, the form, the detail button and the badge. The model has no `BuildContext`, so it can be tested with plain `test()`, as in `wishlist_model_test.dart`.

10. **`watch` vs `read` vs `select`?** `watch` subscribes the widget to every notification, `read` takes the model once without subscribing, and `select` subscribes to one derived value. `CatalogueScreen` watches in `build` and reads in `onPressed`, and `WishCountBadge` selects only `count`. `read` inside `build` misses updates, and `watch` in a callback throws, so the rule is "watch in build, read in callbacks".

11. **How do you handle errors from an API?** Every failure becomes one sealed type, and the UI switches on it exhaustively. `ApiClient._send` maps socket and timeout errors to `NoConnectionException` and `_check` maps status codes, while `ErrorView.messageFor` has no `default`. Because the class is sealed, adding a `TooManyRequestsException` makes the switch stop compiling until I handle it.

12. **What does a good HTTP call look like?** `Uri.https`, a timeout, a status check and JSON decoding, all in one place. That place is `ApiClient`: a 10-second timeout around headers *and* body, and `expect` lists (201 for POST, 200/204 for DELETE). The `http.Client` is injected so tests pass a `MockClient` and never touch the network.

13. **Why typed models with `fromJson`?** A `Map<String, dynamic>` lets a typo compile; a class turns the JSON shape into a contract that is checked once, at the edge. `Product.fromJson` reads the nested `Dimensions` with its own `fromJson`. Each `as` cast is a claim about the server, and `parseOrThrow` turns a false claim into `BadResponseException`.

14. **JSON int vs double?** JSON has one number type, so `27` decodes to an `int` and `27.5` to a `double`. In `Dimensions.fromJson` I write `(json['depth'] as num).toDouble()`, never `as double`. dummyjson sends `"depth": 27` for some products, and `as double` would throw a TypeError only for those products, a crash that appears on one item in a hundred.

15. **Null safety: `?`, `!`, `late`?** `T?` means "may be null" and the compiler forces a check; `!` is a promise that it is not, which throws if wrong. `Product.brand` is `String?` and the detail shows `p.brand ?? 'No brand'`; there is no `!` in any `fromJson`. `late` means "assigned before first use", as for `_fresh` in `ProductDetailScreen`; reading it too early throws.

16. **Where do you store what?** Small settings go in shared_preferences, secrets in secure storage, and documents in files. Dark mode and sort are in `SettingsModel`, the token is in `FlutterSecureStore`, and the catalogue cache is in a JSON file in the documents directory. Never use `getTemporaryDirectory()` for user data, because the OS may delete it, which is why the photo is copied out of the picker's temp file.

17. **How do you ask for a permission?** At the moment of the tap, with every status handled. `SettingsScreen._takePhoto` switches on `PermissionStatus`: granted → camera, denied → SnackBar, permanentlyDenied → my dialog → `openAppSettings()`. Android needs `CAMERA` in the manifest and iOS needs `NSCameraUsageDescription`; without the string, iOS kills the app on the first request.

18. **Unit vs widget test; fake vs mock?** A unit test runs a function or class, a widget test pumps a widget without a device, and an integration test drives the real app. `catalogue_model_test.dart` uses `FakeCatalogueRepository`, a real working implementation, and `catalogue_repository_test.dart` uses `MockClient` to script HTTP answers. A unit test touches no network, disk or clock; that is why `FakeWishRepository` has `fail` and `delay` and no randomness.

19. **What is your architecture?** Layers point down: screens watch models, models use repositories, repositories use `ApiClient`. Each feature has its own folder under `lib/features/`, and `main.dart` is the only file that chooses `Http…` or `Fake…`. `tool/check_layers.sh` greps that `package:http` appears only in `core/api`, the repositories and `main.dart`, because the compiler does not check layers.

20. **versionName vs versionCode, and signing?** `1.0.1+2`: `1.0.1` is for people and `2` is for the store, which must go up on every upload. Both come from `pubspec.yaml` through `flutter.versionName` / `flutter.versionCode` in `build.gradle.kts`. The release is signed with my upload key from a gitignored `key.properties`; lose that key without Play App Signing and you can never update the app.

## Three stories

> **Drafts.** The bug below is the *planted* one from `docs/trace.md`, and the regret is an example. The lab asks for real
> stories from your semester, so swap in your own and keep the five-beat shape.

### A bug in five beats
- **Symptom:** the catalogue showed a red error screen for one search ("monopod") and worked for every other search.
- **Wrong first guess:** a network problem, so I checked Wi-Fi and the host.
- **What found it:** the stack trace. The first own frame was `Dimensions.fromJson … dimensions.dart:17:27`, and the message was "String is not a subtype of num".
- **The fix:** read numbers as `num` and convert; wrap parsing in `parseOrThrow` so bad data becomes `BadResponseException`, not a crash; a test pins it (`docs/trace.md`).
- **The habit:** read the trace top-down, message then first own frame, before guessing. Every `as` in `fromJson` is a claim I test.

### A design decision
The repository takes an `ApiClient`, and the `ApiClient` takes an `http.Client`, instead of creating them inside. The
alternative was `final _client = http.Client()` inside the class: simpler, but then the only way to test "a 500 becomes
`ServerException`" is a real server that returns 500 on demand. With injection, `MockClient` scripts any status in one line, and
the same seam gives `USE_FAKES=true`, the offline demo on the defence machine.

### One thing I would do differently in Lab 2
I would agree on the MockAPI resource schema (field names and types) with my partner on day one, and write it into TEAM.md
before any Dart. The fake repository came first, which was right, but the real backend's field names were decided later, so
`Wish.fromJson` and the fake drifted and needed a second pass.
