# CareCircle: The Prototype

A community-building app prototype intended to connect caregivers with elderly family members, and potentially support local businesses or shared resources. Developed as part of a mobile application development collaboration project.

## Prerequisites

- Git installed and available in your terminal.
- Flutter SDK (stable channel) installed and added to your `PATH`.
- VS Code with the Flutter and Dart extensions, or Android Studio with the Flutter and Dart plugins.
- Android Studio's Android SDK and an Android emulator, or a connected Android device with USB debugging enabled.
- An iOS simulator or device is supported only when developing on macOS.

If this repository includes a Java/MySQL backend, install and configure those separately using the backend's instructions. `flutter pub get` only fetches Dart/Flutter packages; it does not install or configure MySQL.

## Try the web demo in GitHub Codespaces

You can run the web version without installing Flutter or downloading the project onto your computer. GitHub checks the repository out into a cloud Codespace; the app runs there and opens in your browser. You will need permission to access this repository and an available Codespaces quota.

1. On the repository page, select **Code** → **Codespaces** → **Create codespace on main**.
2. In the Codespace terminal, install the Flutter stable SDK. This downloads Flutter into the Codespace, not onto your computer:

   ```bash
   git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$HOME/flutter"
   echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
   export PATH="$HOME/flutter/bin:$PATH"
   flutter config --enable-web
   flutter doctor
   ```

   `flutter doctor` may report that Android or iOS tooling is missing; that is expected when you are only running the web demo.

3. This repository does not include its generated `lib/firebase_options.dart`. For a demo using local browser storage, copy the example and add the indicated flag inside `DefaultFirebaseOptions`:

   ```bash
   cp lib/firebase_options.dart.example lib/firebase_options.dart
   ```

   Add this line inside the `DefaultFirebaseOptions` class in `lib/firebase_options.dart`:

   ```dart
   static const bool isConfigured = false;
   ```

   This disables Firebase initialization. The file is ignored by Git and does not need to be committed.

4. Fetch packages and start the web server on a Codespaces-forwarded port:

   ```bash
   flutter pub get
   flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
   ```

5. In the **Ports** tab, open port **8080** in your browser. On the login screen, select **Continue in Demo Mode (Web / Local Test)**.

Demo-mode changes are stored in that browser only; they are not shared with other people viewing the demo. To stop the app, press `q` in the terminal running `flutter run`.

For Firebase-backed data rather than the local demo, configure Firebase for web with FlutterFire and provide a valid `lib/firebase_options.dart`. The current database rules in `database.rules.json` expired in June 2025 and must be updated before Realtime Database access will work.

## Setup

### Clone the repository

In VS Code, open the Command Palette (`Ctrl+Shift+P`), choose **Git: Clone**, paste the repository's full GitHub URL, then choose a parent folder for the clone and open the cloned project.

Or run these commands in a terminal, replacing `OWNER` and `REPOSITORY` with the actual GitHub account or organization and repository name:

```powershell
git clone https://github.com/OWNER/REPOSITORY.git
cd REPOSITORY
```

### Install packages and run

From the cloned repository's root folder (the one containing `pubspec.yaml`), run:

```powershell
flutter pub get
flutter devices
flutter run
```

Select or start an Android emulator before running `flutter run`. If Flutter reports that a device is unavailable, check the emulator or device connection and run `flutter devices` again.
