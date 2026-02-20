# SyncGuard

A robust, plug-and-play offline sync manager and connectivity guard for Flutter applications.

SyncGuard automatically queues failed mutating API requests (POST, PUT, PATCH, DELETE) when the device is offline and retries them with exponential backoff and jitter once connectivity is restored.

## Features

- **🚀 Plug-and-Play**: Easy integration with `Dio` via interceptors and `http` via a wrapper client.
- **📱 Offline-First**: Built-in persistence using `Hive` to ensure tasks survive app restarts.
- **🔄 Smart Retries**: Configurable exponential backoff with jitter to prevent server hammering.
- **🔌 Client Agnostic**: Supports both `Dio` and the standard `http` package.
- **📊 Sync Status**: Reactive streams to monitor the number of pending tasks.
- **📝 Internal Logging**: Detailed logs to help you debug synchronization flows.
- **🛠️ Configurable**: Customize max retries, initial delay, max delay, and more.

## Installation

Add `sync_guard` to your `pubspec.yaml`:

```yaml
dependencies:
  sync_guard: ^0.0.1
```

Or run:

```bash
flutter pub add sync_guard
```

## Usage

### Using with Dio

```dart
import 'package:sync_guard/sync_guard.dart';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  
  // 1. Initialize SyncManager with a DioSyncClient
  final syncManager = SyncManager(DioSyncClient(dio));
  await syncManager.init();

  // 2. Add the Interceptor
  dio.interceptors.add(SyncGuardInterceptor(syncManager));

  // Now, failed POST/PUT/PATCH/DELETE requests will be queued automatically!
  try {
    await dio.post('https://api.example.com/data', data: {'key': 'value'});
  } catch (e) {
    // If offline, the request returns a 202 Accepted with a 'queued' status.
  }
}
```

### Using with http client

```dart
import 'package:sync_guard/sync_guard.dart';
import 'package:http/http.dart' as http;

void main() async {
  final httpClient = http.Client();
  
  // 1. Initialize SyncManager with a HttpSyncClient
  final syncManager = SyncManager(
    HttpSyncClient(httpClient, baseUrl: 'https://api.example.com'),
  );
  await syncManager.init();

  // 2. Use the syncManager to schedule tasks manually or wrap calls
  // (In a real app, you'd create a wrapper around http.Client)
}
```

### Monitoring Sync Status

```dart
syncManager.pendingCountStream.listen((count) {
  print('Pending tasks: $count');
});
```

## How to Verify it's Working

1. **Enable Logging**: `SyncLogger.enabled = true;`
2. **Go Offline**: Turn off Wi-Fi or Cellular data on your device/emulator.
3. **Trigger a Mutating Request**: Perform a POST, PUT, or DELETE request.
4. **Check Logs**: You should see "Request queued by SyncGuard" and HIVE activity.
5. **Go Online**: Restore connectivity.
6. **Watch the Magic**: SyncGuard will automatically detect the connection and start processing the queue with exponential backoff.

## Configuration

```dart
final config = SyncConfig(
  maxRetries: 10,
  initialDelay: Duration(seconds: 2),
  maxDelay: Duration(minutes: 10),
  useJitter: true,
);

final syncManager = SyncManager(client, config: config);
```

## License

MIT
