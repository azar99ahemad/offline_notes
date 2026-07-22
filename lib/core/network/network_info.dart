import 'package:offline_notes/core/network/connectivity_service.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final ConnectivityService connectivityService;

  NetworkInfoImpl(this.connectivityService);

  @override
  Future<bool> get isConnected => Future.value(connectivityService.isConnected);
}
