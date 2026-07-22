import 'package:flutter/foundation.dart';

class Logger {
  static bool _isEnabled = !kReleaseMode;

  static void enable() => _isEnabled = true;
  static void disable() => _isEnabled = false;

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (!_isEnabled) return;
    debugPrint('🐛 DEBUG: $message');
    if (error != null) debugPrint('🐛 Error: $error');
    if (stackTrace != null) debugPrint('🐛 StackTrace: $stackTrace');
  }

  static void info(String message) {
    if (!_isEnabled) return;
    debugPrint('ℹ️ INFO: $message');
  }

  static void warning(String message, [Object? error]) {
    if (!_isEnabled) return;
    debugPrint('⚠️ WARNING: $message');
    if (error != null) debugPrint('⚠️ Error: $error');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (!_isEnabled) return;
    debugPrint('❌ ERROR: $message');
    if (error != null) debugPrint('❌ Error: $error');
    if (stackTrace != null) {
      debugPrint('❌ StackTrace: $stackTrace');
      // In production, you might want to send this to a crash reporting service
    }
  }

  static void network(String message, Object e) {
    if (!_isEnabled) return;
    debugPrint('🌐 NETWORK: $message');
  }

  static void database(String message) {
    if (!_isEnabled) return;
    debugPrint('💾 DATABASE: $message');
  }
}
