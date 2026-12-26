# ShakeQuest

ShakeQuest is a quick phone-shaking mini-game built with Flutter and Serverpod. Enter a nickname (no sign-in required), shake your phone for 10 seconds, save your score to PostgreSQL, and compete on a top-10 leaderboard.

## Features

1. **Nickname Entry (no sign-in)**
   - Enter a player nickname between **2 and 20 characters** (leading and trailing whitespace is trimmed).
   - Live character counter and clear inline validation messages for empty, too-short, and too-long names.
   - Return to edit your nickname at any time from the game screen.

2. **10-Second Shake Game**
   - **Start** button kicks off a **3-second countdown**, followed by a **10-second sprint**.
   - Uses `sensors_plus` (`accelerometerEventStream`) with a low-pass gravity filter, a **12.0 m/s²** linear-acceleration threshold, and a **220 ms** cooldown so each shake is counted once.
   - Shows a live shake count, countdown timer, motion intensity bar, and final score.
   - Detects missing or unavailable motion data (including the all-zero fallback emitted by `sensors_plus` on unsupported web browsers) and shows a clear **No motion data** message instead of a score of `0`.
   - Includes a **Play again** button and cancels all timers and sensor listeners on completion, replay, navigation, or disposal.

3. **Score Saving**
   - Persists scores in PostgreSQL via the `score.submitScore` Serverpod endpoint.
   - Server-side validation trims the nickname, enforces **2–20 characters**, restricts scores to **0–46** (the maximum countable in 10 seconds with a 220 ms cooldown: `(10000 ~/ 220) + 1`), and always assigns `createdAt` in UTC on the server.
   - Invalid requests throw a serializable `ScoreValidationException` with a clear message.
   - Submits once per completed round (skipped when no motion data arrives) and shows **saving**, **saved**, and **error** states with a **Retry** button.

4. **Top-10 Leaderboard**
   - `score.getTopScores` returns up to **10** rows ordered by highest `score` first, then earliest `createdAt` for ties.
   - Displays uniform rows containing **rank**, **nickname**, and **score** only—no login and no extra highlights.
   - Supports **loading**, **empty**, and **error** states with a **Retry** button and **pull to refresh**.
   - Accessible from both the game screen header and the finished score card.

## Tech Stack

- **Frontend:** Flutter (`^3.44.4`), Dart (`^3.12.2`), `flutter_riverpod` (`^3.5.0`), `sensors_plus` (`7.1.1`), `google_fonts` (`^8.1.0`)
- **Backend:** Serverpod (`4.2.0`), generated RPC client (`shake_quest_client`)
- **Database:** PostgreSQL (embedded PostgreSQL via `dataPath` for local development and tests)
- **Web Serving:** Serverpod's built-in Relic web server serves the compiled Flutter web app from `shake_quest_server/web/app`

## Folder Structure

```text
.
├── pubspec.yaml                       # Dart workspace root
├── shake_quest_client/                # Generated Serverpod client package (do not edit)
├── shake_quest_server/                # Serverpod backend
│   ├── config/                        # Server configuration (do not commit secrets)
│   ├── lib/
│   │   ├── server.dart                # Server entrypoint & Flutter web routing
│   │   └── src/
│   │       ├── generated/             # Generated server code (do not edit)
│   │       ├── greetings/             # Template example model & endpoint
│   │       ├── scores/
│   │       │   ├── score.spy.yaml
│   │       │   ├── score_validation_exception.spy.yaml
│   │       │   ├── score_validation.dart
│   │       │   └── score_endpoint.dart
│   │       └── web/                   # Static routes & /assets/assets/config.json
│   ├── migrations/                    # Database migrations
│   ├── test/
│   │   ├── unit/score_validation_test.dart
│   │   └── integration/
│   │       ├── greeting_endpoint_test.dart
│   │       └── score_endpoint_test.dart
│   └── web/app/                       # Built Flutter web output served on /
└── shake_quest_flutter/               # Flutter app
    ├── lib/
    │   ├── client.dart                # Serverpod client initialization
    │   ├── driver.dart                # Flutter driver entrypoint for dev tooling
    │   ├── main.dart                  # App root & ProviderScope
    │   ├── game/
    │   │   └── shake_detector.dart    # Gravity-filtered shake detection logic
    │   ├── screens/
    │   │   ├── nickname_screen.dart
    │   │   ├── game_screen.dart
    │   │   ├── leaderboard_screen.dart
    │   │   ├── greetings_screen.dart  # Template sample screen (unused)
    │   │   └── sign_in_screen.dart    # Template sign-in screen (unused)
    │   ├── state/
    │   │   ├── nickname_provider.dart
    │   │   ├── shake_game_provider.dart
    │   │   └── leaderboard_provider.dart
    │   ├── theme/
    │   │   └── shake_quest_theme.dart
    │   └── widgets/
    │       └── seismic_backdrop.dart
    └── test/
        ├── widget_test.dart
        ├── shake_game_test.dart
        └── leaderboard_test.dart
```

