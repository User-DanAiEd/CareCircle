# CareCircle: The Prototype

A community-building app prototype intended to connect volunteers to community-based events to help local businesses or shared resources. Developed as part of a mobile application development collaboration project.

## Prerequisites

Before running the application, ensure you have the following installed:

- Git installed and available in your terminal.
- Flutter SDK (stable channel) installed and added to your `PATH`.
- [Google Antigravity](https://antigravity.google/) IDE installed for project development and code editing.
- Android Studio with the Android SDK and an Android emulator, or a connected Android device with USB debugging enabled.
- An iOS simulator or device is supported only when developing on macOS.

If this repository includes a Java/MySQL backend, install and configure those separately using the backend's instructions. `flutter pub get` only fetches Dart/Flutter packages; it does not install or configure MySQL.

## Try the Web Demo in GitHub Codespaces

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

## Setup Using Google Antigravity

### 1. Clone the Repository

If you have not downloaded the repository yet, open a terminal and run the following commands, replacing `OWNER` and `REPOSITORY` with the actual GitHub account or organization and repository name:

```powershell
git clone https://github.com/OWNER/REPOSITORY.git
cd REPOSITORY
```

Alternatively, if you already have the project downloaded, you can skip this step.

### 2. Open the Project in Google Antigravity

1. Launch **Google Antigravity**.
2. Create a new project or workspace.
3. Select **Add Folder** and locate your cloned CareCircle repository.
4. Open the project folder containing `pubspec.yaml`.
5. Allow Antigravity to access the project directory if prompted.

You should now be able to browse, edit, and manage your Flutter project files directly in Antigravity.

### 3. Open the Integrated Terminal

Open the integrated terminal in Antigravity, or use an external terminal opened at the CareCircle project root directory.

Make sure the terminal is in the directory containing `pubspec.yaml`.

### 4. Install Flutter Dependencies

Run the following command to download the required Flutter and Dart packages:

```powershell
flutter pub get
```

Wait for the dependencies to finish installing before proceeding.

### 5. Check Available Devices

To check whether your Android emulator or connected device is detected, run:

```powershell
flutter devices
```

If you are using an Android emulator, start it through Android Studio's Device Manager before proceeding.

### 6. Launch the Application

Once your device is ready, run:

```powershell
flutter run
```

Flutter will build and launch the CareCircle application on the selected device.

If multiple devices are available, Flutter may prompt you to select a target device.

## Troubleshooting

If you encounter problems while launching the application, try the following:

**Flutter command not recognised**

Ensure that the Flutter SDK is installed correctly and its `bin` directory has been added to your system's `PATH`.

**Dependencies or package errors**

Run the following commands:

```powershell
flutter clean
flutter pub get
```

**Android device or emulator not detected**

Check that your Android emulator is running or that your physical device has USB debugging enabled. Then run:

```powershell
flutter devices
flutter doctor
```

**Application fails to launch**

Check the error messages in the terminal and verify that all required dependencies, SDKs, and project configurations are installed correctly.

For additional Flutter setup guidance, refer to the [official Flutter documentation](https://docs.flutter.dev/get-started/install).
