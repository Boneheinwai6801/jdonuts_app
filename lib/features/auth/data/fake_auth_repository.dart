import 'dart:convert';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import '../domain/validators/otp_validator.dart';
import 'fake_auth_constants.dart';
import 'session_store.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.store, {this.delay = fakeNetworkDelay});
  final SessionStore store;
  final Duration delay;
  static const _sessionKey = 'session';
  static const _usersKey = 'users';
  final Map<String, int> _attempts = {};
  final Set<String> _verified = {};

  Future<Map<String, dynamic>> _users() async {
    final value = await store.read(_usersKey);
    return value == null ? {} : jsonDecode(value) as Map<String, dynamic>;
  }

  @override
  Future<Result<bool>> isPhoneRegistered(String phoneE164) async {
    try {
      return Success((await _users()).containsKey(phoneE164));
    } catch (error) {
      return Err(StorageFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> sendOtp(String phoneE164) async {
    await Future<void>.delayed(delay);
    _attempts[phoneE164] = 0;
    _verified.remove(phoneE164);
    return const Success(null);
  }

  @override
  Future<Result<void>> verifyOtp({required String phoneE164, required String code}) async {
    await Future<void>.delayed(delay);
    final attempts = _attempts[phoneE164];
    if (attempts == null) return const Err(AuthFailure(AuthFailureReason.unknown));
    if (attempts >= maxOtpAttempts) return const Err(AuthFailure(AuthFailureReason.otpLocked));
    if (code != fakeOtpCode) {
      _attempts[phoneE164] = attempts + 1;
      return Err(AuthFailure(attempts + 1 >= maxOtpAttempts
          ? AuthFailureReason.otpLocked : AuthFailureReason.wrongOtp));
    }
    _verified.add(phoneE164);
    return const Success(null);
  }

  @override
  Future<Result<void>> register({required String phoneE164, required String firstName,
      required String lastName, required DateTime dateOfBirth}) async {
    if (!_verified.contains(phoneE164)) return const Err(AuthFailure(AuthFailureReason.unknown));
    try {
      final users = await _users();
      users[phoneE164] = {'firstName': firstName, 'lastName': lastName,
        'dateOfBirth': dateOfBirth.toIso8601String()};
      await store.write(_usersKey, jsonEncode(users));
      await store.write(_sessionKey, phoneE164);
      _verified.remove(phoneE164);
      return const Success(null);
    } catch (error) {
      return Err(StorageFailure(error.toString()));
    }
  }

  @override
  Future<Result<void>> logIn(String phoneE164) async {
    if (!_verified.contains(phoneE164)) return const Err(AuthFailure(AuthFailureReason.unknown));
    try {
      if (!(await _users()).containsKey(phoneE164)) {
        return const Err(AuthFailure(AuthFailureReason.phoneNotRegistered));
      }
      await store.write(_sessionKey, phoneE164);
      _verified.remove(phoneE164);
      return const Success(null);
    } catch (error) {
      return Err(StorageFailure(error.toString()));
    }
  }

  @override
  Future<bool> hasActiveSession() async => await store.read(_sessionKey) != null;
  @override
  Future<void> logOut() => store.delete(_sessionKey);
}
