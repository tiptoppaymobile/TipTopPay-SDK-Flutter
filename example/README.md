# tiptoppay_sdk_example

Demonstrates how to use the tiptoppay_sdk plugin: card payment with 3-D Secure, Apple Pay and Google Pay.

## Running

```bash
flutter pub get
flutter run
```

Requires Flutter 3.44.9 (see the root README for platform requirements). The iOS app targets iOS 15.0,
the lowest deployment target Xcode 27 builds.

Test merchant credentials are in `lib/constants.dart`. For Apple Pay, replace `merchant.com.YOURDOMAIN`
in `lib/screens/checkout_bloc.dart` with your Apple Pay merchant id.

## Tests

```bash
flutter test                   # bloc and widget tests
flutter test integration_test  # on a device or simulator
```
