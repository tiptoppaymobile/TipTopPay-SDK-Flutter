## 2.0.1

* Fix test

## 2.0.0

Breaking: new minimum platform requirements. The public Dart API is unchanged.

* Flutter 3.44.9 support; minimum Flutter 3.32 / Dart 3.8.
* iOS: Swift Package Manager support (`ios/tiptoppay_sdk/Package.swift`). CocoaPods support is kept;
  both build the same sources, moved to `ios/tiptoppay_sdk/Sources/tiptoppay_sdk`.
* iOS: minimum iOS 13.0 (was 9.0); podspec metadata filled in (version, summary, author, homepage, license).
* iOS: fixed a crash when showing 3-D Secure or Apple Pay in apps that use the UIScene lifecycle
  (default since Flutter 3.44): the presenting view controller is now resolved at call time.
* iOS: Apple Pay result is reported once; previously a successful payment was followed by an extra `CANCELED` reply.
* iOS: removed logging of 3-D Secure `PaRes`.
* Android: Android Gradle Plugin 8.13.2, Gradle 8.14.4, Kotlin 2.3.20, compileSdk 35, minSdk 23 (was 21).
* Android: AGP 9 support. The Kotlin Gradle Plugin is applied only when nothing else provides Kotlin,
  which removes the Flutter 3.44 "plugins that apply KGP" warning; `kotlinOptions` replaced by `kotlin { compilerOptions }`.
* Android: updated native libraries: androidx.core 1.16.0, androidx.fragment 1.8.9,
  play-services-wallet 19.5.0, gson 2.13.2, jsoup 1.21.2.
* Network requests are logged in debug builds only.
* Status constants renamed to `statusSuccess`, `statusError`, `statusCanceled`; the 1.x names
  (`STATUS_SUCCESS`, `STATUS_ERROR`, `STATUS_CANCELED`) still work and are deprecated.
* Updated dependencies: dio ^5.9.0, plugin_platform_interface ^2.1.8, flutter_lints ^6.0.0.
* Example app: flutter_bloc 9, equatable 3, loading_overlay 0.7, iOS 15.0; fixed field validation
  errors that were never cleared and a command subscription that crashed on dispose; the Google Pay
  button no longer references a missing SVG asset, so flutter_svg was removed from the example. The example no longer contains an API secret:
  the payment requests it makes need only the public ID.
* Unit tests for the method channel, payment responses and the native card checks; GitHub Actions CI
  with iOS builds through both CocoaPods and Swift Package Manager.

## 1.0.4

* Update Flutter (3.35)

## 1.0.3

* Update Flutter
