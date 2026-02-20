import 'dart:developer' as dev;

class SyncLogger {
  static bool enabled = true;

  static void i(String message) {
    if (!enabled) return;
    dev.log('🔵 [SyncGuard] $message');
  }

  static void w(String message) {
    if (!enabled) return;
    dev.log('🟠 [SyncGuard] WARNING: $message');
  }

  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    if (!enabled) return;
    dev.log('🔴 [SyncGuard] ERROR: $message',
        error: error, stackTrace: stackTrace);
  }
}
