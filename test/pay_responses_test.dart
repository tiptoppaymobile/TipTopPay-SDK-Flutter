import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiptoppay_sdk/common/apple_pay_response.dart';
import 'package:tiptoppay_sdk/common/google_pay_response.dart';
import 'package:tiptoppay_sdk/common/response_statuses.dart';

void main() {
  group('GooglePayResponse', () {
    test('parses a successful native result and exposes the token', () {
      final response = GooglePayResponse.fromMap({
        'status': statusSuccess,
        'result':
            '{"paymentMethodData":{"tokenizationData":{"token":"google-token"}}}',
      });

      expect(response.isSuccess, isTrue);
      expect(response.isError, isFalse);
      expect(response.token, 'google-token');
    });

    test('parses a canceled native result', () {
      final response = GooglePayResponse.fromMap({'status': statusCanceled});

      expect(response.isCanceled, isTrue);
      expect(response.result, isNull);
    });

    test('maps a platform exception to an error', () {
      final response = GooglePayResponse.fromPlatformException(
        PlatformException(code: '10', message: 'Developer error'),
      );

      expect(response.isError, isTrue);
      expect(response.errorCode, '10');
      expect(response.errorMessage, 'Developer error');
    });
  });

  group('ApplePayResponse', () {
    test('wraps a successful token', () {
      final response = ApplePayResponse.fromResult('apple-token');

      expect(response.isSuccess, isTrue);
      expect(response.token, 'apple-token');
    });

    test('maps the CANCELED platform code to a canceled response', () {
      final response = ApplePayResponse.fromPlatformException(
        PlatformException(code: statusCanceled, message: 'Payment canceled'),
      );

      expect(response.isCanceled, isTrue);
      expect(response.isError, isFalse);
    });

    test('maps any other platform code to an error', () {
      final response = ApplePayResponse.fromPlatformException(
        PlatformException(
          code: 'PK_PAYMENT_CONVERT_ERROR',
          message: "Can't convert pk payment",
        ),
      );

      expect(response.isError, isTrue);
      expect(response.errorMessage, "Can't convert pk payment");
    });
  });

  test('1.x status constant names still match the new ones', () {
    // ignore: deprecated_member_use_from_same_package
    expect(
      [STATUS_SUCCESS, STATUS_ERROR, STATUS_CANCELED],
      [statusSuccess, statusError, statusCanceled],
    );
  });
}
