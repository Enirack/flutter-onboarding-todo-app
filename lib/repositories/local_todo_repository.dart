import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import 'todo_repository.dart';

/// Implémentation locale du TodoRepository utilisant SharedPreferences
/// Responsable de la persistance des données localement
class LocalTodoRepository implements TodoRepository {
  static const String _todosKey = 'todos_key';

  final SharedPreferences _prefs;
  final StreamController<List<Todo>> _todosController;

  LocalTodoRepository(this._prefs) : _todosController = StreamController<List<Todo>>.broadcast();

  @override
  Stream<List<Todo>> get todosStream => _todosController.stream;

  @override
  Future<List<Todo>> getAllTodos() async {
    try {
      final todosJson = _prefs.getString(_todosKey);
      if (todosJson == null || todosJson.isEmpty) {
        return [];
      }

      final List<dynamic> todosList = json.decode(todosJson);
      final todos = todosList
          .map((todoJson) => Todo.fromJson(todoJson as Map<String, dynamic>))
          .toList();

      // Trier par date de création (plus récent en premier)
      todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return todos;
    } catch (e) {
      throw Exception('Erreur lors de la récupération des tâches: $e');
    }
  }

  @override
  Future<void> addTodo(Todo todo) async {
    try {
      final todos = await getAllTodos();
      todos.insert(0, todo); // Ajouter en première position
      await _saveTodos(todos);
      _todosController.add(todos);
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout de la tâche: $e');
    }
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    try {
      final todos = await getAllTodos();
      final index = todos.indexWhere((t) => t.id == todo.id);

      if (index == -1) {
        throw Exception('Tâche non trouvée pour la mise à jour');
      }

      todos[index] = todo;
      await _saveTodos(todos);
      _todosController.add(todos);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la tâche: $e');
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    try {
      final todos = await getAllTodos();
      todos.removeWhere((todo) => todo.id == id);
      await _saveTodos(todos);
      _todosController.add(todos);
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la tâche: $e');
    }
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    try {
      final todos = await getAllTodos();
      return todos.where((todo) => todo.id == id).firstOrNull;
    } catch (e) {
      throw Exception('Erreur lors de la recherche de la tâche: $e');
    }
  }

  /// Sauvegarde la liste des tâches en JSON
  Future<void> _saveTodos(List<Todo> todos) async {
    final todosJson = json.encode(todos.map((todo) => todo.toJson()).toList());
    await _prefs.setString(_todosKey, todosJson);
  }

  /// Nettoie les ressources
  void dispose() {
    _todosController.close();
  }
}