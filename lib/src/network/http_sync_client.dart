import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sync_guard/src/models/sync_task.dart';
import 'package:sync_guard/src/network/sync_client.dart';

class HttpSyncClient implements SyncClient {
  final http.Client client;
  final String baseUrl;

  HttpSyncClient(this.client, {required this.baseUrl});

  @override
  Future<SyncResponse> request(SyncTask task) async {
    final uri = Uri.parse('$baseUrl${task.path}').replace(
      queryParameters:
          task.queryParameters?.map((k, v) => MapEntry(k, v.toString())),
    );

    final request = http.Request(task.method, uri);

    if (task.headers != null) {
      request.headers.addAll(task.headers!);
    }

    if (task.data != null) {
      if (task.data is String) {
        request.body = task.data;
      } else {
        request.body = jsonEncode(task.data);
        request.headers['Content-Type'] = 'application/json';
      }
    }

    final streamedResponse = await client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    dynamic responseData;
    try {
      responseData = jsonDecode(response.body);
    } catch (_) {
      responseData = response.body;
    }

    return SyncResponse(
      statusCode: response.statusCode,
      data: responseData,
      statusMessage: response.reasonPhrase,
    );
  }
}
