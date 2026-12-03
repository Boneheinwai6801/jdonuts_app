import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/features/auth/domain/auth_repository.dart';

class SendOtp {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone) => repository.sendOtp(phone);
}

class VerifyOtp {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone, String code) =>
      repository.verifyOtp(phoneE164: phone, code: code);
}

class Register {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call({
    required String phone,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
  }) => repository.register(
    phoneE164: phone,
    firstName: firstName,
    lastName: lastName,
    dateOfBirth: dateOfBirth,
  );
}

class LogIn {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone) => repository.logIn(phone);
}

class LogOut {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call() => repository.logOut();
}

class RestoreSession {
  const new(this.repository);
  final AuthRepository repository;
  Future<Result<bool>> call() => repository.hasActiveSession();
}
