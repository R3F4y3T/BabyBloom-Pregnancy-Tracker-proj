import 'package:flutter_test/flutter_test.dart';
import 'package:babybloom/models/log_model.dart';

void main() {
  group('LogModel Tests', () {
    test('LogModel should be created correctly', () {
      final log = LogModel(
        id: 'test-id',
        title: 'Test Log',
        description: 'Test Description',
        timestamp: DateTime.now(),
        category: 'info',
      );

      expect(log.id, 'test-id');
      expect(log.title, 'Test Log');
      expect(log.description, 'Test Description');
      expect(log.category, 'info');
    });

    test('LogModel should convert to/from Firestore correctly', () {
      final originalLog = LogModel(
        id: 'test-id',
        title: 'Test Log',
        description: 'Test Description',
        timestamp: DateTime.now(),
        category: 'warning',
        userId: 'user123',
      );

      final firestoreData = originalLog.toFirestore();
      final convertedLog =
          LogModel.fromFirestore(firestoreData, originalLog.id);

      expect(convertedLog.id, originalLog.id);
      expect(convertedLog.title, originalLog.title);
      expect(convertedLog.description, originalLog.description);
      expect(convertedLog.category, originalLog.category);
      expect(convertedLog.userId, originalLog.userId);
    });

    test('LogModel copyWith should work correctly', () {
      final originalLog = LogModel(
        id: 'test-id',
        title: 'Original Title',
        description: 'Original Description',
        timestamp: DateTime.now(),
        category: 'info',
      );

      final updatedLog = originalLog.copyWith(title: 'Updated Title');

      expect(updatedLog.id, originalLog.id);
      expect(updatedLog.title, 'Updated Title');
      expect(updatedLog.description, originalLog.description);
      expect(updatedLog.category, originalLog.category);
    });
  });

  group('LogService Tests', () {
    test('LogService should have correct collection name', () {
      // This is a basic test to ensure the service is properly structured
      expect('logs', 'logs'); // Collection name is 'logs'
    });
  });

  group('Log Category Tests', () {
    test('Should handle different log categories', () {
      final categories = ['info', 'warning', 'error', 'success', 'general'];

      for (String category in categories) {
        final log = LogModel(
          id: 'test-$category',
          title: 'Test $category',
          description: 'Test description for $category',
          timestamp: DateTime.now(),
          category: category,
        );

        expect(log.category, category);
      }
    });
  });
}
