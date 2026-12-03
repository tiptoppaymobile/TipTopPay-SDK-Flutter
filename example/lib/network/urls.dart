import 'package:tiptoppay_sdk_example/constants.dart';

abstract class Url {
  static String get apiUrl => Constants.apiUrl;

  static String get publicKey => 'payments/publickey';

  static String get authUrl => 'payments/cards/auth';

  static String get chargeUrl => 'payments/cards/charge';

  static String get post3ds => 'payments/cards/post3ds';
}