import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  bool _online = true;

  bool get isOnline => _online;

  Stream<bool> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_isOnline).distinct()
        ..listen((online) => _online = online);

  Future<void> init() async {
    final result = await _connectivity.checkConnectivity();
    _online = _isOnline(result);
  }

  bool _isOnline(List<ConnectivityResult> results) {
    return !results.contains(ConnectivityResult.none);
  }
}
