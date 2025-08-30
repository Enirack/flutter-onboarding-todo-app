import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../commands/todo_commands.dart';
import '../../services/dependency_injection.dart';
import '../../routes/app_routes.dart';
import '../widgets/todo_list_widget.dart';
import '../widgets/todo_filter_widget.dart';
import '../widgets/todo_statistics_widget.dart';

/// Écran principal de l'application - Pattern MVVM
/// Widget "muet" qui ne contient que la logique d'affichage
/// Toute la logique métier est déléguée au TodoViewModel
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Chargement initial des données
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = DependencyInjection.getTodoViewModel(context);
      viewModel.executeCommand(const LoadTodosCommand());
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = DependencyInjection.watchTodoViewModel(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Tâches'),
        actions: [
          if (viewModel.totalTodosCount > 0)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                viewModel.executeCommand(const LoadTodosCommand());
              },
              tooltip: 'Actualiser',
            ),
        ],
      ),
      body: _buildBody(viewModel),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(AppRoutes.addTodo),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Construction du corps de l'écran selon l'état du ViewModel
  Widget _buildBody(viewModel) {
    // Affichage des erreurs
    if (viewModel.hasError) {
      return _buildErrorState(viewModel);
    }

    // Affichage du chargement
    if (viewModel.isLoading && viewModel.totalTodosCount == 0) {
      return _buildLoadingState();
    }

    // Affichage de l'état vide
    if (viewModel.totalTodosCount == 0) {
      return _buildEmptyState();
    }

    // Affichage principal avec les tâches
    return _buildTodosState(viewModel);
  }

  /// Widget d'état d'erreur
  Widget _buildErrorState(viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Oups ! Une erreur s\'est produite',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              viewModel.errorMessage ?? 'Erreur inconnue',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                viewModel.executeCommand(const LoadTodosCommand());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget d'état de chargement
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Chargement des tâches...'),
        ],
      ),
    );
  }

  /// Widget d'état vide
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Aucune tâche',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Commencez par ajouter votre première tâche !',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(AppRoutes.addTodo),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une tâche'),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget principal avec les tâches
  Widget _buildTodosState(viewModel) {
    return Column(
      children: [
        // Statistiques en haut
        const TodoStatisticsWidget(),

        // Filtres
        const TodoFilterWidget(),

        // Liste des tâches
        Expanded(
          child: viewModel.todos.isEmpty ? _buildEmptyFilterState() : const TodoListWidget(),
        ),
      ],
    );
  }

  /// Widget d'état vide pour un filtre spécifique
  Widget _buildEmptyFilterState() {
    final viewModel = DependencyInjection.watchTodoViewModel(context);
    String message;
    IconData icon;

    switch (viewModel.currentFilter) {
      case TodoFilter.active:
        message = 'Aucune tâche en cours\nTrès bien, tout est terminé !';
        icon = Icons.check_circle_outline;
        break;
      case TodoFilter.completed:
        message = 'Aucune tâche terminée\nIl est temps de se mettre au travail !';
        icon = Icons.pending_outlined;
        break;
      default:
        message = 'Aucune tâche dans cette catégorie';
        icon = Icons.filter_list_off;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}