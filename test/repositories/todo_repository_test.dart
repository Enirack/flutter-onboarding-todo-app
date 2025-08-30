import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app_evaluation/models/todo.dart';
import 'package:todo_app_evaluation/repositories/local_todo_repository.dart';

/// Tests unitaires pour LocalTodoRepository
/// Vérifie la logique de persistance et de récupération des données
void main() {
  group('LocalTodoRepository Tests', () {
    late LocalTodoRepository repository;

    setUp(() async {
      // Configuration des SharedPreferences pour les tests
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = LocalTodoRepository(prefs);
    });

    tearDown(() {
      repository.dispose();
    });

    group('getAllTodos', () {
      test('should return empty list when no todos exist', () async {
        // Act
        final todos = await repository.getAllTodos();

        // Assert
        expect(todos, isEmpty);
      });

      test('should return todos sorted by creation date (newest first)', () async {
        // Arrange
        final todo1 = Todo(
          id: '1',
          title: 'First Todo',
          createdAt: DateTime(2023, 1, 1),
        );
        final todo2 = Todo(
          id: '2',
          title: 'Second Todo',
          createdAt: DateTime(2023, 1, 2),
        );

        await repository.addTodo(todo1);
        await repository.addTodo(todo2);

        // Act
        final todos = await repository.getAllTodos();

        // Assert
        expect(todos.length, 2);
        expect(todos[0].id, '2'); // Plus récent en premier
        expect(todos[1].id, '1');
      });
    });

    group('addTodo', () {
      test('should add todo successfully', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          description: 'Test Description',
          createdAt: DateTime.now(),
        );

        // Act
        await repository.addTodo(todo);
        final todos = await repository.getAllTodos();

        // Assert
        expect(todos.length, 1);
        expect(todos[0].id, '1');
        expect(todos[0].title, 'Test Todo');
        expect(todos[0].description, 'Test Description');
        expect(todos[0].isCompleted, false);
      });

      test('should emit todos stream when todo is added', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expectLater(
          repository.todosStream,
          emits(predicate<List<Todo>>((todos) => todos.length == 1)),
        );

        await repository.addTodo(todo);
      });
    });

    group('updateTodo', () {
      test('should update existing todo successfully', () async {
        // Arrange
        final originalTodo = Todo(
          id: '1',
          title: 'Original Title',
          createdAt: DateTime.now(),
        );
        await repository.addTodo(originalTodo);

        final updatedTodo = originalTodo.copyWith(
          title: 'Updated Title',
          isCompleted: true,
          completedAt: DateTime.now(),
        );

        // Act
        await repository.updateTodo(updatedTodo);
        final todos = await repository.getAllTodos();

        // Assert
        expect(todos.length, 1);
        expect(todos[0].title, 'Updated Title');
        expect(todos[0].isCompleted, true);
        expect(todos[0].completedAt, isNotNull);
      });

      test('should throw exception when updating non-existent todo', () async {
        // Arrange
        final nonExistentTodo = Todo(
          id: 'non-existent',
          title: 'Non-existent Todo',
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
              () => repository.updateTodo(nonExistentTodo),
          throwsException,
        );
      });
    });

    group('deleteTodo', () {
      test('should delete todo successfully', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          createdAt: DateTime.now(),
        );
        await repository.addTodo(todo);

        // Vérifier que la tâche existe
        var todos = await repository.getAllTodos();
        expect(todos.length, 1);

        // Act
        await repository.deleteTodo('1');
        todos = await repository.getAllTodos();

        // Assert
        expect(todos, isEmpty);
      });

      test('should emit updated stream when todo is deleted', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          createdAt: DateTime.now(),
        );
        await repository.addTodo(todo);

        // Act & Assert
        expectLater(
          repository.todosStream,
          emits(predicate<List<Todo>>((todos) => todos.isEmpty)),
        );

        await repository.deleteTodo('1');
      });
    });

    group('getTodoById', () {
      test('should return todo when it exists', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          createdAt: DateTime.now(),
        );
        await repository.addTodo(todo);

        // Act
        final foundTodo = await repository.getTodoById('1');

        // Assert
        expect(foundTodo, isNotNull);
        expect(foundTodo!.id, '1');
        expect(foundTodo.title, 'Test Todo');
      });

      test('should return null when todo does not exist', () async {
        // Act
        final foundTodo = await repository.getTodoById('non-existent');

        // Assert
        expect(foundTodo, isNull);
      });
    });
  });
}