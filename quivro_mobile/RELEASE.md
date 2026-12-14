# Prepare a Quivro Google Play release

Use this when asked to bump the mobile version, cut a release, or prepare a
bundle. Example: **“Bump the version and create a bundle. What's new: animated
Google Play updates.”** Complete the version edit, signed build, verification,
release title/notes, and Explorer step in the same task.

Latest prepared release: **1.6.1 (code 21)** — localized power-ups and Bosnian UI refinements.
See [the release record](../outputs/google-play/Quivro-1.6.1-21.md).

## Choose the release

1. Read this document, `pubspec.yaml`, Android signing/build settings, and the
   previous records in `../outputs/google-play/`. Use the changes supplied by the
   user; otherwise compare history and the working tree with the last released
   version/tag/record. Include the user's existing app changes and preserve
   unrelated work. State an uncertain baseline instead of inventing a changelog.
2. Follow an explicit version override. Otherwise increment patch for fixes,
   copy and small refinements; minor for a new player-facing feature (reset
   patch); major for a breaking room/protocol change (reset minor and patch).
3. Set `version: X.Y.Z+N` in `pubspec.yaml`. Increase `N` above every known code
   in source, exported bundles and Play Console information supplied by the user.
   Never reuse an uploaded code. Reuse an assigned version when retrying the same
   unfinished release. If Play Console cannot be checked, report that the code is
   based on local history and must be verified before upload.
4. Update the credits label in `lib/widgets/credits_dialog.dart` to `vX.Y.Z` and
   the README's prepared version. The verifier checks the credits/source match;
   do not add a dependency solely to display this version.
5. Keep Android package `com.quivro.app`, Firebase identity and the existing
   release upload key. Never print passwords or copy private keys into outputs.

## Check and build

From `quivro_mobile`, run the commands and inspect every result:

```powershell
flutter pub get
flutter test --no-pub
flutter analyze --no-pub --no-fatal-infos
flutter build appbundle --release --no-pub
python tool/verify_play_release.py
```

Fix failures caused by the release changes. If baseline failures already exist,
record their exact names and before/after results; do not claim all tests passed.
Updater and local-save checks must pass. Report remaining analyzer notices.
Do not substitute an older bundle if the new build fails.

The verifier checks official bundletool validation, actual package/version/code,
credits version, release signature, the pinned upload certificate and 16 KB
native-library alignment. It reads the existing official bundletool JAR from
`../outputs/tools/bundletool-all-1.18.3.jar`; set `BUNDLETOOL_JAR` to another
official JAR if needed. Java tools use `JAVA_HOME`, PATH or Android Studio's
bundled JDK on this Windows machine. Reject debug-signed bundles even though the
project's local release build can fall back to the debug key without credentials.

## Export and open Explorer

Only after a successful build and verification:

1. Copy `build/app/outputs/bundle/release/app-release.aab` to
   `../outputs/google-play/Quivro-X.Y.Z-N.aab`. Preserve older exports and never
   replace a different bundle under the same version/code.
2. Save `release-notes-X.Y.Z-N.txt` beside it with the tagged Play notes.
3. Save `Quivro-X.Y.Z-N.md` beside it with the title, version/code, preparation
   date, source commit/uncommitted status, included changes, size/SHA-256,
   verification results, known failures and delivery limitations. Confirm the
   exported copy's hash matches the verified build.
4. **Open Windows File Explorer with the exported AAB selected.** Do this as part
   of the task, rather than merely printing the command:

   ```powershell
   explorer.exe /select,"ABSOLUTE_BUNDLE_PATH"
   ```

## Title and notes

Use `<Main change> - X.Y.Z` as the release title, or a title supplied by the user.
Keep it descriptive, for example `In-App Updates - 1.6.0`. Write player-facing
changes, main change first, one bullet per change, without implementation details.

Give the title in its own copyable block and all Play notes in **one** tagged
block. Follow a supplied Console template; otherwise use the user's preferred
order `en-US`, `hr`, `sr`: English, Croatian and Serbian **Latin**. Omit German.
These translations do not add interface languages; the app remains EN/BS.
Keep each language block within 500 Unicode characters, including whitespace.

```text
<en-US>
- Main change in English.
</en-US>
<hr>
- Glavna promjena na hrvatskom.
</hr>
<sr>
- Glavna promena na srpskom.
</sr>
```

In the reply, give version/code, clickable bundle and release-record links,
the copyable title and notes, and a brief validation result. Confirm Explorer was
opened. If blocked, identify the exact blocker and which deliverables are ready.
Preparing files does not upload or publish them; distribution needs a separate
instruction. Do not claim an upload or device test that was not performed.

## Google Play in-app updates

Run `flutter test test/app_updates_test.dart test/local_writes_test.dart` for each
release. A normal bump needs no updater edits or preference reset. Consent has a
24-hour cooldown per offered version code; explicit retry bypasses that cooldown.

Updates wait for home entrance, news and first-run coaching to finish. Profile
setup/editing, dialogs, joining/reconnecting and live quiz rooms take priority.
Downloads continue in the background. The day/night card animates in/out,
supports EN/BS and reduced motion, and offers Restart/Later. Restart drains local
profile/preferences writes and retries failed snapshots before installation.

The first updater-enabled release must be installed through the existing
distribution path before it can offer subsequent updates. Verify with an older
updater-enabled Play-installed build and an eligible higher-code release, or
follow [Google's internal app sharing test](https://developer.android.com/guide/playcore/in-app-updates/test).
Check consent, progress, Later/relaunch, Restart, installed version and saved
profile/settings. Record both codes, distribution path and result. Mocked tests
and local bundles do not establish Play availability. Report an unperformed
Play-device test as unverified. Draft uploads alone do not publish an update;
verify track, rollout and account/device eligibility before declaring delivery.
