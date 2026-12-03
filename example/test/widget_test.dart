import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiptoppay_sdk_example/main.dart';

void main() {
  const channel = MethodChannel('tiptoppay_sdk');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall call) async => false,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('renders the checkout form', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Expire Date'), findsOneWidget);
    expect(find.text('CVC'), findsOneWidget);
  });
}
