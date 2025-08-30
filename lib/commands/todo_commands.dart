import 'package:equatable/equatable.dart';
import '../models/todo.dart';

/// Classe de base pour toutes les commandes Todo
abstract class TodoCommand extends Equatable {
  const TodoCommand();

  @override
  List<Object?> get props => [];
}

/// Commande pour charger toutes les tâches
class LoadTodosCommand extends TodoCommand {
  const LoadTodosCommand();
}

/// Commande pour ajouter une nouvelle tâche
class AddTodoCommand extends TodoCommand {
  final String title;
  final String description;

  const AddTodoCommand({
    required this.title,
    this.description = '',
  });

  @override
  List<Object?> get props => [title, description];
}

/// Commande pour basculer le statut d'une tâche
class ToggleTodoCommand extends TodoCommand {
  final String todoId;

  const ToggleTodoCommand(this.todoId);

  @override
  List<Object?> get props => [todoId];
}

/// Commande pour supprimer une tâche
class DeleteTodoCommand extends TodoCommand {
  final String todoId;

  const DeleteTodoCommand(this.todoId);

  @override
  List<Object?> get props => [todoId];
}

/// Commande pour mettre à jour une tâche
class UpdateTodoCommand extends TodoCommand {
  final Todo todo;

  const UpdateTodoCommand(this.todo);

  @override
  List<Object?> get props => [todo];
}

/// Commande pour filtrer les tâches
class FilterTodosCommand extends TodoCommand {
  final TodoFilter filter;

  const FilterTodosCommand(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Énumération pour les filtres de tâches
enum TodoFilter {
  all,
  completed,
  active,
}

extension TodoFilterExtension on TodoFilter {
  String get displayName {
    switch (this) {
      case TodoFilter.all:
        return 'Toutes';
      case TodoFilter.completed:
        return 'Terminées';
      case TodoFilter.active:
        return 'En cours';
    }
  }
}