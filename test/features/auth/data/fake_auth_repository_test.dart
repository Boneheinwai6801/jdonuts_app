import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/features/auth/data/fake_auth_repository.dart';
import 'package:jdonuts_app/features/auth/data/session_store.dart';

class MemoryStore implements SessionStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  test('locks after three wrong codes and resend resets the lock', () async {
    final repository = FakeAuthRepository(MemoryStore(), delay: Duration.zero);
    await repository.sendOtp('+95912345678');
    for (var i = 0; i < 3; i++) {
      expect(
        (await repository.verifyOtp(
          phoneE164: '+95912345678',
          code: '000000',
        )).isSuccess,
        isFalse,
      );
    }
    final locked = await repository.verifyOtp(
      phoneE164: '+95912345678',
      code: '123456',
    );
    expect(
      (locked as Err<void>).failure,
      isA<AuthFailure>().having(
        (f) => f.reason,
        'reason',
        AuthFailureReason.otpLocked,
      ),
    );
    await repository.sendOtp('+95912345678');
    expect(
      (await repository.verifyOtp(
        phoneE164: '+95912345678',
        code: '123456',
      )).isSuccess,
      isTrue,
    );
  });

  test(
    'registration and session persist across repository instances',
    () async {
      final store = MemoryStore();
      final first = FakeAuthRepository(store, delay: Duration.zero);
      await first.sendOtp('+95912345678');
      await first.verifyOtp(phoneE164: '+95912345678', code: '123456');
      expect(
        (await first.register(
          phoneE164: '+95912345678',
          firstName: 'A',
          lastName: '',
          dateOfBirth: DateTime(2000),
        )).isSuccess,
        isTrue,
      );
      final second = FakeAuthRepository(store, delay: Duration.zero);
      expect((await second.hasActiveSession() as Success<bool>).value, isTrue);
      expect(
        (await second.isPhoneRegistered('+95912345678') as Success<bool>).value,
        isTrue,
      );
      await second.logOut();
      expect((await first.hasActiveSession() as Success<bool>).value, isFalse);
    },
  );
}
