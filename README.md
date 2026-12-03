# TipTopPay SDK for Flutter

A Flutter plugin for integrating TipTopPay payments in Android and iOS applications.

Documentation: <https://developers.tiptoppay.kz/#flutter>

## Supports

- [X] Check the validity of the card's parameters.
- [X] Generate card cryptogram packet.
- [X] Show 3ds dialog.
- [X] Apple Pay (iOS).
- [X] Google Pay (Android).

## Requirements

| | Minimum |
|---|---|
| Flutter | 3.32 (tested on 3.44.9) |
| Dart | 3.8 |
| iOS | 13.0 |
| Android | API 23 (Android 6.0), compileSdk 35 |
| Android Gradle Plugin | 8.6 or 9.x |
| Kotlin | 2.x |
| Java | 17 |

Xcode 27 builds iOS deployment targets from 15.0 only. If your app targets a lower iOS version,
raise it to 15.0 in `ios/Podfile` and in the Runner target, or see how the
[example app](example/ios/Podfile) raises it for all pods in `post_install`.

## Installation

```yaml
dependencies:
  tiptoppay_sdk: ^2.0.0
```

### iOS: Swift Package Manager and CocoaPods

The plugin supports both. Flutter picks one for you:

- **Swift Package Manager** — on by default since Flutter 3.44. The plugin is linked through
  `ios/tiptoppay_sdk/Package.swift`; no Podfile is needed for it.
- **CocoaPods** — used by Flutter 3.32–3.43, and on newer versions when Swift Package Manager is
  turned off (`flutter config --no-enable-swift-package-manager`, or in your `pubspec.yaml`:
  `flutter: config: enable-swift-package-manager: false`). The plugin is linked through
  `ios/tiptoppay_sdk.podspec`.

No changes in your app are required in either case.

### Android: Kotlin Gradle Plugin and built-in Kotlin

The plugin works with AGP 8 and with AGP 9. It applies the Kotlin Gradle Plugin only when nothing
else provides Kotlin (Flutter 3.32–3.43), so it does not trigger the Flutter 3.44 warning about
plugins that apply KGP, and does not conflict with AGP 9 built-in Kotlin.

### Initializing for Android

If you want to show 3ds dialog or Google Pay on Android, make MainActivity extend `FlutterFragmentActivity` instead of `FlutterActivity`.

`android/app/src/main/.../MainActivity.kt`:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity()
```

## Usage

- Check card number validity.

```dart
final bool isValid = await TipTopPaySdk.isValidNumber(cardNumber);
```

- Check card expiry date (`MM/yy`).

```dart
final bool isValid = await TipTopPaySdk.isValidExpiryDate(expiryDate);
```

- Generate card cryptogram packet. You need your publicId from your personal account and the apiUrl (for example: `https://api.tiptoppay.kz/`).

```dart
final cryptogram = await TipTopPaySdk.createHexPacketFromData(
  cardNumber,
  expiryDate,
  cvcCode,
  publicId,
  'https://api.tiptoppay.kz/',
);
```

- Show the 3DS form and get the result of 3DS authentication.

```dart
final result = await TipTopPaySdk.show3ds(
  acsUrl,
  transactionId,
  paReq,
);

if (result != null && (result.success ?? false)) {
  // send result.md and result.paRes to your backend
}
```

## Apple Pay

- Create an instance of TipTopPayApplePay.

```dart
final applePay = TipTopPayApplePay();
```

- Check whether Apple Pay is available on this device and can process payment requests.

```dart
final isApplePayAvailable = await applePay.isApplePayAvailable();
```

- Request payment.

```dart
final response = await applePay.requestApplePayPayment(
  merchantId: 'merchant.com.YOURDOMAIN',
  currencyCode: 'KZT',
  countryCode: 'KZ',
  products: [
    {"name": "Red apple", "price": "170"},
    {"name": "Mango", "price": "250.50"},
    {"name": "Delivery", "price": "100"},
    {"name": "Discount", "price": "-89.90"},
    {"name": "Total", "price": "430.60"},
  ],
);

if (response.isSuccess) {
  final paymentToken = response.token;
} else if (response.isCanceled) {
  // the user closed the Apple Pay sheet
}
```

Now you can use paymentToken for payment by a cryptogram.

## Google Pay

- Create an instance of TipTopPayGooglePay. Pass the Google Pay environment (test or production) into the constructor.

```dart
final googlePay = TipTopPayGooglePay(GooglePayEnvironment.production);
```

- Check whether Google Pay is available on this device and can process payment requests.

```dart
final isGooglePayAvailable = await googlePay.isGooglePayAvailable();
```

- Request payment.

```dart
final result = await googlePay.requestGooglePayPayment(
  price: '123.45',
  currencyCode: 'KZT',
  countryCode: 'KZ',
  merchantName: 'Example Merchant',
  publicId: 'test_api_00000000000000000000002',
);

if (result.isSuccess) {
  final paymentToken = result.token;
}
```

Now you can use paymentToken for payment by a cryptogram.

## Migrating from 1.x to 2.0

The Dart API (`TipTopPaySdk`, `TipTopPayApplePay`, `TipTopPayGooglePay`) is unchanged. The major version
reflects the new minimum platform requirements:

- Flutter 3.32 / Dart 3.8 or newer.
- iOS 13.0 or newer (was 9.0 in the podspec).
- Android minSdk 23 (was 21; required by play-services-wallet), compileSdk 35, Android Gradle Plugin 8.6+ and Java 17.
  Apps created with Flutter 3.32 have `minSdk = flutter.minSdkVersion` (21): set it to 23 in
  `android/app/build.gradle(.kts)`. Apps created with Flutter 3.35+ already use 24.

## Development

```bash
flutter pub get
flutter analyze
flutter test
cd example && flutter test
```

Native Android unit tests, after building the example app once:

```bash
cd example/android && ./gradlew :tiptoppay_sdk:testDebugUnitTest
```

The example app builds iOS through CocoaPods: Flutter 3.44 cannot build a plugin's own example app
with Swift Package Manager when the repository folder name differs from the plugin name
(fixed in Flutter 3.50). CI checks Swift Package Manager with a separate app.

Integration tests run on a device or simulator:

```bash
cd example && flutter test integration_test
```
