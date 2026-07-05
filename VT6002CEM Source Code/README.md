
⸻

1. Install Flutter SDK

Check version:

flutter --version

If not installed:

Download Flutter SDK:

https://docs.flutter.dev/get-started/install

For Mac:

brew install flutter

Then:

flutter doctor

⸻

2. Install Android Studio

Install:

* Android Studio
* Android SDK
* Android SDK Platform Tools
* Android Emulator
* Android SDK Build Tools

⸻

3. Create Android Emulator

Open:

Android Studio
→ Device Manager
→ Create Device

Example:

Pixel 7
API 35 or API 36

⸻



6. Packages you currently use

Your project should at least contain:

dependencies:
flutter:
sdk: flutter
flutter_gen_ai_chat_ui: ^2.14.0
http: ^1.2.0
shared_preferences: ^2.2.2
image_picker: ^1.1.2

If missing:

flutter pub add http
flutter pub add shared_preferences
flutter pub add image_picker
flutter pub add flutter_gen_ai_chat_ui

⸻




9. Android build versions

You already encountered this.

On a new machine:

settings.gradle.kts

id("com.android.application")
version "8.9.1"
apply false

⸻

gradle-wrapper.properties

distributionUrl=https://services.gradle.org/distributions/gradle-8.11.1-all.zip

⸻

10. Run the app

Check device:

flutter devices

Example:

emulator-5554

Run:

flutter run -d emulator-5554

Or

flutter run -d chrome
⸻














































































