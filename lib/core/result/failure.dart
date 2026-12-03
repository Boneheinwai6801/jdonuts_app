/// Reasons a validator can reject input. The UI maps each code to a
/// localized message, so the domain layer stays free of Flutter.
enum ValidationCode {
  phoneEmpty,
  phoneInvalid,
  otpInvalid,
  nameRequired,
  nameInvalid,
  dobInvalidDate,
  dobInFuture,
  dobTooYoung,
}

sealed class Failure {
  const Failure();
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.code);
  final ValidationCode code;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([this.message]);
  final String? message;
}

final class StorageFailure extends Failure {
  const StorageFailure([this.message]);
  final String? message;
}

final class AuthFailure extends Failure {
  const AuthFailure(this.reason);
  final AuthFailureReason reason;
}

enum AuthFailureReason { phoneNotRegistered, wrongOtp, otpLocked, unknown }
