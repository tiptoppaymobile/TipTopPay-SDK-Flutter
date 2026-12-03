import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiptoppay_sdk/tiptoppay_sdk_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelTiptoppaySdk();
  const channel = MethodChannel('tiptoppay_sdk');
  final calls = <MethodCall>[];

  void mockChannel(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall call) {
        calls.add(call);
        return handler(call);
      },
    );
  }

  setUp(calls.clear);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion returns the native value', () async {
    mockChannel((_) async => '42');

    expect(await platform.getPlatformVersion(), '42');
  });

  test('isValidNumber passes the card number and returns the native result', () async {
    mockChannel((_) async => true);

    expect(await platform.isValidNumber('4242424242424242'), isTrue);
    expect(calls.single.method, 'isValidNumber');
    expect(calls.single.arguments, {'cardNumber': '4242424242424242'});
  });

  test('isValidNumber treats a null native result as invalid', () async {
    mockChannel((_) async => null);

    expect(await platform.isValidNumber('4242424242424242'), isFalse);
  });

  test('isValidExpiryDate passes the date and treats null as invalid', () async {
    mockChannel((_) async => null);

    expect(await platform.isValidExpiryDate('12/30'), isFalse);
    expect(calls.single.method, 'isValidExpiryDate');
    expect(calls.single.arguments, {'expiryDate': '12/30'});
  });

  test('cardCryptogram maps the native response', () async {
    mockChannel((_) async => {'cryptogram': 'packet', 'error': null});

    final cryptogram = await platform.cardCryptogram('4242424242424242', '12/30', '123', 'pk_test');

    expect(cryptogram?.cryptogram, 'packet');
    expect(cryptogram?.error, isNull);
    expect(calls.single.method, 'cardCryptogram');
    expect(calls.single.arguments, {
      'cardNumber': '4242424242424242',
      'cardDate': '12/30',
      'cardCVC': '123',
      'publicId': 'pk_test',
    });
  });

  test('show3ds returns md and paRes on success', () async {
    mockChannel((_) async => {'md': 'md-value', 'paRes': 'pares-value'});

    final response = await platform.show3ds('https://acs.example', '100', 'pareq');

    expect(response?.success, isTrue);
    expect(response?.md, 'md-value');
    expect(response?.paRes, 'pares-value');
    expect(calls.single.arguments, {
      'acsUrl': 'https://acs.example',
      'transactionId': '100',
      'paReq': 'pareq',
    });
  });

  test('show3ds returns null when the dialog is closed without a result', () async {
    mockChannel((_) async => null);

    expect(await platform.show3ds('https://acs.example', '100', 'pareq'), isNull);
  });

  test('show3ds maps a native error to an unsuccessful response', () async {
    mockChannel((_) async => throw PlatformException(code: 'AuthorizationFailed', message: 'authorizationFailed'));

    final response = await platform.show3ds('https://acs.example', '100', 'pareq');

    expect(response?.success, isFalse);
    expect(response?.error, 'authorizationFailed');
  });
}
