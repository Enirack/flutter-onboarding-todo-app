import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo.freezed.dart';
part 'todo.g.dart';

/// Modèle immuable représentant une tâche
/// Utilise Freezed pour générer les méthodes copyWith, equals, hashCode, etc.
@freezed
class Todo with _$Todo {
  const factory Todo({
    required String id,
    required String title,
    String? description, // ✅ Doit être String? (nullable)
    required DateTime createdAt,
    @Default(false) bool isCompleted,
    DateTime? completedAt,
  }) = _Todo;

  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
}

/// Extension pour des opérations business sur Todo
extension TodoOperations on Todo {
  /// Retourne un nouveau Todo marqué comme complété
  Todo markAsCompleted() {
    return copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
    );
  }

  /// Retourne un nouveau Todo marqué comme non complété
  Todo markAsUncompleted() {
    return copyWith(
      isCompleted: false,
      completedAt: null,
    );
  }

  /// Bascule le statut de completion
  Todo toggleCompleted() {
    return isCompleted ? markAsUncompleted() : markAsCompleted();
  }
}