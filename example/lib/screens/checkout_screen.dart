import 'package:tiptoppay_sdk_example/common/custom_button.dart';
import 'package:tiptoppay_sdk_example/common/extended_bloc.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_bloc.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_event.dart';
import 'package:tiptoppay_sdk_example/screens/checkout_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckoutBloc>(
      create: (context) {
        return CheckoutBloc()..add(Init());
      },
      child: const CheckoutScreenContent(),
    );
  }
}

class CheckoutScreenContent extends StatefulWidget {
  const CheckoutScreenContent({super.key});

  @override
  State<CheckoutScreenContent> createState() => _CheckoutScreenContentState();
}

class _CheckoutScreenContentState extends State<CheckoutScreenContent> {
  final cardHolderController = TextEditingController();
  final cardNumberMaskFormatter = MaskTextInputFormatter(mask: '#### #### #### ####');
  final expireDateFormatter = MaskTextInputFormatter(mask: '##/##');
  final cvcDateFormatter = MaskTextInputFormatter(mask: '###');

  void _onPayClick(BuildContext context) async {
    FocusScope.of(context).unfocus();

    final cardNumber = cardNumberMaskFormatter.getUnmaskedText();
    final expiryDate = expireDateFormatter.getMaskedText();
    final cvcCode = cvcDateFormatter.getUnmaskedText();

    final event = PayButtonPressed(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cvcCode: cvcCode,
    );

    context.read<CheckoutBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: BlocCommandsListener<CheckoutBloc>(
        listener: (context, command) {
          if (command is ShowSnackBar) {
            final snackBar = SnackBar(
              content: Text(command.message),
            );
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
          }
        },
        child: BlocBuilder<CheckoutBloc, CheckoutState>(
          builder: (context, state) {
            return LoadingOverlay(
              isLoading: state.isLoading,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total to be paid: 2 RUB.',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextField(
                        keyboardType: TextInputType.number,
                        inputFormatters: [cardNumberMaskFormatter],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Card number',
                          labelStyle: const TextStyle(color: Colors.grey),
                          border: const UnderlineInputBorder(),
                          errorText: state.cardNumberError.isEmpty ? null : state.cardNumberError,
                        ),
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              textInputAction: TextInputAction.next,
                              inputFormatters: [expireDateFormatter],
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Expire Date',
                                labelStyle: const TextStyle(color: Colors.grey),
                                border: const UnderlineInputBorder(),
                                errorText: state.expiryDateError.isEmpty ? null : state.expiryDateError,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 16,
                          ),
                          Expanded(
                            child: TextField(
                              textInputAction: TextInputAction.done,
                              inputFormatters: [cvcDateFormatter],
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'CVC',
                                labelStyle: const TextStyle(color: Colors.grey),
                                border: const UnderlineInputBorder(),
                                errorText: state.cvcError.isEmpty ? null : state.cvcError,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      CustomButton(
                        backgroundColor: Colors.green,
                        onPressed: () => _onPayClick(context),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Pay with card',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (state.isGooglePayAvailable)
                        const GooglePaySection(),
                      if (state.isApplePayAvailable)
                        const ApplePaySection(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class GooglePaySection extends StatelessWidget {
  const GooglePaySection({super.key});

  @override
  Widget build(BuildContext context) {
    return PaySection(
      CustomButton(
        backgroundColor: Colors.black,
        onPressed: () {
          context.read<CheckoutBloc>().add(GooglePayPressed());
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Pay with Google Pay',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ApplePaySection extends StatelessWidget {
  const ApplePaySection({super.key});

  @override
  Widget build(BuildContext context) {
    return PaySection(
      CustomButton(
        backgroundColor: Colors.black,
        onPressed: () {
          context.read<CheckoutBloc>().add(ApplePayPressed());
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Pay with Apple',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class PaySection extends StatelessWidget {
  final Widget payButton;

  const PaySection(this.payButton, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 16,
        ),
        const Align(
          alignment: Alignment.center,
          child: Text('or'),
        ),
        const SizedBox(
          height: 16,
        ),
        payButton
      ],
    );
  }
}
