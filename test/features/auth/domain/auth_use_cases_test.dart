import 'package:flutter_test/flutter_test.dart';
import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/features/auth/domain/auth_repository.dart';
import 'package:jdonuts_app/features/auth/domain/use_cases/auth_use_cases.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late MockAuthRepository repository;
  setUp(() => repository = MockAuthRepository());

  test('send and verify delegate to repository', () async {
    when(() => repository.sendOtp('phone'))
        .thenAnswer((_) async => const Success(null));
    when(() => repository.verifyOtp(phoneE164: 'phone', code: '123456'))
        .thenAnswer((_) async => const Success(null));
    expect((await SendOtp(repository)('phone')).isSuccess, isTrue);
    expect((await VerifyOtp(repository)('phone', '123456')).isSuccess, isTrue);
    verify(() => repository.sendOtp('phone')).called(1);
    verify(() => repository.verifyOtp(phoneE164: 'phone', code: '123456'))
        .called(1);
  });

  test('register, login, logout and restore delegate', () async {
    final dob = DateTime(2000);
    when(
      () => repository.register(
        phoneE164: 'phone',
        firstName: 'A',
        lastName: '',
        dateOfBirth: dob,
      ),
    ).thenAnswer((_) async => const Success(null));
    when(() => repository.logIn('phone'))
        .thenAnswer((_) async => const Success(null));
    when(() => repository.logOut())
        .thenAnswer((_) async => const Success(null));
    when(() => repository.hasActiveSession())
        .thenAnswer((_) async => const Success(true));
    expect(
      (await Register(repository)(
        phone: 'phone',
        firstName: 'A',
        lastName: '',
        dateOfBirth: dob,
      )).isSuccess,
      isTrue,
    );
    expect((await LogIn(repository)('phone')).isSuccess, isTrue);
    await LogOut(repository)();
    expect((await RestoreSession(repository)() as Success<bool>).value, isTrue);
    verify(() => repository.logOut()).called(1);
  });
}
