import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app_evaluation/models/todo.dart';
import 'package:todo_app_evaluation/repositories/todo_repository.dart';
import 'package:todo_app_evaluation/view_models/todo_view_model.dart';
import 'package:todo_app_evaluation/commands/todo_commands.dart';

/// Fake Repository pour les tests - Évite les dépendances externes
class FakeTodoRepository implements TodoRepository {
  final List<Todo> _todos = [];
  final StreamController<List<Todo>> _controller = StreamController<List<Todo>>.broadcast();

  @override
  Stream<List<Todo>> get todosStream => _controller.stream;

  @override
  Future<List<Todo>> getAllTodos() async {
    final sortedTodos = List<Todo>.from(_todos);
    sortedTodos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedTodos;
  }

  @override
  Future<void> addTodo(Todo todo) async {
    _todos.add(todo);
    final sortedTodos = await getAllTodos();
    _controller.add(sortedTodos);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) throw Exception('Todo not found');

    _todos[index] = todo;
    final sortedTodos = await getAllTodos();
    _controller.add(sortedTodos);
  }

  @override
  Future<void> deleteTodo(String id) async {
    final initialLength = _todos.length;
    _todos.removeWhere((todo) => todo.id == id);

    if (_todos.length == initialLength) {
      throw Exception('Todo with id $id not found');
    }

    _controller.add(_todos);

  }

  @override
  Future<Todo?> getTodoById(String id) async {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  void dispose() {
    _controller.close();
  }

  // Méthodes utilitaires pour les tests
  void clear() {
    _todos.clear();
  }

  int get length => _todos.length;
}

