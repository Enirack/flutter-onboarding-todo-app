import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app_evaluation/models/todo.dart';

/// Tests unitaires pour le modèle Todo et ses extensions
/// Vérifie l'immutabilité et les opérations business
void main() {
  group('Todo Model Tests', () {
    late DateTime testDate;
    late Todo testTodo;

    setUp(() {
      testDate = DateTime(2023, 1, 15, 10, 30);
      testTodo = Todo(
        id: 'test-id',
        title: 'Test Todo',
        description: 'Test Description',
        isCompleted: false,
        createdAt: testDate,
      );
    });

    group('Todo Creation', () {
      test('should create todo with required fields', () {
        final todo = Todo(
          id: 'id',
          title: 'Title',
          createdAt: testDate,
        );

        expect(todo.id, 'id');
        expect(todo.title, 'Title');
        expect(todo.createdAt, testDate);
        expect(todo.isCompleted, false); // Default value
        expect(todo.description, isNull); // Default value
        expect(todo.completedAt, isNull);
      });

      test('should create todo with all fields', () {
        final completedAt = DateTime.now();
        final todo = Todo(
          id: 'id',
          title: 'Title',
          description: 'Description',
          isCompleted: true,
          createdAt: testDate,
          completedAt: completedAt,
        );

        expect(todo.id, 'id');
        expect(todo.title, 'Title');
        expect(todo.description, 'Description');
        expect(todo.isCompleted, true);
        expect(todo.createdAt, testDate);
        expect(todo.completedAt, completedAt);
      });
    });

    group('Todo Immutability', () {
      test('should create new instance with copyWith', () {
        final updatedTodo = testTodo.copyWith(
          title: 'Updated Title',
          isCompleted: true,
        );

        // Original should remain unchanged
        expect(testTodo.title, 'Test Todo');
        expect(testTodo.isCompleted, false);

        // New instance should have updates
        expect(updatedTodo.title, 'Updated Title');
        expect(updatedTodo.isCompleted, true);
        expect(updatedTodo.id, testTodo.id); // Other fields unchanged
        expect(updatedTodo.description, testTodo.description);
        expect(updatedTodo.createdAt, testTodo.createdAt);
      });

      test('should maintain equality with same values', () {
        final todo1 = Todo(
          id: 'same-id',
          title: 'Same Title',
          createdAt: testDate,
        );

        final todo2 = Todo(
          id: 'same-id',
          title: 'Same Title',
          createdAt: testDate,
        );

        expect(todo1, equals(todo2));
        expect(todo1.hashCode, equals(todo2.hashCode));
      });

      test('should not be equal with different values', () {
        final todo1 = Todo(
          id: 'id1',
          title: 'Title',
          createdAt: testDate,
        );

        final todo2 = Todo(
          id: 'id2',
          title: 'Title',
          createdAt: testDate,
        );

        expect(todo1, isNot(equals(todo2)));
      });
    });

    group('TodoOperations Extension', () {
      test('markAsCompleted should set completion fields', () {
        final beforeCompletion = DateTime.now();
        final completedTodo = testTodo.markAsCompleted();
        final afterCompletion = DateTime.now();

        expect(completedTodo.isCompleted, true);
        expect(completedTodo.completedAt, isNotNull);

        // Vérifier que la date de completion est récente
        expect(completedTodo.completedAt!.isAfter(beforeCompletion), true);
        expect(completedTodo.completedAt!.isBefore(afterCompletion), true);

        // Original todo should be unchanged
        expect(testTodo.isCompleted, false);
        expect(testTodo.completedAt, isNull);
      });

      test('markAsUncompleted should clear completion fields', () {
        // Arrange - Create completed todo
        final completedTodo = testTodo.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );

        // Act
        final uncompletedTodo = completedTodo.markAsUncompleted();

        // Assert
        expect(uncompletedTodo.isCompleted, false);
        expect(uncompletedTodo.completedAt, isNull);

        // Original should be unchanged
        expect(completedTodo.isCompleted, true);
        expect(completedTodo.completedAt, isNotNull);
      });

      test('toggleCompleted should toggle from uncompleted to completed', () {
        final toggledTodo = testTodo.toggleCompleted();

        expect(toggledTodo.isCompleted, true);
        expect(toggledTodo.completedAt, isNotNull);
      });

      test('toggleCompleted should toggle from completed to uncompleted', () {
        // Arrange
        final completedTodo = testTodo.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );

        // Act
        final toggledTodo = completedTodo.toggleCompleted();

        // Assert
        expect(toggledTodo.isCompleted, false);
        expect(toggledTodo.completedAt, isNull);
      });
    });

    group('JSON Serialization', () {
      test('should serialize to JSON correctly', () {
        final json = testTodo.toJson();

        expect(json['id'], 'test-id');
        expect(json['title'], 'Test Todo');
        expect(json['description'], 'Test Description');
        expect(json['isCompleted'], false);
        expect(json['createdAt'], testDate.toIso8601String());
        expect(json['completedAt'], isNull);
      });

      test('should deserialize from JSON correctly', () {
        final json = {
          'id': 'json-id',
          'title': 'JSON Title',
          'description': 'JSON Description',
          'isCompleted': true,
          'createdAt': testDate.toIso8601String(),
          'completedAt': testDate.toIso8601String(),
        };

        final todo = Todo.fromJson(json);

        expect(todo.id, 'json-id');
        expect(todo.title, 'JSON Title');
        expect(todo.description, 'JSON Description');
        expect(todo.isCompleted, true);
        expect(todo.createdAt, testDate);
        expect(todo.completedAt, testDate);
      });

      test('should handle JSON serialization round trip', () {
        final json = testTodo.toJson();
        final deserializedTodo = Todo.fromJson(json);

        expect(deserializedTodo, equals(testTodo));
      });

      test('should handle null completedAt in JSON', () {
        final json = {
          'id': 'test-id',
          'title': 'Test Title',
          'description': '',
          'isCompleted': false,
          'createdAt': testDate.toIso8601String(),
          'completedAt': null,
        };

        final todo = Todo.fromJson(json);

        expect(todo.completedAt, isNull);
        expect(todo.isCompleted, false);
      });
    });
  });
}