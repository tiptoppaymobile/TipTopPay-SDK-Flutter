import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tiptoppay_sdk/tiptoppay_sdk.dart';
import 'package:tiptoppay_sdk/common/tiptoppay_apple_pay.dart';
import 'package:tiptoppay_sdk/common/tiptoppay_google_pay.dart';
import 'package:tiptoppay_sdk_example/common/extended_bloc.dart';
import 'package:tiptoppay_sdk_example/constants.dart';
import 'package:tiptoppay_sdk_example/network/api.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_event.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_state.dart';

class CheckoutBloc extends ExtendedBloc<CheckoutEvent, CheckoutState> {
  final api = Api();
  final googlePay = TipTopPayGooglePay(GooglePayEnvironment.test);
  final applePay = TipTopPayApplePay();

  CheckoutBloc()
      : super(const CheckoutState(isLoading: false, isGooglePayAvailable: false)) {
    on<Init>(_init);
    on<PayButtonPressed>(_onPayButtonPressed);
    on<Auth>(_auth);
    on<Show3DS>(_show3DS);
    on<Post3DS>(_post3DS);
    on<GooglePayPressed>(_googlePayPressed);
    on<ApplePayPressed>(_applePayPressed);
    on<Charge>(_charge);
  }

  Future<void> _init(Init event, Emitter<CheckoutState> emit) async {
    if (Platform.isAndroid) {
      final isGooglePayAvailable = await googlePay.isGooglePayAvailable();

      emit(state.copyWith(isGooglePayAvailable: isGooglePayAvailable, isApplePayAvailable: false));
    } else if (Platform.isIOS) {
      final isApplePayAvailable = await applePay.isApplePayAvailable();
      emit(state.copyWith(isApplePayAvailable: isApplePayAvailable, isGooglePayAvailable: false));
    }
  }

  Future<void> _onPayButtonPressed(PayButtonPressed event, Emitter<CheckoutState> emit) async {
    final isValidCardNumber = await TipTopPaySdk.isValidNumber(event.cardNumber);
    final isValidExpiryDate = await TipTopPaySdk.isValidExpiryDate(event.expiryDate);
    final isValidCvcCode = event.cvcCode.length == 3;

    if (!isValidCardNumber) {
      emit(state.copyWith(cardNumberError: 'Invalid card number', expiryDateError: '', cvcError: ''));
      return;
    } else if (!isValidExpiryDate) {
      emit(state.copyWith(cardNumberError: '', expiryDateError: 'Date invalid or expired', cvcError: ''));
      return;
    } else if (!isValidCvcCode) {
      emit(state.copyWith(cardNumberError: '', expiryDateError: '', cvcError: 'Incorrect cvv code'));
      return;
    }

    emit(state.copyWith(cardHolderError: '', cardNumberError: '', expiryDateError: '', cvcError: ''));

    try {
      emit(state.copyWith(isLoading: true));

      final cryptogram = await TipTopPaySdk.createHexPacketFromData(
        event.cardNumber,
        event.expiryDate,
        event.cvcCode,
        Constants.merchantPublicId,
        Constants.apiUrl,
      );

      emit(state.copyWith(isLoading: false));

      if (cryptogram?.cryptogram != null) {
        add(Auth(cryptogram?.cryptogram ?? "", '10'));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar("Error"));
    }
  }

  Future<void> _auth(Auth event, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final transaction = await api.auth(event.cryptogram, event.amount);
      emit(state.copyWith(isLoading: false));
      add(Show3DS(transaction));
        } catch (e) {
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar("Error"));
    }
  }

  Future<void> _show3DS(Show3DS event, Emitter<CheckoutState> emit) async {
    final transaction = event.transaction;
    final result = await TipTopPaySdk.show3ds(
      transaction.acsUrl,
      transaction.transactionId,
      transaction.paReq,
    );

    if (result != null) {
      if (result.success ?? false) {
        add(Post3DS(result.md ?? "", result.paRes ?? ""));
      } else {
        sendCommand(ShowSnackBar(result.error ?? ""));
      }
    }
  }

  Future<void> _post3DS(Post3DS event, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(isLoading: false));
    sendCommand(ShowSnackBar("3DS passed"));
  }

  Future<void> _googlePayPressed(GooglePayPressed event, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      final result = await googlePay.requestGooglePayPayment(
        price: '2.34',
        currencyCode: 'RUB',
        countryCode: 'RU',
        merchantName: Constants.merchantName,
        publicId: Constants.merchantPublicId,
      );

      emit(state.copyWith(isLoading: false));

      if (result.isSuccess) {
        final token = result.token;
        add(Charge(token ?? "", '2.34'));
      } else if (result.isError) {
        sendCommand(ShowSnackBar(result.errorDescription ?? ""));
      } else if (result.isCanceled) {
        sendCommand(ShowSnackBar('Google pay has canceled'));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar("Error"));
    }
  }

  Future<void> _applePayPressed(ApplePayPressed event, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      final result = await applePay.requestApplePayPayment(
        merchantId: 'merchant.com.YOURDOMAIN',
        currencyCode: 'RUB',
        countryCode: 'RU',
        products: [
          {"name": "Манго", "price": "650.50"}
        ],
      );

      emit(state.copyWith(isLoading: false));

      if (result.isSuccess) {
        final token = result.token;
        add(Auth(token ?? "", '650.50'));
      } else if (result.isError) {
        sendCommand(ShowSnackBar(result.errorMessage ?? ""));
      } else if (result.isCanceled) {
        sendCommand(ShowSnackBar('Apple pay has canceled'));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar("Error"));
    }
  }

  Future<void> _charge(Charge event, Emitter<CheckoutState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      final transaction = await api.charge(event.token, event.amount);
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar(transaction.cardHolderMessage ?? ""));
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      sendCommand(ShowSnackBar("Error"));
    }
  }
}
