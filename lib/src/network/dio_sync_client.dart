import 'package:dio/dio.dart';
import 'package:sync_guard/src/models/sync_task.dart';
import 'package:sync_guard/src/network/sync_client.dart';

class DioSyncClient implements SyncClient {
  final Dio dio;

  DioSyncClient(this.dio);

  @override
  Future<SyncResponse> request(SyncTask task) async {
    final response = await dio.request(
      task.path,
      data: task.data,
      queryParameters: task.queryParameters,
      options: Options(
        method: task.method,
        headers: task.headers,
      ),
    );

    return SyncResponse(
      statusCode: response.statusCode,
      data: response.data,
      statusMessage: response.statusMessage,
    );
  }
}
