import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';

const int maxNameLength = 50;
// Letters + combining marks (Myanmar vowel signs are marks) + spaces. No digits.
final RegExp _allowed = RegExp(r'^[\p{L}\p{M} ]+$', unicode: true);

Result<String> _check(String input) {
  final value = input.trim();
  if (value.length > maxNameLength || !_allowed.hasMatch(value)) {
    return const Err(ValidationFailure(ValidationCode.nameInvalid));
  }
  return Success(value);
}

/// Required, 1-50 chars after trimming.
Result<String> validateFirstName(String input) {
  if (input.trim().isEmpty) {
    return const Err(ValidationFailure(ValidationCode.nameRequired));
  }
  return _check(input);
}

/// Optional: empty is valid. Same character rules otherwise.
Result<String> validateLastName(String input) {
  if (input.trim().isEmpty) return const Success('');
  return _check(input);
}
