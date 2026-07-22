import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:offline_notes/core/utils/logger.dart';

class ConnectivityService {
  final Connectivity _connectivity;
  final InternetConnectionChecker _connectionChecker;

  final StreamController<bool> _connectivityController = StreamController<bool>.broadcast();

  Stream<bool> get connectivityStream => _connectivityController.stream;
  bool get isConnected => _isConnected;

  bool _isConnected = false;

  ConnectivityService(this._connectivity, this._connectionChecker);

  Future<void> initialize() async {
    await _checkConnectivity();

    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _handleConnectivityChange(results);
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _isConnected = await _hasRealInternetConnection(results.first);
    _connectivityController.add(_isConnected);
  }

  Future<void> _handleConnectivityChange(List<ConnectivityResult> results) async {
    final hasConnection = await _hasRealInternetConnection(results.first);
    if (hasConnection != _isConnected) {
      _isConnected = hasConnection;
      _connectivityController.add(_isConnected);
      Logger.info('Connectivity changed: ${_isConnected ? "Online" : "Offline"}');
    }
  }

  Future<bool> _hasRealInternetConnection(ConnectivityResult result) async {
    if (result == ConnectivityResult.none) return false;
    return await _connectionChecker.hasConnection;
  }

  Future<void> dispose() {
    return _connectivityController.close();
  }
}
