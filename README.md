# Music Player (Flutter, offline/local files)

A simple, clean offline music player: scans your phone's music library, lets you
search, play, pause, skip, seek, shuffle, and repeat.

## What's included
- `lib/` — full Flutter app source code
- `.github/workflows/build-apk.yml` — a GitHub Actions workflow that **automatically
  builds a ready-to-install `.apk` file for you** every time you push this code to GitHub

---

## Option A (recommended, no computer setup needed): Get the APK via GitHub

1. Create a free account at https://github.com if you don't have one.
2. Create a new **public or private repository** (e.g. `my-music-player`).
3. Upload all the files in this folder to that repository
   (drag-and-drop on the GitHub website works fine, or use `git push` if you're
   comfortable with git).
4. Go to the **Actions** tab of your repository. A workflow called
   **"Build Android APK"** will run automatically (takes ~3-5 minutes).
5. When it finishes (green checkmark), click into that workflow run, scroll to
   **Artifacts**, and download **music-player-apk.zip**.
6. Unzip it — inside is `app-release.apk`.
7. Transfer that `.apk` to your Android phone (via USB, email, Google Drive, etc.)
   and tap it to install. You may need to allow **"Install unknown apps"** for
   the app you used to open the file (Android will prompt you automatically).

That's it — no Android Studio, no SDK installation required on your side.

---

## Option B: Build it yourself locally with Android Studio / Flutter

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Open a terminal in this project folder and run:
   ```
   flutter create --platforms=android .
   flutter pub get
   flutter build apk --release
   ```
3. The APK will be at:
   `build/app/outputs/flutter-apk/app-release.apk`
4. Copy it to your phone and install as described above.

---

## Notes
- The app requests permission to read audio files on first launch (Android's
  standard "Allow access to music and audio" prompt).
- It scans your entire device for playable audio files longer than 15 seconds
  (filters out short notification/system sounds).
- Minimum supported Android version: Android 6.0 (API 23)+, works well up
  through the latest Android versions including the scoped-storage/media
  permission model on Android 13+.
- If you want to change the app name or icon, that's done in
  `android/app/src/main/AndroidManifest.xml` (label) and
  `android/app/src/main/res/mipmap-*` (icon) after `flutter create` generates them —
  happy to help with a custom icon if you'd like one.
