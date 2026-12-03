import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';

const String myanmarDialCode = '+95';
final RegExp _separators = RegExp(r'[\s\-]');
final RegExp _localNumber = RegExp(r'^9\d{7,9}$');

/// Normalises a Myanmar phone number to E.164 (e.g. 09254135592 ->
/// +959254135592). Strips spaces, dashes and one leading 0.
Result<String> validatePhone(String input) {
  var digits = input.replaceAll(_separators, '');
  if (digits.isEmpty) {
    return const Err(ValidationFailure(ValidationCode.phoneEmpty));
  }
  if (digits.startsWith('0')) digits = digits.substring(1);
  if (!_localNumber.hasMatch(digits)) {
    return const Err(ValidationFailure(ValidationCode.phoneInvalid));
  }
  return Success('$myanmarDialCode$digits');
}
