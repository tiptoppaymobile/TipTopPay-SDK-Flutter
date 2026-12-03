import 'package:tiptoppay_sdk_example/models/transaction.dart';
import 'package:equatable/equatable.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();
  @override
  List<Object> get props => [];
}

class PayButtonPressed extends CheckoutEvent {
  final String cardNumber;
  final String expiryDate;
  final String cvcCode;

  const PayButtonPressed({required this.cardNumber, required this.expiryDate, required this.cvcCode});
}

class Init extends CheckoutEvent {}

class Auth extends CheckoutEvent {
  final String cryptogram;
  final String amount;

  const Auth(this.cryptogram, this.amount);
}

class Charge extends CheckoutEvent {
  final String token;
  final String amount;

  const Charge(this.token, this.amount);
}

class Show3DS extends CheckoutEvent {
  final Transaction transaction;

  const Show3DS(this.transaction);
}

class Post3DS extends CheckoutEvent {
  final String md;
  final String paRes;

  const Post3DS(this.md, this.paRes);
}

class GooglePayPressed extends CheckoutEvent {

}

class ApplePayPressed extends CheckoutEvent {

}