import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repositories/todo_repository.dart';
import '../repositories/local_todo_repository.dart';
import '../view_models/todo_view_model.dart';

/// Configuration centralisée de l'injection de dépendances
/// Utilise Provider pour éviter les objets globaux et améliorer la testabilité
class DependencyInjection {
  /// Configure et retourne le MultiProvider avec toutes les dépendances
  static Future<Widget> setupDependencies({
    required Widget child,
    TodoRepository? todoRepository, // Pour les tests
  }) async {
    // Initialisation de SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    // Configuration du repository (permet l'injection pour les tests)
    final repository = todoRepository ?? LocalTodoRepository(prefs);

    return MultiProvider(
      providers: [
        // Repository en tant que dépendance
        Provider<TodoRepository>.value(
          value: repository,
        ),

        // ViewModel avec injection du repository
        ChangeNotifierProvider<TodoViewModel>(
          create: (context) => TodoViewModel(
            context.read<TodoRepository>(),
          ),
        ),
      ],
      child: child,
    );
  }

  /// Méthode utilitaire pour accéder au TodoViewModel
  static TodoViewModel getTodoViewModel(BuildContext context) {
    return context.read<TodoViewModel>();
  }

  /// Méthode utilitaire pour écouter les changements du TodoViewModel
  static TodoViewModel watchTodoViewModel(BuildContext context) {
    return context.watch<TodoViewModel>();
  }
}