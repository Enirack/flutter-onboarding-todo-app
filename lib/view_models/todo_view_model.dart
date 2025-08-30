import 'dart:async';
import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../repositories/todo_repository.dart';
import '../commands/todo_commands.dart';

/// ViewModel pour la gestion des tâches - Pattern MVVM
/// Agit comme intermédiaire entre la View et le Model
/// Encapsule toute la logique de présentation et les interactions utilisateur
class TodoViewModel extends ChangeNotifier {
  final TodoRepository _todoRepository;

  // États privés
  List<Todo> _allTodos = [];
  List<Todo> _filteredTodos = [];
  TodoFilter _currentFilter = TodoFilter.all;
  bool _isLoading = false;
  String? _errorMessage;
  late StreamSubscription<List<Todo>> _todosSubscription;

  // Getters publics pour exposer l'état à la View
  List<Todo> get todos => List.unmodifiable(_filteredTodos);
  List<Todo> get allTodos => List.unmodifiable(_allTodos);
  TodoFilter get currentFilter => _currentFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get hasActiveTodos => _allTodos.any((todo) => !todo.isCompleted);
  bool get hasCompletedTodos => _allTodos.any((todo) => todo.isCompleted);
  int get activeTodosCount => _allTodos.where((todo) => !todo.isCompleted).length;
  int get completedTodosCount => _allTodos.where((todo) => todo.isCompleted).length;
  int get totalTodosCount => _allTodos.length;

  TodoViewModel(this._todoRepository) {
    _initializeRepository();
    executeCommand(const LoadTodosCommand());
  }

  /// Initialise l'écoute des changements du repository
  void _initializeRepository() {
    _todosSubscription = _todoRepository.todosStream.listen(
          (todos) {
        _allTodos = todos;
        _applyCurrentFilter();
        notifyListeners();
      },
      onError: (error) {
        _setError('Erreur de synchronisation: $error');
      },
    );
  }

  /// Point d'entrée principal pour toutes les commandes
  /// Respecte le pattern Command pour les interactions utilisateur
  Future<void> executeCommand(TodoCommand command) async {
    _clearError();

    try {
      switch (command) {
        case LoadTodosCommand():
          await _handleLoadTodos();
          break;
        case AddTodoCommand():
          await _handleAddTodo(command);
          break;
        case ToggleTodoCommand():
          await _handleToggleTodo(command);
          break;
        case DeleteTodoCommand():
          await _handleDeleteTodo(command);
          break;
        case UpdateTodoCommand():
          await _handleUpdateTodo(command);
          break;
        case FilterTodosCommand():
          _handleFilterTodos(command);
          break;
      }
    } catch (e) {
      _setError(e.toString());
    }
  }

  /// Gestion du chargement des tâches
  Future<void> _handleLoadTodos() async {
    _setLoading(true);
    try {
      final todos = await _todoRepository.getAllTodos();
      _allTodos = todos;
      _applyCurrentFilter();
    } finally {
      _setLoading(false);
    }
  }

  /// Gestion de l'ajout d'une tâche
  Future<void> _handleAddTodo(AddTodoCommand command) async {
    final trimmedTitle = command.title.trim();
    final trimmedDescription = command.description?.trim() ?? '';

    if (trimmedTitle.isEmpty) {
      throw Exception('Le titre de la tâche ne peut pas être vide');
    }

    // Génération d'un ID unique plus robuste
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 1000).toString().padLeft(3, '0');
    final uniqueId = '$timestamp$random';

    final newTodo = Todo(
      id: uniqueId,
      title: trimmedTitle,
      description: trimmedDescription.isNotEmpty ? trimmedDescription : null,
      createdAt: DateTime.now(),
    );

    await _todoRepository.addTodo(newTodo);
  }

  /// Gestion du basculement du statut d'une tâche
  Future<void> _handleToggleTodo(ToggleTodoCommand command) async {
    final todo = _findTodoById(command.todoId);
    if (todo == null) {
      throw Exception('Tâche non trouvée');
    }

    final updatedTodo = todo.markAsCompleted();
    await _todoRepository.updateTodo(updatedTodo);
  }

  /// Gestion de la suppression d'une tâche
  Future<void> _handleDeleteTodo(DeleteTodoCommand command) async {
    await _todoRepository.deleteTodo(command.todoId);
  }

  /// Gestion de la mise à jour d'une tâche
  Future<void> _handleUpdateTodo(UpdateTodoCommand command) async {
    await _todoRepository.updateTodo(command.todo);
  }

  /// Gestion du filtrage des tâches
  void _handleFilterTodos(FilterTodosCommand command) {
    _currentFilter = command.filter;
    _applyCurrentFilter();
    notifyListeners();
  }

  /// Applique le filtre actuel aux tâches
  void _applyCurrentFilter() {
    switch (_currentFilter) {
      case TodoFilter.all:
        _filteredTodos = _allTodos;
        break;
      case TodoFilter.active:
        _filteredTodos = _allTodos.where((todo) => !todo.isCompleted).toList();
        break;
      case TodoFilter.completed:
        _filteredTodos = _allTodos.where((todo) => todo.isCompleted).toList();
        break;
    }
  }

  /// Trouve une tâche par son ID
  Todo? _findTodoById(String id) {
    for (final todo in _allTodos) {
      if (todo.id == id) {
        return todo;
      }
    }
    return null;
  }

  /// Méthodes utilitaires pour la gestion de l'état
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Nettoyage des ressources
  @override
  void dispose() {
    _todosSubscription.cancel();
    super.dispose();
  }
}