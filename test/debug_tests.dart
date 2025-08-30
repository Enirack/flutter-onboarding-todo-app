import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app_evaluation/models/todo.dart';
import 'package:todo_app_evaluation/view_models/todo_view_model.dart';
import 'package:todo_app_evaluation/commands/todo_commands.dart';

/// Script de debug pour identifier les problèmes de tests
/// Exécuter avec: flutter test test/debug_tests.dart
void main() {
  group('Debug Tests - Identifier les problèmes', () {
    test('Debug: Vérifier le modèle Todo basique', () {
      final todo = Todo(
        id: 'test-id',
        title: 'Test Todo',
        createdAt: DateTime.now(),
      );

      print('Todo créé: ${todo.title}, isCompleted: ${todo.isCompleted}');
      expect(todo.isCompleted, false);
    });

    test('Debug: Vérifier l\'extension markAsCompleted', () {
      final todo = Todo(
        id: 'test-id',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      print('Todo original: isCompleted=${todo.isCompleted}');

      final completedTodo = todo.markAsCompleted();

      print('Todo après markAsCompleted: isCompleted=${completedTodo.isCompleted}');
      print('CompletedAt: ${completedTodo.completedAt}');

      expect(completedTodo.isCompleted, true, reason: 'Le todo devrait être marqué comme complété');
      expect(completedTodo.completedAt, isNotNull, reason: 'La date de completion devrait être définie');
    });

    test('Debug: Vérifier copyWith', () {
      final original = Todo(
        id: 'test',
        title: 'Original',
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      final modified = original.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );

      print('Original: isCompleted=${original.isCompleted}');
      print('Modifié: isCompleted=${modified.isCompleted}');

      expect(original.isCompleted, false);
      expect(modified.isCompleted, true);
    });

    test('Debug: Vérifier JSON serialization', () {
      final todo = Todo(
        id: 'json-test',
        title: 'JSON Test',
        description: 'Test Description',
        isCompleted: false,
        createdAt: DateTime(2023, 1, 1),
      );

      final json = todo.toJson();
      print('JSON: $json');

      final restored = Todo.fromJson(json);
      print('Restored: ${restored.title}, isCompleted: ${restored.isCompleted}');

      expect(restored.title, 'JSON Test');
      expect(restored.isCompleted, false);
    });
  });
}