import 'package:flutter/material.dart';
import '../../commands/todo_commands.dart';
import '../../services/dependency_injection.dart';
import 'todo_item_widget.dart';

/// Widget de liste des tâches - Pattern MVVM
/// Widget "muet" qui se contente d'afficher les données du ViewModel
class TodoListWidget extends StatelessWidget {
  const TodoListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = DependencyInjection.watchTodoViewModel(context);

    return RefreshIndicator(
      onRefresh: () async {
        await viewModel.executeCommand(const LoadTodosCommand());
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemCount: viewModel.todos.length,
        itemBuilder: (context, index) {
          final todo = viewModel.todos[index];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: TodoItemWidget(
              key: ValueKey(todo.id),
              todo: todo,
              onToggle: () => viewModel.executeCommand(
                ToggleTodoCommand(todo.id),
              ),
              onDelete: () => _showDeleteConfirmation(context, viewModel, todo.id, todo.title),
            ),
          );
        },
      ),
    );
  }

  /// Affiche une boîte de dialogue de confirmation pour la suppression
  /// Logique d'interface simple - la logique métier reste dans le ViewModel
  Future<void> _showDeleteConfirmation(
      BuildContext context,
      viewModel,
      String todoId,
      String todoTitle,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning, color: Colors.orange),
        title: const Text('Confirmer la suppression'),
        content: RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: [
              const TextSpan(text: 'Êtes-vous sûr de vouloir supprimer la tâche '),
              TextSpan(
                text: '"$todoTitle"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' ?\n\nCette action est irréversible.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await viewModel.executeCommand(DeleteTodoCommand(todoId));

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tâche supprimée'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }
}