import '../models/todo.dart';

/// Interface abstraite pour le Repository des tâches
/// Permet différentes implémentations (développement, staging, production)
abstract class TodoRepository {
  /// Récupère toutes les tâches
  Future<List<Todo>> getAllTodos();

  /// Ajoute une nouvelle tâche
  Future<void> addTodo(Todo todo);

  /// Met à jour une tâche existante
  Future<void> updateTodo(Todo todo);

  /// Supprime une tâche par son ID
  Future<void> deleteTodo(String id);

  /// Récupère une tâche par son ID
  Future<Todo?> getTodoById(String id);

  /// Stream des changements de tâches pour la réactivité
  Stream<List<Todo>> get todosStream;
}