import 'package:flutter/services.dart';

import 'response_statuses.dart';

class ApplePayResponse {
  final String status;
  final String? token;
  final String? errorMessage;

  ApplePayResponse(this.status, this.token, {this.errorMessage});

  ApplePayResponse.fromResult(String result)
      : status = statusSuccess,
        token = result,
        errorMessage = null;

  ApplePayResponse.fromPlatformException(PlatformException exception)
      : status =
  exception.code == statusCanceled ? statusCanceled : statusError,
        token = null,
        errorMessage = exception.message;

  ApplePayResponse.fromException()
      : status = statusError,
        token = null,
        errorMessage = null;

  /// True if token was obtained successfully
  bool get isSuccess => status == statusSuccess;

  /// True if there was an error while receiving the token
  bool get isError => status == statusError;

  /// True if Apple Pay dialog was canceled
  bool get isCanceled => status == statusCanceled;
}