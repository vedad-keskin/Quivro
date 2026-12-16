# Quivro Mobile

Flutter player client: set nickname + avatar, join a host room by code, tap A/B/C/D.

## Run

```bash
cd quivro_mobile
flutter pub get
flutter run
```

## Firebase

Project: `quivro-ca38a`

- Android package: `com.quivro.app`
- Config: [`android/app/google-services.json`](android/app/google-services.json)
- Dart options: [`lib/firebase_options.dart`](lib/firebase_options.dart)

Realtime Database rules must allow `rooms` read/write (same as web).

## Flow

1. First launch → nickname + avatar (saved locally)
2. Enter TV join code → lobby “waiting for host”
3. Host starts → full-screen A/B/C/D pad + timer
4. Score shown when the round finishes

## Notes

- Option text is shown on the TV; phones show colored letters only
- Player field on Firebase: `{ id, name, score, avatar, joinedAt }`

## Google Play updates

Android checks for flexible Google Play updates once the home screen is ready
and whenever the app returns to the foreground there. News, first-run coaching,
profile setup, joining/rejoining, dialogs, and live quiz rooms take priority.
Automatic consent prompts are limited to once per 24 hours per offered version
code. Downloads continue in the background; the animated card offers progress,
Hide, Restart/Later, and recovery actions in Quivro's day/night design.

Restart waits for pending profile and preference writes and retries failed
snapshots before asking Play to install. The card supports English, Bosnian,
large text and reduced motion. Web, iOS and desktop skip the Play integration.

Regression checks: `flutter test test/app_updates_test.dart test/local_writes_test.dart`.
Mocked checks do not prove delivery through Google Play. Device-delivery testing
is separate from routine bundle preparation in [RELEASE.md](../RELEASE.md).

## Android releases

Current prepared release: **1.6.5 (build 25)**.
Follow [RELEASE.md](../RELEASE.md) when asked to bump the version and build a bundle.
The workflow keeps the AAB at Flutter's default output, gives a short title and
release notes in chat, then opens Explorer with the bundle selected.
