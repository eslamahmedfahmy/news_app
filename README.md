# news_app

A news reader: five tabs (business, sports, science, search, settings), a web view for reading an article, and
a light and dark theme that follows the saved setting.

## No screenshots, and why

**This README includes no screenshots.** The app fetches its articles from the NewsAPI service at runtime and
needs a working API key for that. Without a live key the lists come back empty, and newsapi.org refuses
browser requests from another origin, so a web build cannot fill its lists even with a key. A capture would
show an empty app, so there is none.

## Two things to know before using it

- **An API key is committed in the source.** `lib/layout/news_app/cubit/cubit.dart` holds a NewsAPI key in a
  string field. It is in the repository history, so treat it as public: rotate it, and move the key to a
  `--dart-define` or a local, untracked config before shipping anything.
- **The lists need the network.** The cubit requests business, sports and science articles when the app starts,
  so an offline run shows empty tabs with no explanation on screen.

## Run it

```bash
flutter pub get
flutter run            # or: flutter run -d chrome
```

## Project layout

```
lib/main.dart                     app entry point, bloc observer, theme choice
lib/layout/news_app/              the tabbed layout, its cubit and states
lib/modules/                      the business, sports, science, search and settings screens
lib/modules/web_view/             the in-app article reader
lib/shared/network/               dio setup and the NewsAPI end points
lib/shared/styles/                the light and dark themes
test/                             unit tests for the themes
```

## Verification

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | No issues found (17 before) |
| Unit tests | `flutter test` | 3 tests passed |
| Android APK | `flutter build apk --debug` | Run by GitHub Actions on every push and pull request |
| Screenshots | not possible without a live NewsAPI key, see above | none |

What the branch changed to get there:

- The Material import moved to `material_ui` in nine files, `AppBarTheme.color` became
  `backgroundColor`, and the `print` calls in the bloc observer became `developer.log`. Two
  `// ignore_for_file` lines at the top of `main.dart` were removed because the code no longer needs them,
  and the constructor of `MyApp` now takes a named `key` and is `const`.
- A real layout bug fixed: the app bar title `Row` overflowed by 135 pixels on a 390dp screen, because the
  animated title could not shrink. It is wrapped in a `Flexible` now.
- Dependencies that no longer compile on this toolchain: `cached_network_image` 3.2.3 to 3.4.1 (its
  `DecoderCallback` type is gone from the framework) and `http` 0.13.5 to 1.2.2, which the newer
  `flutter_cache_manager` requires. The minimum SDK constraint went from 2.19 to 3.0.
- `shared_preferences` moved from 2.0.16 to 2.5.x: `shared_preferences_android` 2.0.15 declares no Android
  namespace, which AGP 9 rejects, so the APK step failed with "Namespace not specified".
- `webview_flutter` moved from 4.0.1 to 4.13.x: `webview_flutter_android` 3.3.0 declares no Android namespace,
  which AGP 9 rejects, so the APK step failed with "Namespace not specified".
- The default counter test tapped a counter this app does not have, so it could never pass, and a widget test
  of the whole app needs a live API key and a preferences store. The tests are unit tests of the light and dark
  themes instead, which is what can be checked without the network.
- Android was on the 2022 Gradle setup, which current Flutter refuses to build, so the APK step would have
  failed. Moved to Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with the same applicationId and namespace.
- MIT LICENSE, the CI workflow and a `.gitignore`.

Not verified: the app against the live NewsAPI service, the Android APK beyond what CI runs, and nothing was
tested on a physical device.
