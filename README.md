# Dhanerams Fashions — OPPO Android Demo

This is a non-commercial Flutter demo prototype. It does not create accounts, transmit personal data, accept orders, process payments, register real sellers, or connect to a backend.

## Included
- Maroon, gold and ivory branding
- English / Telugu toggle
- Home and category navigation
- Sample clothing catalogue and search
- Product detail preview and size chips
- Animated product cards and page transitions
- Persistent local wishlist and demo cart
- Hero-style product detail previews
- Local demo cart (checkout disabled)
- Seller portal information preview
- Admin dashboard with illustrative sample figures
- Persistent demo banner

## Run on your OPPO phone
You need a computer (Windows/macOS/Linux) with Flutter SDK and Android Studio:
1. Extract this ZIP.
2. Open a terminal in the extracted project folder.
3. Run `flutter doctor` and resolve Android toolchain issues.
4. Run `flutter pub get`.
5. Connect the OPPO phone by USB, enable Developer options and USB debugging, then authorize the computer on the phone.
6. Run `flutter devices` to confirm the phone is detected.
7. Run `flutter run` to install and launch the demo.

## Build an APK
Run:
```bash
flutter build apk --release
```
The APK is normally created at:
`build/app/outputs/flutter-apk/app-release.apk`

To copy to the phone, use USB transfer or a trusted local file transfer method. Only install APKs you built or trust.

## Important
This source package has not been compiled or tested in this environment because Flutter/Dart SDK is not installed here. Treat it as a development prototype until it is built and tested on the OPPO device. Product illustrations use icons rather than real product photography. The logo asset is included for later integration into the splash/header.
