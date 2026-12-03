import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/auth_repository.dart';
import 'fake_auth_repository.dart';
import 'session_store.dart';

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(FlutterSecureStorage()),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FakeAuthRepository(ref.watch(sessionStoreProvider)),
);

final sessionProvider = Provider<SessionState>((ref) {
  final state = SessionState(ref.watch(authRepositoryProvider));
  ref.onDispose(state.dispose);
  state.restore();
  return state;
});

class SessionState extends ChangeNotifier {
  SessionState(this.repository);
  final AuthRepository repository;
  bool? loggedIn;
  Object? error;

  Future<void> restore() async {
    try {
      loggedIn = await repository.hasActiveSession();
      error = null;
    } catch (e) {
      error = e;
      loggedIn = false;
    }
    notifyListeners();
  }

  Future<void> logOut() async {
    await repository.logOut();
    loggedIn = false;
    notifyListeners();
  }
}
