class SyncTask {
  final String id;
  final String path;
  final String method;
  final dynamic data;
  final Map<String, String>? headers;
  final Map<String, dynamic>? queryParameters;
  final Map<String, dynamic>? metadata;
  final int createdAt;

  SyncTask({
    required this.id,
    required this.path,
    required this.method,
    this.data,
    this.headers,
    this.queryParameters,
    this.metadata,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'path': path,
        'method': method,
        'data': data,
        'headers': headers,
        'queryParameters': queryParameters,
        'metadata': metadata,
        'createdAt': createdAt,
      };

  factory SyncTask.fromMap(Map<dynamic, dynamic> map) => SyncTask(
        id: map['id'] as String,
        path: map['path'] as String,
        method: map['method'] as String,
        data: map['data'],
        headers: map['headers'] != null
            ? Map<String, String>.from(map['headers'] as Map)
            : null,
        queryParameters: map['queryParameters'] != null
            ? Map<String, dynamic>.from(map['queryParameters'] as Map)
            : null,
        metadata: map['metadata'] != null
            ? Map<String, dynamic>.from(map['metadata'] as Map)
            : null,
        createdAt: map['createdAt'] as int,
      );
}
