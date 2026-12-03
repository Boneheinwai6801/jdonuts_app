import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/features/auth/data/fake_auth_repository.dart';
import 'package:jdonuts_app/features/auth/data/session_store.dart';
import 'package:jdonuts_app/features/auth/domain/auth_repository.dart';

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(FlutterSecureStorage()),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FakeAuthRepository(ref.watch(sessionStoreProvider)),
);

final sessionProvider = Provider<SessionState>((ref) {
  final state = SessionState(ref.watch(authRepositoryProvider));
  ref.onDispose(state.dispose);
  unawaited(state.restore());
  return state;
});

class SessionState extends ChangeNotifier {
  new(this.repository);
  final AuthRepository repository;
  bool? loggedIn;
  Object? error;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> restore() async {
    final result = await repository.hasActiveSession();
    switch (result) {
      case Success<bool>(:final value):
        loggedIn = value;
        error = null;
      case Err<bool>(:final failure):
        loggedIn = false;
        error = failure;
    }
    if (!_disposed) notifyListeners();
  }

  Future<Result<void>> logIn(String phone) async {
    final result = await repository.logIn(phone);
    if (result.isSuccess) {
      loggedIn = true;
      notifyListeners();
    }
    return result;
  }

  Future<Result<void>> register({
    required String phone,
    required String firstName,
    required String lastName,
    required DateTime dateOfBirth,
  }) async {
    final result = await repository.register(
      phoneE164: phone,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
    );
    if (result.isSuccess) {
      loggedIn = true;
      notifyListeners();
    }
    return result;
  }

  Future<Result<void>> logOut() async {
    final result = await repository.logOut();
    if (result.isSuccess) {
      loggedIn = false;
      notifyListeners();
    }
    return result;
  }
}
