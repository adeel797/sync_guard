import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:sync_guard/sync_guard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));
  final syncManager = SyncManager(DioSyncClient(dio));

  await syncManager.init();
  dio.interceptors.add(SyncGuardInterceptor(syncManager));

  runApp(MyApp(dio: dio));
}

class MyApp extends StatelessWidget {
  final Dio dio;
  const MyApp({super.key, required this.dio});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Sync Guard Example')),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              // Turn off your WiFi and press this button.
              // It will be queued and sent when WiFi returns!
              await dio.post('/posts', data: {'title': 'Hello Offline World'});
              print('Action registered!');
            },
            child: const Text('Send Post Request'),
          ),
        ),
      ),
    );
  }
}
