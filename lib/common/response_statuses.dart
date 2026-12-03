const statusSuccess = 'SUCCESS';
const statusError = 'ERROR';
const statusCanceled = 'CANCELED';

// Names from 1.x, kept so code written for 1.x still compiles.
// ignore_for_file: constant_identifier_names

@Deprecated('Use statusSuccess')
const STATUS_SUCCESS = statusSuccess;
@Deprecated('Use statusError')
const STATUS_ERROR = statusError;
@Deprecated('Use statusCanceled')
const STATUS_CANCELED = statusCanceled;
