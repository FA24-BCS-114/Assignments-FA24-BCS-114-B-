import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction over device network interface detection.
/// Never trusted as sole proof of cloud reachability; used as an automatic
/// wake-up trigger when connectivity returns.
abstract class ConnectivityMonitor {
  Future<bool> hasNetworkInterface();
  Stream<bool> get onConnectivityChanged;
}

class DeviceConnectivityMonitor implements ConnectivityMonitor {
  DeviceConnectivityMonitor({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  @override
  Future<bool> hasNetworkInterface() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _isConnected(results);
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged
        .map(_isConnected)
        .distinct();
  }
}
