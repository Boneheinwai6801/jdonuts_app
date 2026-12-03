import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final registrationProvider = Provider<RegistrationState>((ref) {
  final state = RegistrationState();
  ref.onDispose(state.dispose);
  return state;
});

class RegistrationState extends ChangeNotifier {
  bool login = false;
  String phone = '';
  String firstName = '';
  String lastName = '';
  String month = '';
  String day = '';
  String year = '';
}
