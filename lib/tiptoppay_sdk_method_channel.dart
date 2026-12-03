import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tiptoppay_sdk/common/cryptogram.dart';
import 'package:tiptoppay_sdk/common/three_ds_response.dart';

import 'network/api.dart';
import 'tiptoppay_sdk_platform_interface.dart';

/// An implementation of [TiptoppaySdkPlatform] that uses method channels.
class MethodChannelTiptoppaySdk extends TiptoppaySdkPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('tiptoppay_sdk');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<bool> isValidNumber(String cardNumber) async {
    final isValid = await methodChannel.invokeMethod<bool>('isValidNumber', {'cardNumber': cardNumber});
    return isValid ?? false;
  }

  @override
  Future<bool> isValidExpiryDate(String expiryDate) async {
    final isValid = await methodChannel.invokeMethod<bool>('isValidExpiryDate', {'expiryDate': expiryDate});
    return isValid ?? false;
  }

  @override
  Future<Cryptogram?> cardCryptogram(String cardNumber, String cardDate, String cardCVC, String publicId) async {
    final dynamic arguments = await methodChannel.invokeMethod<dynamic>('cardCryptogram',
        {
          'cardNumber': cardNumber,
          'cardDate': cardDate,
          'cardCVC': cardCVC,
          'publicId': publicId
        });
    return Cryptogram(arguments['cryptogram'], arguments['error']);
  }

  @override
  Future<Cryptogram?> createHexPacketFromData(String cardNumber, String cardDate, String cardCVC, String publicId, String apiUrl) async {

    try {
      final api = Api(apiUrl);
      final publicKey = await api.publicKey();
      final dynamic arguments = await methodChannel.invokeMethod<dynamic>('createHexPacketFromData',
          {
            'cardNumber': cardNumber,
            'cardDate': cardDate,
            'cardCVC': cardCVC,
            'publicId': publicId,
            'publicKey': publicKey.key,
            'keyVersion': publicKey.version
          });
      return Cryptogram(arguments['cryptogram'], arguments['error']);
    } catch (e) {
      debugPrint("Create cryptogram error: $e");
    }
    return null;
  }

  @override
  Future<ThreeDsResponse?> show3ds(String acsUrl, String transactionId, String paReq) async {
    try {
      final dynamic arguments =
          await methodChannel.invokeMethod<dynamic>('show3ds', {
        'acsUrl': acsUrl,
        'transactionId': transactionId,
        'paReq': paReq,
      });

      if (arguments == null) {
        return null;
      } else {
        return ThreeDsResponse(
            success: true, md: arguments['md'], paRes: arguments['paRes']);
      }
    } on PlatformException catch (e) {
      return ThreeDsResponse(success: false, error: e.message);
    }
  }
}
