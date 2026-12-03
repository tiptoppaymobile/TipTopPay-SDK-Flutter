import 'package:tiptoppay_sdk/network/public_key.dart';
import 'package:tiptoppay_sdk/network/network.dart';
import 'package:tiptoppay_sdk/network/urls.dart';

class Api {
  late Network _network;

  Api(String apiUrl) {
    _network = Network(apiUrl);
  }

  Future<PublicKey> publicKey() async {

    final response = await _network.get(
      Url.publicKey,
      query: {},
      headers: {'Content-Type': 'application/json; charset=utf-8'},
    );
    return response;
  }
}
