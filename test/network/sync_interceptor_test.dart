import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:sync_guard/sync_guard.dart';

class MockSyncManager extends Mock implements SyncManager {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

void main() {
  late MockSyncManager mockSyncManager;
  late MockErrorInterceptorHandler mockHandler;
  late SyncGuardInterceptor interceptor;

  setUpAll(() {
    registerFallbackValue(SyncTask(
      id: '',
      path: '',
      method: '',
      createdAt: 0,
    ));
    registerFallbackValue(Response(requestOptions: RequestOptions(path: '')));
  });

  setUp(() {
    mockSyncManager = MockSyncManager();
    mockHandler = MockErrorInterceptorHandler();
    interceptor = SyncGuardInterceptor(mockSyncManager);
  });

  group('SyncGuardInterceptor Tests', () {
    test('Should queue POST request on Connection Error', () async {
      final requestOptions = RequestOptions(path: '/data', method: 'POST');
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      );

      when(() => mockSyncManager.scheduleRetry(any()))
          .thenAnswer((_) async => {});

      // Use a completer or just a small delay because onError is void async
      interceptor.onError(error, mockHandler);

      // Wait for the async logic inside onError to complete
      await Future.delayed(Duration(milliseconds: 100));

      verify(() => mockSyncManager.scheduleRetry(any(that: isA<SyncTask>())))
          .called(1);
      verify(() => mockHandler.resolve(any(that: isA<Response>()))).called(1);
    });

    test('Should NOT queue GET requests on Connection Error', () async {
      final requestOptions = RequestOptions(path: '/data', method: 'GET');
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      );

      interceptor.onError(error, mockHandler);
      await Future.delayed(Duration(milliseconds: 100));

      verifyNever(() => mockSyncManager.scheduleRetry(any()));
      verify(() => mockHandler.next(error)).called(1);
    });
  });
}