/// Tests unitaires pour TodoViewModel
/// Vérifie la logique de présentation et les interactions utilisateur
void main() {
  group('TodoViewModel Tests', () {
    late FakeTodoRepository fakeRepository;
    late TodoViewModel viewModel;

    setUp(() {
      fakeRepository = FakeTodoRepository();
      viewModel = TodoViewModel(fakeRepository);
    });

    tearDown(() {
      viewModel.dispose();
      fakeRepository.dispose();
    });

    group('Initial State', () {
      test('should have correct initial values', () {
        expect(viewModel.todos, isEmpty);
        expect(viewModel.currentFilter, TodoFilter.all);
        expect(viewModel.isLoading, false);
        expect(viewModel.hasError, false);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.totalTodosCount, 0);
        expect(viewModel.activeTodosCount, 0);
        expect(viewModel.completedTodosCount, 0);
      });
    });

    group('LoadTodosCommand', () {
      test('should load todos successfully', () async {
        // Arrange
        final todo = Todo(
          id: '1',
          title: 'Test Todo',
          createdAt: DateTime.now(),
        );
        await fakeRepository.addTodo(todo);

        // Act
        await viewModel.executeCommand(const LoadTodosCommand());

        // Assert
        expect(viewModel.todos.length, 1);
        expect(viewModel.todos[0].title, 'Test Todo');
        expect(viewModel.totalTodosCount, 1);
        expect(viewModel.isLoading, false);
      });

      test('should set loading state during execution', () async {
        // Arrange
        bool wasLoadingDuringExecution = false;

        // Observer pour capturer l'état de chargement
        viewModel.addListener(() {
          if (viewModel.isLoading) {
            wasLoadingDuringExecution = true;
          }
        });

        // Act
        await viewModel.executeCommand(const LoadTodosCommand());

        // Assert
        expect(wasLoadingDuringExecution, true);
        expect(viewModel.isLoading, false);
      });
    });

    group('AddTodoCommand', () {
      test('should add todo with valid title', () async {
        // Act
        await viewModel.executeCommand(
          const AddTodoCommand(
            title: 'New Todo',
            description: 'New Description',
          ),
        );

        // Attendre que le stream soit traité
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(viewModel.totalTodosCount, 1);
        expect(viewModel.todos[0].title, 'New Todo');
        expect(viewModel.todos[0].description, 'New Description');
        expect(viewModel.todos[0].isCompleted, false);
      });

      test('should throw exception with empty title', () async {
        // Act & Assert
        await expectLater(
          viewModel.executeCommand(
            const AddTodoCommand(title: '   '),
          ),
          throwsException,
        );
      });

      test('should trim whitespace from title and description', () async {
        // Act
        await viewModel.executeCommand(
          const AddTodoCommand(
            title: '  Trimmed Title  ',
            description: '  Trimmed Description  ',
          ),
        );

        // Attendre que le stream soit traité
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(viewModel.todos[0].title, 'Trimmed Title');
        expect(viewModel.todos[0].description, 'Trimmed Description');
      });
    });

    group('ToggleTodoCommand', () {
      test('should toggle todo completion status', () async {
        // Arrange
        const addCommand = AddTodoCommand(title: 'Toggle Test');
        await viewModel.executeCommand(addCommand);

        final todoId = viewModel.todos[0].id;
        expect(viewModel.todos[0].isCompleted, false);

        // Act - Toggle to completed
        await viewModel.executeCommand(ToggleTodoCommand(todoId));

        // Assert
        expect(viewModel.todos[0].isCompleted, true);
        expect(viewModel.todos[0].completedAt, isNotNull);
        expect(viewModel.completedTodosCount, 1);
        expect(viewModel.activeTodosCount, 0);

        // Act - Toggle back to active
        await viewModel.executeCommand(ToggleTodoCommand(todoId));

        // Assert
        expect(viewModel.todos[0].isCompleted, false);
        expect(viewModel.todos[0].completedAt, isNull);
        expect(viewModel.completedTodosCount, 0);
        expect(viewModel.activeTodosCount, 1);
      });

      test('should throw exception for non-existent todo', () async {
        // Act & Assert
        await expectLater(
          viewModel.executeCommand(
            const ToggleTodoCommand('non-existent-id'),
          ),
          throwsException,
        );
      });
    });

    group('DeleteTodoCommand', () {
      test('should delete todo successfully', () async {
        // Arrange
        const addCommand = AddTodoCommand(title: 'Delete Test');
        await viewModel.executeCommand(addCommand);

        final todoId = viewModel.todos[0].id;
        expect(viewModel.totalTodosCount, 1);

        // Act
        await viewModel.executeCommand(DeleteTodoCommand(todoId));

        // Assert
        expect(viewModel.totalTodosCount, 0);
        expect(viewModel.todos, isEmpty);
      });
    });

    group('FilterTodosCommand', () {
      test('should filter todos correctly', () async {
        // Arrange - Add mixed todos
        await viewModel.executeCommand(
          const AddTodoCommand(title: 'Active Todo 1'),
        );
        await viewModel.executeCommand(
          const AddTodoCommand(title: 'Active Todo 2'),
        );
        await viewModel.executeCommand(
          const AddTodoCommand(title: 'Todo to Complete'),
        );

        // Complete one todo
        final todoToComplete = viewModel.todos.last;
        await viewModel.executeCommand(ToggleTodoCommand(todoToComplete.id));

        expect(viewModel.totalTodosCount, 3);
        expect(viewModel.activeTodosCount, 2);
        expect(viewModel.completedTodosCount, 1);

        // Act & Assert - Filter Active
        await viewModel.executeCommand(const FilterTodosCommand(TodoFilter.active));
        expect(viewModel.currentFilter, TodoFilter.active);
        expect(viewModel.todos.length, 2);
        expect(viewModel.todos.every((todo) => !todo.isCompleted), true);

        // Act & Assert - Filter Completed
        await viewModel.executeCommand(const FilterTodosCommand(TodoFilter.completed));
        expect(viewModel.currentFilter, TodoFilter.completed);
        expect(viewModel.todos.length, 1);
        expect(viewModel.todos.every((todo) => todo.isCompleted), true);

        // Act & Assert - Filter All
        await viewModel.executeCommand(const FilterTodosCommand(TodoFilter.all));
        expect(viewModel.currentFilter, TodoFilter.all);
        expect(viewModel.todos.length, 3);
      });
    });

    group('Error Handling', () {
      test('should set error message when repository fails', () async {
        // Arrange - Force repository to fail
        fakeRepository._todos.clear();
        fakeRepository._controller.addError('Repository error');

        // Wait for error to propagate
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(viewModel.hasError, true);
        expect(viewModel.errorMessage, contains('Repository error'));
      });

      test('should clear error on successful command', () async {
        // Arrange - Simulate error first
        try {
          await viewModel.executeCommand(const ToggleTodoCommand('invalid-id'));
        } catch (e) {
          // Expected error
        }

        expect(viewModel.hasError, true);

        // Act - Execute successful command
        await viewModel.executeCommand(const AddTodoCommand(title: 'Success'));

        // Assert
        expect(viewModel.hasError, false);
        expect(viewModel.errorMessage, isNull);
      });
    });

    group('Stream Updates', () {
      test('should update UI when repository stream emits new data', () async {
        // Arrange
        bool viewModelNotified = false;
        viewModel.addListener(() {
          viewModelNotified = true;
        });

        // Act - Add todo directly to repository (simulating external change)
        final todo = Todo(
          id: '1',
          title: 'Stream Test',
          createdAt: DateTime.now(),
        );
        await fakeRepository.addTodo(todo);

        // Wait for stream to propagate
        // Avant de tester toggle/delete, ajoutez d'abord un todo
        await viewModel.executeCommand(const AddTodoCommand(title: 'Test Todo'));
        await Future.delayed(const Duration(milliseconds: 50)); // Attendre le traitement
        final todoId = viewModel.todos[0].id; //

        // Assert
        expect(viewModelNotified, true);
        expect(viewModel.totalTodosCount, 1);
        expect(viewModel.todos[0].title, 'Stream Test');
      });
    });
  });
}