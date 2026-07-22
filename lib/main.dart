import 'package:flutter/material.dart';
import 'package:offline_notes/app.dart';
import 'package:offline_notes/core/di/injection.dart';
import 'package:offline_notes/core/network/connectivity_service.dart';
import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/core/utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await init();
    await _initializeServices();
    runApp(const NotesApp());
  } catch (error, stackTrace) {
    Logger.error('Failed to initialize app', error, stackTrace);
    runApp(ErrorApp(error: error.toString()));
  }
}

Future<void> _initializeServices() async {
  final connectivityService = getIt<ConnectivityService>();
  await connectivityService.initialize();

  final syncService = getIt<SyncService>();
  await syncService.initialize();

  // Listen to connectivity changes
  connectivityService.connectivityStream.listen((isConnected) {
    if (isConnected) {
      Logger.info('Connectivity restored, triggering sync');
      syncService.triggerSync();
    }
  });
}

class ErrorApp extends StatelessWidget {
  final String error;

  const ErrorApp({Key? key, required this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Something went wrong', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
