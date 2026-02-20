import 'dart:async';
import 'dart:math';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sync_guard/src/models/sync_task.dart';
import 'package:sync_guard/src/network/sync_client.dart';
import 'package:sync_guard/src/storage/sync_storage.dart';
import 'package:sync_guard/src/utils/logger.dart';

class SyncConfig {
  final int maxRetries;
  final Duration initialDelay;
  final Duration maxDelay;
  final bool useJitter;

  const SyncConfig({
    this.maxRetries = 5,
    this.initialDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(minutes: 5),
    this.useJitter = true,
  });
}

class SyncManager {
  final SyncStorage _storage = SyncStorage();
  final SyncClient _client;
  final SyncConfig _config;

  bool _isProcessing = false;
  final _statusController = StreamController<int>.broadcast();

  SyncManager(this._client, {SyncConfig config = const SyncConfig()})
      : _config = config;

  Stream<int> get pendingCountStream => _statusController.stream;
  int get pendingCount => _storage.getTasks().length;

  Future<void> init() async {
    await _storage.init();
    SyncLogger.i('SyncManager initialized. Pending tasks: $pendingCount');

    _statusController.add(pendingCount);

    Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        SyncLogger.i('Connection restored. Processing queue...');
        processQueue();
      }
    });

    // Also try processing on init in case we are already online
    processQueue();
  }

  Future<void> scheduleRetry(SyncTask task) async {
    SyncLogger.i('Scheduling retry for task: ${task.id} (${task.path})');
    await _storage.saveTask(task);
    _statusController.add(pendingCount);
  }

  Future<void> processQueue() async {
    if (_isProcessing || _storage.isEmpty) return;

    final results = await Connectivity().checkConnectivity();
    if (results.every((r) => r == ConnectivityResult.none)) {
      SyncLogger.i('Skipping queue processing: No internet connection.');
      return;
    }

    _isProcessing = true;
    SyncLogger.i('Processing sync queue...');

    final tasks = _storage.getTasks();

    for (var task in tasks) {
      bool success = await _attemptRequest(task);
      if (success) {
        SyncLogger.i('Task ${task.id} synced successfully.');
        await _storage.removeTask(task.id);
        _statusController.add(pendingCount);
      } else {
        SyncLogger.w(
            'Task ${task.id} failed to sync. Stopping queue processing.');
        break;
      }
    }

    _isProcessing = false;
    SyncLogger.i('Queue processing finished.');
  }

  Future<bool> _attemptRequest(SyncTask task) async {
    for (int i = 0; i < _config.maxRetries; i++) {
      try {
        final response = await _client.request(task);
        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          return true;
        }
        SyncLogger.w('Request failed with status: ${response.statusCode}');
      } catch (e) {
        SyncLogger.e('Attempt ${i + 1} failed for task ${task.id}', e);
      }

      if (i < _config.maxRetries - 1) {
        double exp = pow(2, i).toDouble();
        double delaySeconds = _config.initialDelay.inSeconds * exp;

        if (_config.useJitter) {
          delaySeconds += Random().nextDouble() * 2; // Add 0-2s jitter
        }

        final delay = Duration(seconds: delaySeconds.toInt());
        final actualDelay = delay > _config.maxDelay ? _config.maxDelay : delay;

        SyncLogger.i('Retrying in ${actualDelay.inSeconds}s...');
        await Future.delayed(actualDelay);
      }
    }
    return false;
  }

  void dispose() {
    _statusController.close();
  }
}
