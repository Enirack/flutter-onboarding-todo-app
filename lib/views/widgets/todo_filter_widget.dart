import 'package:flutter/material.dart';
import '../../commands/todo_commands.dart';
import '../../services/dependency_injection.dart';

/// Widget de filtrage des tâches
/// Logique d'interface simple - délègue les commandes au ViewModel
class TodoFilterWidget extends StatelessWidget {
  const TodoFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = DependencyInjection.watchTodoViewModel(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Text(
            'Afficher : ',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TodoFilter.values.map((filter) {
                  final isSelected = viewModel.currentFilter == filter;
                  final count = _getFilterCount(viewModel, filter);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text('${filter.displayName} ($count)'),
                      onSelected: (_) {
                        viewModel.executeCommand(FilterTodosCommand(filter));
                      },
                      selectedColor: Theme.of(context).colorScheme.primaryContainer,
                      checkmarkColor: Theme.of(context).colorScheme.primary,
                      avatar: isSelected ? null : _getFilterIcon(filter),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Récupère le nombre d'éléments pour chaque filtre
  /// Logique simple de comptage acceptable dans un widget
  int _getFilterCount(viewModel, TodoFilter filter) {
    switch (filter) {
      case TodoFilter.all:
        return viewModel.totalTodosCount;
      case TodoFilter.active:
        return viewModel.activeTodosCount;
      case TodoFilter.completed:
        return viewModel.completedTodosCount;
    }
  }

  /// Récupère l'icône appropriée pour chaque filtre
  /// Logique d'affichage acceptable dans un widget
  Widget? _getFilterIcon(TodoFilter filter) {
    IconData iconData;

    switch (filter) {
      case TodoFilter.all:
        iconData = Icons.list;
        break;
      case TodoFilter.active:
        iconData = Icons.radio_button_unchecked;
        break;
      case TodoFilter.completed:
        iconData = Icons.check_circle_outline;
        break;
    }

    return Icon(iconData, size: 18);
  }
}