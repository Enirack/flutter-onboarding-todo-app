/// Modèle Todo manuel (sans Freezed) - Version temporaire
/// À remplacer par la version Freezed une fois la génération résolue
class Todo {
  final String id;
  final String title;
  final bool isCompleted;
  final String description;
  final DateTime createdAt;
  final DateTime? completedAt;

  const Todo({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.description = '',
    required this.createdAt,
    this.completedAt,
  });

  /// Méthode copyWith pour l'immutabilité
  Todo copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? description,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Sérialisation JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  /// Désérialisation JSON
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      description: json['description'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  /// Égalité
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Todo &&
        other.id == id &&
        other.title == title &&
        other.isCompleted == isCompleted &&
        other.description == description &&
        other.createdAt == createdAt &&
        other.completedAt == completedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      isCompleted,
      description,
      createdAt,
      completedAt,
    );
  }

  @override
  String toString() {
    return 'Todo(id: $id, title: $title, isCompleted: $isCompleted, description: $description, createdAt: $createdAt, completedAt: $completedAt)';
  }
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