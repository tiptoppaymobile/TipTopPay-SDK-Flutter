import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiptoppay_sdk_example/common/extended_bloc.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_bloc.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_event.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_state.dart';

const _channel = MethodChannel('tiptoppay_sdk');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late bool validNumber;
  late bool validExpiryDate;

  setUp(() {
    validNumber = true;
    validExpiryDate = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (MethodCall call) async {
        switch (call.method) {
          case 'isValidNumber':
            return validNumber;
          case 'isValidExpiryDate':
            return validExpiryDate;
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null);
  });

  test('starts with an idle state and no field errors', () async {
    final bloc = CheckoutBloc();

    expect(bloc.state, const CheckoutState());

    await bloc.close();
  });

  test('reports an invalid card number', () async {
    validNumber = false;
    final bloc = CheckoutBloc();

    bloc.add(const PayButtonPressed(cardNumber: '4242', expiryDate: '12/30', cvcCode: '123'));

    await expectLater(
      bloc.stream,
      emits(const CheckoutState(cardNumberError: 'Invalid card number')),
    );
    await bloc.close();
  });

  test('reports an invalid expiry date and clears the previous card number error', () async {
    validNumber = false;
    final bloc = CheckoutBloc();

    bloc.add(const PayButtonPressed(cardNumber: '4242', expiryDate: '12/30', cvcCode: '123'));
    await expectLater(bloc.stream, emits(const CheckoutState(cardNumberError: 'Invalid card number')));

    validNumber = true;
    validExpiryDate = false;
    bloc.add(const PayButtonPressed(cardNumber: '4242424242424242', expiryDate: '13/30', cvcCode: '123'));

    await expectLater(bloc.stream, emits(const CheckoutState(expiryDateError: 'Date invalid or expired')));
    await bloc.close();
  });

  test('reports a CVC code that is not three digits long', () async {
    final bloc = CheckoutBloc();

    bloc.add(const PayButtonPressed(cardNumber: '4242424242424242', expiryDate: '12/30', cvcCode: '12'));

    await expectLater(bloc.stream, emits(const CheckoutState(cvcError: 'Incorrect cvv code')));
    await bloc.close();
  });

  test('stops loading when the cryptogram cannot be created', () async {
    final bloc = CheckoutBloc();
    final commands = <BlocCommand>[];
    final subscription = bloc.commandsStream.listen(commands.add);

    // Valid input reaches the plugin. flutter_test answers every HTTP request with 400,
    // so the public key request fails, no cryptogram is created and loading must stop.
    bloc.add(const PayButtonPressed(cardNumber: '4242424242424242', expiryDate: '12/30', cvcCode: '123'));

    await expectLater(
      bloc.stream,
      emitsThrough(const CheckoutState(isLoading: true)),
    );
    await expectLater(bloc.stream, emitsThrough(const CheckoutState()));
    expect(commands, isEmpty);

    await subscription.cancel();
    await bloc.close();
  });
}
