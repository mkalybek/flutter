# Notes — Practices 11–12

## Practice 11

### Level 1 — the wire (GET https://jsonplaceholder.typicode.com/users)
`200`, `Content-Type: application/json; charset=utf-8`, a JSON **array of 10 users**.

**User**
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| id | number | int | no |
| name | string | String | no |
| username | string | String | no |
| email | string | String | no |
| address | object | Address | no |
| phone | string | String | no |
| website | string | String? | treated as optional |
| company | object | ({String name, String catchPhrase}) | no |

**address** (nested once; `geo` is nested twice: `address.geo`)
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| street | string | String | no |
| suite | string | String | no |
| city | string | String | no |
| zipcode | string | String | no |
| geo | object `{lat, lng}` | Geo | no |
| geo.lat / geo.lng | **string** ("-37.3159") | double via `double.parse` | no |

**company**
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| name | string | String | no |
| catchPhrase | string | String | no |
| bs | string | (not read) | no |

- `GET /users/999` → **404**, body `{}` (an empty object, which is why the status is checked before the body).
- `POST /users` with `Content-Type: application/json` → **201**, the body echoes what was sent and adds `"id": 11`
  (nothing is stored: a second GET still returns 10 users).
- `GET /users?id=3` → a **list of one**, not an object.

### Level 5 — two kinds of "no network"
- Airplane mode: Offline view after _TODO_ s (expected: under one second, an immediate SocketException).
- Wi-Fi with no internet: Offline view after _TODO_ s (expected: about 10 s, the timeout).
- `screenshot_timeout.png` and `screenshot_200.png` from DevTools → Network: _TODO (needs a running app and DevTools)_.

## Practice 12

### Level 1 — six package verdicts (pub.dev, 2026-12-03)
- **shared_preferences**: verified publisher flutter.dev, released 2026-10, all six platforms, 160/160 points, BSD-3, depends only on its own platform packages. Safe for settings.
- **flutter_secure_storage**: verified publisher steenbakker.dev, released 2026-09, all six platforms, 160/160, BSD-3, platform packages only. The community standard for Keychain/Keystore.
- **path_provider**: verified publisher flutter.dev, released 2026-06, mobile + desktop (no web), 160/160, BSD-3, platform packages only.
- **image_picker**: verified publisher flutter.dev, released 2026-10, all six platforms, 160/160, Apache-2.0/BSD-3, depends on cross_file and platform packages.
- **permission_handler**: verified publisher baseflow.com, latest 13.0.2 (2026-09), android / ios / windows / web, 160/160, MIT. **Pinned to `^12.0.1`** (12.0.3, 2026-06): 13.x needs compileSdk 37 and this SDK has 36.
- **url_launcher**: verified publisher flutter.dev, released 2026-10, all six platforms, 160/160, BSD-3, platform packages only.
- _Open issues vs. recent commits: check each package's GitHub page and add a word here._

**Carets.** `pubspec.lock` resolved **http 1.6.0** for `^1.6.0`. `^1.2.0` means `>=1.2.0 <2.0.0`: it accepts 1.2.1, 1.6.0 and 1.99.0,
and refuses 1.1.9 and 2.0.0, because a major bump may break the API. `pubspec.lock` is committed for an **app** so that every machine
and every build gets exactly the same versions (a library does not commit it, so that apps can pick versions).

**`flutter pub outdated`:** `permission_handler` 12.0.3 is resolvable to 13.0.2 but not upgraded, because our constraint `^12.0.1`
stops it (on purpose, see the compileSdk note above).

### Level 3 — why not shared_preferences for the token
`prefs.setString('token', …)` writes it in plain text: Android `shared_prefs/FlutterSharedPreferences.xml`, iOS a `.plist`
in the app's Library/Preferences. Anyone with a device backup, a rooted or jailbroken phone, or a cable and debug access can read it.
Platform surprises: the **iOS Keychain survives an uninstall**, so a reinstalled app may find an old token (clear it on first launch if
that matters). On **Android, removing the lock screen** (or some OEM backup/restore paths) can invalidate the Keystore key, and
the stored values then become unreadable. Treat a failed read as "signed out".

### Level 5 — the permission sequence
- Android emulator: Take photo → Don't allow → Take photo → Don't allow → third tap: no system dialog, **our** dialog at once →
  "Open settings" lands on the app's permission page. _Check it on the emulator: TODO_.
- iOS: the system asks **once**. After one "Don't Allow" the status is `permanentlyDenied` and only Settings can change it.
  For Photos the fourth state is **limited** ("Selected Photos" since iOS 14).
- `launchUrl(Uri.parse('kbtu.edu.kz'))` without a scheme → `false`, nothing opens; `https://kbtu.edu.kz` opens the browser.

### Screenshots
`screenshot_offline_banner.png` and `screenshot_permission_dialog.png` were rendered from the real widgets in a widget test
(no device here). Replace them with emulator screenshots if the teacher wants device screenshots.
