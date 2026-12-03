import 'package:jdonuts_app/core/result/result.dart';

/// The UI only knows this interface. A real API can replace the fake
/// implementation without touching presentation code.
abstract interface class AuthRepository {
  Future<Result<bool>> isPhoneRegistered(String phoneE164);
  Future<Result<void>> sendOtp(String phoneE164);
  Future<Result<void>> verifyOtp({
    required String phoneE164,
    required String code,
  });
  Future<Result<void>> register({
    required String phoneE164,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
  });
  Future<Result<void>> logIn(String phoneE164);
  Future<Result<bool>> hasActiveSession();
  Future<Result<void>> logOut();
}
