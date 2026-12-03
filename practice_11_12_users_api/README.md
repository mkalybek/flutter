# users_api

Practices 11–13: users from JSONPlaceholder (sealed errors, POST form), settings, a secure token, an offline cache, a profile photo,
links (Practice 12), then a feature-first tree, repository interfaces with an Http and a Fake implementation, and tests (Practice 13).
Assignment notes, the package verdicts and the annotated trace are in `NOTES.md`.

```
flutter run                 # Android emulator (the cache and the photo need a real file system, not Chrome)
flutter test                # offline, about a second
tool/check_layers.sh        # prints nothing while the layers hold
```

## Quality checklist

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 35 files (0 changed).

$ flutter test
+10: All tests passed!

$ tool/check_layers.sh
(nothing)
```
