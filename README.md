# news_app

A news reader: three tabs (business, sports, science) plus a search screen, a web view for reading an article,
and a light and dark theme that follows the saved setting.

## Screenshots

Real captures of the release web build, at 390x844, with a NewsAPI key passed at build time and the country
switched to United States in the app bar.

| Business | Sports | Science |
| --- | --- | --- |
| ![Business](docs/screenshots/business.png) | ![Sports](docs/screenshots/sports.png) | ![Science](docs/screenshots/science.png) |

## Two things to know before using it

- **The key is not in the source any more.** The NewsAPI key is read at build time:
  `flutter run --dart-define=NEWSAPI_KEY=<key>` (and the same flag for `flutter build`). Without it the tabs
  show an error saying the key is missing instead of calling the API with an empty key.
  The 2023 key that used to be committed here is still in the git history and is still live: the account that
  owns it cannot be reached any more, so only NewsAPI support can disable it. A new free key was created and is
  passed at build time; it is stored outside this repository, so no key is committed here.
- **The lists need the network.** The cubit requests business, sports and science articles when the app starts,
  so an offline run shows empty tabs.
- **The default country shows nothing.** It starts on Egypt, and NewsAPI returns no Egypt headlines for any of
  the three categories (zero results, checked today), so each tab says "No articles for this country" on first
  launch. Switch the country from the app bar; the screenshots above use United States.

## Run it

```bash
flutter pub get
flutter run --dart-define=NEWSAPI_KEY=<your key>          # or: flutter run -d chrome --dart-define=...
flutter build web --dart-define=NEWSAPI_KEY=<your key>
```

## Project layout

```
lib/main.dart                     app entry point, bloc observer, theme choice
lib/layout/news_app/              the tabbed layout, its cubit and states
lib/modules/                      the business, sports, science and search screens
lib/modules/web_view/             the in-app article reader
lib/shared/network/               dio setup and the NewsAPI end points
lib/shared/styles/                the light and dark themes
test/                             unit tests for the themes
```

## Verification

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | No issues found (17 before) |
| Unit tests | `flutter test` | 10 tests passed |
| Android APK | `flutter build apk --debug` | Run by GitHub Actions on every push and pull request |
| Screenshots | release web build, key passed with `--dart-define`, 390x844 | three, in `docs/screenshots/` |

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
- Correctness fixes on this branch: a slow earlier search or country change can no longer overwrite a newer
  answer (each tab keeps a request counter and drops stale replies), an empty search box sends no request, the
  search field's controller is disposed with the screen, closing the app while a request is in flight no longer
  throws, and the key travels in the `X-Api-Key` header instead of the URL.
- Readable failures: a tab or a search now shows the message the service sent, or a plain sentence, instead of
  Dio's raw exception text, which carried the request URI and meant nothing to a reader.
- An article with a missing or malformed `publishedAt` or `url` no longer crashes the list; the timestamp is
  hidden and the row is not tappable. South Africa was requested with the invalid country code `ze` and is now
  `za`; the France and United States labels are spelled correctly.
- The default counter test tapped a counter this app does not have, so it could never pass, and a widget test
  of the whole app needs a live API key and a preferences store. The tests are unit tests of the light and dark
  themes instead, which is what can be checked without the network.
- Android was on the 2022 Gradle setup, which current Flutter refuses to build, so the APK step would have
  failed. Moved to Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with the same applicationId and namespace.
- MIT LICENSE, the CI workflow and a `.gitignore`.

Not verified: the Android APK beyond what CI runs, and nothing was tested on a physical device. The app was
run against the live NewsAPI service for the screenshots above.
