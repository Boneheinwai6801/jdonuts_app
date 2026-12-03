import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/features/auth/domain/validators/dob_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/name_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/otp_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/phone_validator.dart';

ValidationCode? codeOf<T>(Result<T> r) => switch (r) {
      Err<T>(failure: final ValidationFailure f) => f.code,
      _ => null,
    };

void main() {
  group('validatePhone', () {
    test('strips leading zero and adds +95', () {
      final r = validatePhone('09254135592');
      expect((r as Success<String>).value, '+959254135592');
    });
    test('ignores spaces and dashes', () {
      final r = validatePhone('09 254-135 592');
      expect((r as Success<String>).value, '+959254135592');
    });
    test('rejects empty input', () {
      expect(codeOf(validatePhone('')), ValidationCode.phoneEmpty);
    });
    test('rejects numbers not starting with 9', () {
      expect(codeOf(validatePhone('0812345678')), ValidationCode.phoneInvalid);
    });
    test('rejects too short and too long numbers', () {
      expect(codeOf(validatePhone('0912345')), ValidationCode.phoneInvalid);
      expect(
        codeOf(validatePhone('091234567890')),
        ValidationCode.phoneInvalid,
      );
    });
  });

  group('validateOtpFormat', () {
    test('accepts exactly six digits', () {
      expect(validateOtpFormat('123456').isSuccess, isTrue);
    });
    test('rejects short, long and non-numeric codes', () {
      expect(validateOtpFormat('12345').isSuccess, isFalse);
      expect(validateOtpFormat('1234567').isSuccess, isFalse);
      expect(validateOtpFormat('12a456').isSuccess, isFalse);
    });
  });

  group('name validators', () {
    test('first name is required', () {
      expect(codeOf(validateFirstName('   ')), ValidationCode.nameRequired);
    });
    test('trims and accepts letters and spaces', () {
      final r = validateFirstName('  Ye Min ');
      expect((r as Success<String>).value, 'Ye Min');
    });
    test('accepts Myanmar script', () {
      expect(validateFirstName('မောင်မောင်').isSuccess, isTrue);
    });
    test('rejects digits', () {
      expect(codeOf(validateFirstName('Ye2')), ValidationCode.nameInvalid);
    });
    test('rejects names longer than 50 characters', () {
      expect(
        codeOf(validateFirstName('a' * 51)),
        ValidationCode.nameInvalid,
      );
    });
    test('last name may be empty', () {
      expect(validateLastName('').isSuccess, isTrue);
    });
    test('last name rejects digits', () {
      expect(codeOf(validateLastName('Win9')), ValidationCode.nameInvalid);
    });
  });

  group('validateDateOfBirth', () {
    final now = DateTime(2026, 12, 3);
    Result<DateTime> check(int y, int m, int d) =>
        validateDateOfBirth(year: y, month: m, day: d, now: now);

    test('accepts a normal date', () {
      expect(check(1980, 5, 1).isSuccess, isTrue);
    });
    test('rejects 31 April', () {
      expect(codeOf(check(1990, 4, 31)), ValidationCode.dobInvalidDate);
    });
    test('accepts 29 February only in leap years', () {
      expect(check(2000, 2, 29).isSuccess, isTrue);
      expect(codeOf(check(2001, 2, 29)), ValidationCode.dobInvalidDate);
    });
    test('rejects dates in the future', () {
      expect(codeOf(check(2027, 1, 1)), ValidationCode.dobInFuture);
    });
    test('rejects users younger than the minimum age', () {
      expect(codeOf(check(2015, 1, 1)), ValidationCode.dobTooYoung);
    });
    test('accepts a user turning the minimum age today', () {
      expect(check(2013, 12, 3).isSuccess, isTrue);
    });
    test('rejects a user one day short of the minimum age', () {
      expect(codeOf(check(2013, 12, 4)), ValidationCode.dobTooYoung);
    });
  });
}
