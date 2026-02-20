import 'package:flutter_test/flutter_test.dart';
import 'package:sync_guard/sync_guard.dart';

void main() {
  group('SyncTask Model Tests', () {
    test('toMap and fromMap should serialize and deserialize correctly', () {
      final originalTask = SyncTask(
        id: '123e4567-e89b-12d3-a456-426614174000',
        path: '/users',
        method: 'POST',
        data: {'name': 'John Doe'},
        headers: {'Authorization': 'Bearer token'},
        queryParameters: {'limit': 10},
        metadata: {'priority': 'high'},
        createdAt: 1678886400000,
      );

      final map = originalTask.toMap();
      final recreatedTask = SyncTask.fromMap(map);

      expect(recreatedTask.id, originalTask.id);
      expect(recreatedTask.path, originalTask.path);
      expect(recreatedTask.method, originalTask.method);
      expect(recreatedTask.data['name'], 'John Doe');
      expect(recreatedTask.headers?['Authorization'], 'Bearer token');
      expect(recreatedTask.queryParameters?['limit'], 10);
      expect(recreatedTask.metadata?['priority'], 'high');
      expect(recreatedTask.createdAt, originalTask.createdAt);
    });
  });
}
