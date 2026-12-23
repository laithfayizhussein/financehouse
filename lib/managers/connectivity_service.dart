import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Tells whether the device can reach the internet.
///
/// `connectivity_plus` only says a network interface is up, so when it reports
/// one we also try a DNS lookup. If that fails the device counts as offline,
/// and we keep trying until it works, so a slow network recovers by itself. A
/// "simulate offline" switch lets reviewers see the offline state.
@lazySingleton
class ConnectivityService {
  static const String _probeHost = 'example.com';

  /// Generous on purpose: a weak mobile signal can need several seconds.
  static const Duration _probeTimeout = Duration(seconds: 10);

  /// Wait between tries while a network is up but the lookup fails.
  static const Duration retryDelay = Duration(seconds: 5);

  final Connectivity _connectivity;

  ConnectivityService(this._connectivity);

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Timer? _retryTimer;

  /// Number of the newest check, so a slow older one can't overwrite it.
  int _checkId = 0;

  bool _hasNetwork = true;
  bool _simulateOffline = false;

  bool get isOnline => _hasNetwork && !_simulateOffline;

  bool get isSimulatingOffline => _simulateOffline;

  /// Emits whenever [isOnline] changes.
  Stream<bool> get onStatusChanged => _controller.stream;

  Future<void> start() async {
    _subscription ??= _connectivity.onConnectivityChanged.listen(_onChanged);
    // Not awaited: a slow network must not hold up the app's launch.
    unawaited(recheck());
  }

  void setSimulateOffline(bool value) {
    final before = isOnline;
    _simulateOffline = value;
    _emitIfChanged(before);
  }

  /// Checks again now.
  Future<bool> recheck() async {
    try {
      await _onChanged(await _connectivity.checkConnectivity());
    } catch (_) {
      // Plugin not available (tests, desktop): keep the current value.
    }
    return isOnline;
  }

  Future<void> _onChanged(List<ConnectivityResult> results) async {
    final checkId = ++_checkId;
    _retryTimer?.cancel();
    final hasInterface = results.any((r) => r != ConnectivityResult.none);
    final reachable = hasInterface && await canReachInternet();
    if (checkId != _checkId || _controller.isClosed) return;

    final before = isOnline;
    _hasNetwork = reachable;
    _emitIfChanged(before);
    if (hasInterface && !reachable) _retryTimer = Timer(retryDelay, recheck);
  }

  @visibleForTesting
  Future<bool> canReachInternet() async {
    try {
      final result = await InternetAddress.lookup(_probeHost).timeout(_probeTimeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  void _emitIfChanged(bool before) {
    if (before != isOnline) _controller.add(isOnline);
  }

  @disposeMethod
  Future<void> dispose() async {
    _retryTimer?.cancel();
    await _subscription?.cancel();
    await _controller.close();
  }
}
