import 'package:sync_guard/src/models/sync_task.dart';

/// Response structure for SyncClient
class SyncResponse {
  final int? statusCode;
  final dynamic data;
  final String? statusMessage;

  SyncResponse({this.statusCode, this.data, this.statusMessage});
}

/// Interface for HTTP clients used by SyncManager
abstract class SyncClient {
  Future<SyncResponse> request(SyncTask task);
}
