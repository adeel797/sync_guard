import 'package:dio/dio.dart';
import 'package:sync_guard/src/models/sync_task.dart';
import 'package:sync_guard/src/sync_manager.dart';
import 'package:uuid/uuid.dart';

class SyncGuardInterceptor extends Interceptor {
  final SyncManager manager;

  SyncGuardInterceptor(this.manager);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isNetworkError = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionTimeout;

    final isMutatingRequest =
        err.requestOptions.method == 'POST' ||
            err.requestOptions.method == 'PUT' ||
            err.requestOptions.method == 'PATCH' ||
            err.requestOptions.method == 'DELETE';

    if (isNetworkError && isMutatingRequest) {
      try {
        final task = SyncTask(
          id: const Uuid().v4(),
          path: err.requestOptions.path,
          method: err.requestOptions.method,
          data: err.requestOptions.data,
          headers: err.requestOptions.headers.map((k, v) => MapEntry(k, v.toString())),
          queryParameters: err.requestOptions.queryParameters,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        );

        await manager.scheduleRetry(task);

        return handler.resolve(
          Response(
            requestOptions: err.requestOptions,
            statusCode: 202,
            statusMessage: 'Request queued by SyncGuard.',
            data: {
              'status': 'queued',
              'message': 'SyncGuard: Data will sync when online.',
              'taskId': task.id
            },
          ),
        );
      } catch (e) {
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
}