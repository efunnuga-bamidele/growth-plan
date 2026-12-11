# Growth Plan

Dele's personal growth plan.

The app itself is a single offline HTML/JavaScript page, `app/assets/index.html`, shown full screen by a small Android WebView wrapper (`app/src/`).

## Try it in a browser
Open `app/assets/index.html` in any browser. Nothing needs installing.

## Build the Android app
- **On GitHub:** every push to `main` builds the APK. Download it from the run's *Artifacts* in the **Actions** tab.
- **On your own machine:** with the Android SDK (`ANDROID_HOME`) and JDK 17 installed, run `./build.sh`. The APK appears in `dist/`.

## Signing
Android only installs an update over an app signed with the same key. Without a key, builds use a throwaway development key, so the first install of a GitHub build needs the old app uninstalled first. To keep one key for every build, add these repository secrets: `SIGNING_KEYSTORE_B64` (your .jks, base64), `SIGNING_ALIAS` and `SIGNING_PASSWORD`. Keystores are never committed (see `.gitignore`).

## Source
Recovered on 11 Dec 2026 from the last released APK (package `com.dele.growplan`, version 1.4), after the original project folder was lost with a reformatted laptop. The web app is the original, unchanged; the Android wrapper was rewritten to match it.
