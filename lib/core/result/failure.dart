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
  const new();
}

final class ValidationFailure extends Failure {
  const new(this.code);
  final ValidationCode code;
}

final class NetworkFailure extends Failure {
  const new([this.message]);
  final String? message;
}

final class StorageFailure extends Failure {
  const new([this.message]);
  final String? message;
}

final class AuthFailure extends Failure {
  const new(this.reason);
  final AuthFailureReason reason;
}

enum AuthFailureReason { phoneNotRegistered, wrongOtp, otpLocked, unknown }
