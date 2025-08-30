import 'package:flutter/material.dart';
import '../../models/todo.dart';

/// Widget représentant un élément de tâche dans la liste
/// Widget "muet" avec logique d'affichage uniquement
class TodoItemWidget extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TodoItemWidget({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: todo.isCompleted ? 1 : 2,
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        leading: _buildCompletionCheckbox(context),
        title: _buildTitle(context),
        subtitle: _buildSubtitle(context),
        trailing: _buildActionsMenu(context),
        onTap: onToggle,
      ),
    );
  }

  /// Checkbox de completion avec animation
  Widget _buildCompletionCheckbox(BuildContext context) {
    return Transform.scale(
      scale: 1.2,
      child: Checkbox(
        value: todo.isCompleted,
        onChanged: (_) => onToggle(),
        activeColor: Colors.green,
        shape: const CircleBorder(),
      ),
    );
  }

  /// Titre de la tâche avec style conditionnel
  Widget _buildTitle(BuildContext context) {
    return Text(
      todo.title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
        color: todo.isCompleted
            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
            : null,
        fontWeight: todo.isCompleted ? FontWeight.normal : FontWeight.w500,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Sous-titre avec description et métadonnées
  Widget _buildSubtitle(BuildContext context) {
    final List<Widget> subtitleElements = [];

    // Description si elle existe
    if (todo.description != null && todo.description!.isNotEmpty) {
      subtitleElements.add(
        Text(
          todo.description!,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );

      subtitleElements.add(const SizedBox(height: 4));
    }

    // Métadonnées (date de création, completion) - SANS decoration
    subtitleElements.add(_buildMetadata(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: subtitleElements,
    );
  }

  /// Métadonnées avec icônes
  Widget _buildMetadata(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
    );

    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 14,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        ),
        const SizedBox(width: 4),
        Text(
          _formatDate(todo.createdAt),
          style: textStyle,
        ),
        if (todo.isCompleted && todo.completedAt != null) ...[
          const SizedBox(width: 16),
          Icon(
            Icons.check_circle,
            size: 14,
            color: Colors.green.withOpacity(0.7),
          ),
          const SizedBox(width: 4),
          Text(
            'Terminée ${_formatDate(todo.completedAt!)}',
            style: textStyle?.copyWith(color: Colors.green.withOpacity(0.7)),
          ),
        ],
      ],
    );
  }

  /// Menu d'actions (suppression)
  Widget _buildActionsMenu(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'delete':
            onDelete();
            break;
          case 'toggle':
            onToggle();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'toggle',
          child: Row(
            children: [
              Icon(
                todo.isCompleted ? Icons.undo : Icons.check,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(todo.isCompleted ? 'Marquer en cours' : 'Marquer terminée'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete,
                size: 18,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              Text(
                'Supprimer',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ],
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: Icon(Icons.more_vert),
      ),
    );
  }

  /// Formateur de date simple
  /// Logique d'affichage acceptable dans un widget
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jours';
    } else {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }
}