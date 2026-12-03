import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:tiptoppay_sdk/common/cryptogram.dart';
import 'package:tiptoppay_sdk/common/three_ds_response.dart';
import 'package:tiptoppay_sdk/tiptoppay_sdk.dart';
import 'package:tiptoppay_sdk/tiptoppay_sdk_method_channel.dart';
import 'package:tiptoppay_sdk/tiptoppay_sdk_platform_interface.dart';

class MockTiptoppaySdkPlatform with MockPlatformInterfaceMixin implements TiptoppaySdkPlatform {
  final calls = <String>[];

  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<bool> isValidNumber(String cardNumber) async {
    calls.add('isValidNumber:$cardNumber');
    return true;
  }

  @override
  Future<bool> isValidExpiryDate(String expiryDate) async {
    calls.add('isValidExpiryDate:$expiryDate');
    return false;
  }

  @override
  Future<Cryptogram?> cardCryptogram(String cardNumber, String cardDate, String cardCVC, String publicId) async {
    calls.add('cardCryptogram:$cardNumber:$cardDate:$cardCVC:$publicId');
    return Cryptogram('card', null);
  }

  @override
  Future<Cryptogram?> createHexPacketFromData(
    String cardNumber,
    String cardDate,
    String cardCVC,
    String publicId,
    String apiUrl,
  ) async {
    calls.add('createHexPacketFromData:$cardNumber:$cardDate:$cardCVC:$publicId:$apiUrl');
    return Cryptogram('hex', null);
  }

  @override
  Future<ThreeDsResponse?> show3ds(String acsUrl, String transactionId, String paReq) async {
    calls.add('show3ds:$acsUrl:$transactionId:$paReq');
    return ThreeDsResponse(success: true, md: 'md', paRes: 'paRes');
  }
}

void main() {
  final TiptoppaySdkPlatform initialPlatform = TiptoppaySdkPlatform.instance;

  test('$MethodChannelTiptoppaySdk is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelTiptoppaySdk>());
  });

  group('TipTopPaySdk delegates to the platform implementation', () {
    late MockTiptoppaySdkPlatform platform;

    setUp(() {
      platform = MockTiptoppaySdkPlatform();
      TiptoppaySdkPlatform.instance = platform;
    });

    tearDown(() {
      TiptoppaySdkPlatform.instance = initialPlatform;
    });

    test('isValidNumber', () async {
      expect(await TipTopPaySdk.isValidNumber('4242'), isTrue);
      expect(platform.calls, ['isValidNumber:4242']);
    });

    test('isValidExpiryDate', () async {
      expect(await TipTopPaySdk.isValidExpiryDate('13/30'), isFalse);
      expect(platform.calls, ['isValidExpiryDate:13/30']);
    });

    test('cardCryptogram', () async {
      final cryptogram = await TipTopPaySdk.cardCryptogram('4242', '12/30', '123', 'pk');

      expect(cryptogram?.cryptogram, 'card');
      expect(platform.calls, ['cardCryptogram:4242:12/30:123:pk']);
    });

    test('createHexPacketFromData', () async {
      final cryptogram = await TipTopPaySdk.createHexPacketFromData('4242', '12/30', '123', 'pk', 'https://api');

      expect(cryptogram?.cryptogram, 'hex');
      expect(platform.calls, ['createHexPacketFromData:4242:12/30:123:pk:https://api']);
    });

    test('show3ds', () async {
      final response = await TipTopPaySdk.show3ds('https://acs', '100', 'pareq');

      expect(response?.success, isTrue);
      expect(platform.calls, ['show3ds:https://acs:100:pareq']);
    });
  });
}
