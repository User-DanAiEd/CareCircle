# CareCircle: The Prototype

A community-building app prototype intended to connect caregivers with elderly family members, and potentially support local businesses or shared resources. Developed as part of a mobile application development collaboration project.

## Prerequisites

- Git installed and available in your terminal.
- Flutter SDK (stable channel) installed and added to your `PATH`.
- VS Code with the Flutter and Dart extensions, or Android Studio with the Flutter and Dart plugins.
- Android Studio's Android SDK and an Android emulator, or a connected Android device with USB debugging enabled.
- An iOS simulator or device is supported only when developing on macOS.

If this repository includes a Java/MySQL backend, install and configure those separately using the backend's instructions. `flutter pub get` only fetches Dart/Flutter packages; it does not install or configure MySQL.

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
