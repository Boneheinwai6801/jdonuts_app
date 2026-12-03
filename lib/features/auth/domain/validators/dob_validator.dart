import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';

const int minimumAgeYears = 13;
const int earliestYear = 1900;

/// Validates a real calendar date that is not in the future and old enough.
/// [now] is injected so the rule is testable.
Result<DateTime> validateDateOfBirth({
  required int year,
  required int month,
  required int day,
  required DateTime now,
}) {
  final date = DateTime(year, month, day);
  final isRealDate =
      date.year == year && date.month == month && date.day == day;
  if (!isRealDate || year < earliestYear) {
    return const Err(ValidationFailure(ValidationCode.dobInvalidDate));
  }
  final today = DateTime(now.year, now.month, now.day);
  if (date.isAfter(today)) {
    return const Err(ValidationFailure(ValidationCode.dobInFuture));
  }
  if (_ageOn(today, date) < minimumAgeYears) {
    return const Err(ValidationFailure(ValidationCode.dobTooYoung));
  }
  return Success(date);
}

int _ageOn(DateTime today, DateTime birth) {
  var age = today.year - birth.year;
  final hadBirthday =
      today.month > birth.month ||
      (today.month == birth.month && today.day >= birth.day);
  if (!hadBirthday) age--;
  return age;
}
