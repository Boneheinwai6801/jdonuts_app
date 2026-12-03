import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';

const int otpLength = 6;
const int maxOtpAttempts = 3;
final RegExp _sixDigits = RegExp(r'^\d{6}$');

/// Format check only. Whether the code is *correct* is the repository's job.
Result<String> validateOtpFormat(String input) {
  if (!_sixDigits.hasMatch(input)) {
    return const Err(ValidationFailure(ValidationCode.otpInvalid));
  }
  return Success(input);
}