> **Note:** Never edit generated files under `shake_quest_server/lib/src/generated/` or `shake_quest_client/`. Update the `.spy.yaml` models or endpoint files and let the Serverpod runner regenerate them.

## Running in GitHub Codespaces

1. Start the Serverpod runner from `shake_quest_server/`:
   ```bash
   cd shake_quest_server
   serverpod start
   ```
   The runner watches for file changes, runs incremental code generation, starts the embedded PostgreSQL database, and serves:
   - **API server:** port `8080`
   - **Insights server:** port `8081`
   - **Web server:** port `8082`

   *(If you want the runner running in the background without attaching the TUI, use `serverpod runner start` and check its state with `serverpod runner status`.)*

2. If you change any `.spy.yaml` model with a database table, press **`M`** in the `serverpod start` TUI to create and apply the migration.

3. In Codespaces, the API and web ports (`8080` and `8082`) must be reachable by the browser. Do not commit credentials from `config/passwords.yaml` or environment-specific Codespace URLs.

## Building the Flutter Web App

The server serves the Flutter web build from `shake_quest_server/web/app/`. To rebuild it (matching the `flutter_build` script in `shake_quest_server/pubspec.yaml`):

```bash
rm -rf shake_quest_server/web/app
cd shake_quest_flutter
flutter build web --base-href / --output ../shake_quest_server/web/app
```

When serving the built app, Serverpod provides `/assets/assets/config.json` with the API server URL based on `apiServer` in `config/<mode>.yaml`. To point a web build at a different API endpoint explicitly, pass `--dart-define=SERVER_URL=<your-https-api-url>/`.

## Running Tests

### Server tests (no Docker required)

`config/test.yaml` configures an embedded PostgreSQL instance (`dataPath`), so `dart test` manages the test database automatically:

```bash
cd shake_quest_server
dart analyze
dart test
```

To run only unit tests (without booting the embedded test database):

```bash
cd shake_quest_server
dart test -x integration
```

### Flutter tests

```bash
cd shake_quest_flutter
dart analyze
flutter test
```

## Testing on a Phone

1. Build the Flutter web app into `shake_quest_server/web/app/` (see above).
2. Ensure the Serverpod server is running in Codespaces.
3. In the Codespaces **Ports** panel, forward ports **`8080`** (API) and **`8082`** (web) and set their visibility to **Public** so your phone can reach them over **HTTPS**.
4. Point the web app at your forwarded HTTPS API port (for example, rebuild with `--dart-define=SERVER_URL=<your-public-api-url>/` or update `apiServer` public settings at runtime without committing your Codespace URL).
5. Open the forwarded HTTPS web URL (port `8082`) in **Chrome on an Android phone**.
6. Enter a nickname, tap **Start**, wait for the 3-second countdown, and shake your phone during the 10-second sprint. Check that your score saves and appears on the leaderboard.

### Motion Sensor Notes

- Browsers require a secure (**HTTPS**) origin on a device with an accelerometer for motion sensors to work.
- The app uses `accelerometerEventStream()` rather than `userAccelerometerEventStream()` because `sensors_plus` `7.1.1` routes web linear-acceleration readings to the wrong stream controller.
- If you open the app on a desktop browser or over an origin where motion access is blocked, you will see the **No motion data** message instead of a score of `0`.
