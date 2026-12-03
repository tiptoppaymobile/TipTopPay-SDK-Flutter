// Integration tests run in a full Flutter application, so they reach the native
// (Android/iOS) side of the plugin, unlike the Dart unit tests.
//
// Run on a device or simulator: flutter test integration_test

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:tiptoppay_sdk/tiptoppay_sdk.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('validates card number on the native side', (WidgetTester tester) async {
    expect(await TipTopPaySdk.isValidNumber('4242424242424242'), isTrue);
    expect(await TipTopPaySdk.isValidNumber('4242424242424241'), isFalse);
  });

  testWidgets('validates expiry date month on the native side', (WidgetTester tester) async {
    expect(await TipTopPaySdk.isValidExpiryDate('12/30'), isTrue);
    expect(await TipTopPaySdk.isValidExpiryDate('13/30'), isFalse);
  });
}
