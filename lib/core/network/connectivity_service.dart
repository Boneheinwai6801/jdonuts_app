import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityService {
  new(this.connectivity);
  final Connectivity connectivity;
  Future<bool> reachable() async {
    final types = await connectivity.checkConnectivity();
    if (types.every((type) => type == ConnectivityResult.none)) return false;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final request = await client.getUrl(
        Uri.https('www.google.com', '/generate_204'),
      );
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      await response.drain<void>();
      return response.statusCode == 204;
    } on IOException {
      return false;
    } on TimeoutException {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  Stream<bool> watch() => _watch().distinct();

  Stream<bool> _watch() async* {
    yield await reachable();
    await for (final _ in connectivity.onConnectivityChanged) {
      yield await reachable();
    }
  }
}

final connectivityProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(Connectivity()),
);
final onlineProvider = StreamProvider<bool>(
  (ref) => ref.watch(connectivityProvider).watch(),
);
