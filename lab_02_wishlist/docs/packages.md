# Packages (R33)

Data from pub.dev on 2026-12-03. Every package is from a verified publisher, scores 150+ of 160 pub points, and supports Android and iOS.

| Package | Version | Publisher | Last release | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|---|
| http | ^1.6.0 | dart.dev | 2025-11-10 | all 6 | 160/160 | 4 | The Dart team's client; `MockClient` makes the repositories testable. |
| provider | ^6.1.5+1 | dash-overflow.net | 2025-08-19 | all 6 | 150/160 | 2 | The course's state management; small, stable, recommended in Flutter's docs. |
| shared_preferences | ^2.5.6 | flutter.dev | 2026-10-05 | all 6 | 160/160 | 6 | First-party; right for small non-secret settings (theme, sort, photo path). |
| flutter_secure_storage | ^11.2.0 | steenbakker.dev | 2026-09-16 | all 6 | 160/160 | 6 | Keychain / encrypted storage for the token, which is the only secret we keep. |
| path_provider | ^2.1.6 | flutter.dev | 2026-06-15 | mobile + desktop | 160/160 | 5 | First-party; gives the documents directory for the cache and the photo. |
| url_launcher | ^6.3.3 | flutter.dev | 2026-10-02 | all 6 | 160/160 | 7 | First-party; opens the product link in the browser. |
| image_picker | ^1.2.4 | flutter.dev | 2026-10-06 | all 6 | 160/160 | 7 | First-party; camera for the profile photo. |
| permission_handler | ^12.0.1 | baseflow.com | 2026-06-01 | android, ios, windows, web | 160/160 | 6 | The standard way to see every permission status, including permanentlyDenied. Pinned to 12.x because 13.x needs compileSdk 37 and our SDK has 36. |
| package_info_plus | ^10.2.2 | fluttercommunity.dev | 2026-10-01 | all 6 | 150/160 | 9 | Version and build number for the About screen. |
| flutter_launcher_icons (dev) | ^0.14.4 | fluttercommunity.dev | 2025-06-10 | mobile + desktop | 150/160 | 7 | Dev-only generator; nothing ships in the app. |
| flutter_native_splash (dev) | ^2.4.8 | jonhanson.net | 2026-05-29 | android, ios, web | 150/160 | 10 | Dev-only generator for the native splash, Android 12 included. |
| flutter_lints (dev) | ^6.0.0 | flutter.dev | 2025-05-27 | all 6 | 160/160 | 1 | The lint set the course requires. |

`pubspec.lock` is committed.
