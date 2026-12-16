# RELEASE

Use this guide when asked to prepare a Google Play bundle or bump the version for a release. Complete the version updates, signed build, short notes in chat, and Explorer step in the same task. Preserve the user's current app changes and unrelated work.

## App settings

- App directory: `quivro_mobile` (relative to this guide; paths below are relative to that app directory).
- Android package: `com.quivro.app`.
- Version: `pubspec.yaml`; update the hardcoded `vX.Y.Z` credits label in `lib/widgets/credits_dialog.dart` and existing current-version labels in the mobile `README.md`.
- Quick verifier, from the app directory: `python tool/verify_play_release.py`.
- Existing bundletool: `../outputs/tools/bundletool-all-1.18.3.jar`; the verifier also accepts `BUNDLETOOL_JAR`.
- Preserve the existing release upload key. Reject a debug-signed AAB: local release signing can fall back to the debug key when credentials are missing.
- Notes format: `en-US` (English), `hr` (Croatian), `sr` (Serbian Latin), in that order.

## Workflow

1. **Identify changes briefly.** Use the user's summary when supplied. Only if it is missing, skim the working tree and recent history against the last known release/version bump. Do not audit the whole project or invent changes.
2. **Bump the version everywhere it is active.** Follow an explicit version override. Otherwise use patch for fixes, copy/layout/usability refinements; minor for new user-facing functionality; major for breaking changes. Set `version: X.Y.Z+N` in the app's `pubspec.yaml`, with `N` above every known used code. Reuse the assigned version when retrying the same unfinished release. Update active hardcoded credits, splash/about labels, release-config mirrors, and existing current-version README labels as needed. Keep runtime version lookups; do not replace them with hardcoded strings. Leave historical records and unrelated web-app versions alone. If Play Console was not checked, briefly say the code is based on available local history.
3. **Build from the app directory in App settings.** Run `flutter build appbundle --release`; let Flutter fetch locked dependencies as needed. Keep the package/Firebase identity and existing upload key. Never print signing passwords or copy private keys. Do not upgrade dependencies or migrate toolchains as routine release cleanup.
4. **Do only quick artifact checks by default.** Confirm a fresh, nonempty AAB, the intended package/version/code, and a valid non-debug release signature. Run the existing artifact verifier in App settings when present; reuse installed tools. Do not routinely run full tests, analyzer, web builds, emulator/device checks, or broad audits. Add only a targeted check needed to resolve a build/version/signing problem, or testing the user explicitly requests. Do not report an old bundle as a successful new build.
5. **Keep the default build output.** Leave `build/app/outputs/bundle/release/app-release.aab` in the app directory. Do not make versioned copies, extra export folders, per-release Markdown records, saved notes files, checksums files, or changelogs unless requested. Preserve existing historical files.
6. **Open Explorer before replying: mandatory final action.** After the build and quick checks succeed, run this from the app directory:

   ```powershell
   $releaseBundle = (Resolve-Path -LiteralPath 'build/app/outputs/bundle/release/app-release.aab').Path
   Start-Process -FilePath explorer.exe -ArgumentList ('/select,"{0}"' -f $releaseBundle) -WindowStyle Normal
   ```

   Execute the command; do not merely print it. In Codex, use approved interactive/outside-sandbox execution (`sandbox_permissions: require_escalated`) for this visible desktop launch. A restricted launch returning exit code 0 does not establish that a window appeared. Confirm the target folder and selected bundle when desktop inspection is available. If approval or desktop access blocks the launch, report that blocker instead of claiming Explorer opened.
7. **Reply briefly, in chat only.** Give the version/code, a clickable absolute AAB link, a short descriptive release title followed by the version in its own copyable block, and all localized notes in one tagged copyable block. Use the app's note format in App settings, or the user's supplied Console template. Mention only a material blocker or failed check; do not give a testing/documentation report. Preparing a bundle does not authorize uploading or publishing it.

## Notes style

Keep notes broad, short and user-facing: usually one sentence or one to three short bullets per language, comfortably below 500 characters. Mention a new feature at a high level; group minor refinements together. No implementation details, control-by-control explanations, storage behavior, exact dimensions, or exhaustive lists.

Examples:

- Layout/spacing changes: "Improved usability on some screens."
- New filtering: "Added collection filters."
- Several small fixes: "General fixes and improvements."

The release title should be similarly short, such as `Usability Improvements - X.Y.Z`. Provide notes in chat, not a file. Translated notes do not imply new in-app languages. Do not claim an upload, publication or device test that did not happen.
