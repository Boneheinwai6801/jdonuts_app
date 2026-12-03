import '../../../../core/result/result.dart';
import '../auth_repository.dart';

class SendOtp {
  const SendOtp(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone) => repository.sendOtp(phone);
}

class VerifyOtp {
  const VerifyOtp(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone, String code) =>
      repository.verifyOtp(phoneE164: phone, code: code);
}

class Register {
  const Register(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call({required String phone, required String firstName,
      required String lastName, required DateTime dateOfBirth}) =>
      repository.register(phoneE164: phone, firstName: firstName,
          lastName: lastName, dateOfBirth: dateOfBirth);
}

class LogIn {
  const LogIn(this.repository);
  final AuthRepository repository;
  Future<Result<void>> call(String phone) => repository.logIn(phone);
}

class LogOut {
  const LogOut(this.repository);
  final AuthRepository repository;
  Future<void> call() => repository.logOut();
}

class RestoreSession {
  const RestoreSession(this.repository);
  final AuthRepository repository;
  Future<bool> call() => repository.hasActiveSession();
}
