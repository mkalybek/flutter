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
