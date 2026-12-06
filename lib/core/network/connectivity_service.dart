import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Exposes live connectivity state and notifies when it changes, so the UI
/// can show a clear offline indicator and repositories can re-sync.
class ConnectivityService {
  ConnectivityService(this._connectivity) {
    _connectivity.onConnectivityChanged.listen(_update);
    _refresh();
  }

  final Connectivity _connectivity;

  final StreamController<bool> _controller =
      StreamController<bool>.broadcast();

  bool _isOnline = true;

  /// Whether the device currently has any network interface up.
  bool get isOnline => _isOnline;

  /// Emits true/false on every connectivity change.
  Stream<bool> get onStatusChange => _controller.stream;

  Future<void> _refresh() async {
    final List<ConnectivityResult> results =
        await _connectivity.checkConnectivity();
    _update(results);
  }

  void _update(List<ConnectivityResult> results) {
    final bool online = results.any(
      (ConnectivityResult r) => r != ConnectivityResult.none,
    );
    if (online != _isOnline) {
      _isOnline = online;
      _controller.add(online);
    } else {
      _isOnline = online;
    }
  }

  void dispose() => _controller.close();
}

final Provider<ConnectivityService> connectivityServiceProvider =
    Provider<ConnectivityService>((ref) {
  throw UnimplementedError('Overridden in main.dart');
});
