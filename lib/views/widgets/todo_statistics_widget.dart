import 'package:flutter/material.dart';
import '../../services/dependency_injection.dart';

/// Widget d'affichage des statistiques des tâches
/// Widget "muet" qui affiche les données calculées par le ViewModel
class TodoStatisticsWidget extends StatelessWidget {
  const TodoStatisticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = DependencyInjection.watchTodoViewModel(context);

    // N'afficher les statistiques que s'il y a des tâches
    if (viewModel.totalTodosCount == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: Theme.of(context).colorScheme.primaryContainer,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Barre de progression
          _buildProgressBar(context, viewModel),

          const SizedBox(height: 16),

          // Statistiques détaillées
          _buildStatisticsRow(context, viewModel),
        ],
      ),
    );
  }

  /// Barre de progression des tâches terminées
  Widget _buildProgressBar(BuildContext context, viewModel) {
    final progress = viewModel.totalTodosCount > 0
        ? viewModel.completedTodosCount / viewModel.totalTodosCount
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progression',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        LinearProgressIndicator(
          value: progress,
          backgroundColor: Theme.of(context).colorScheme.surface,
          valueColor: AlwaysStoppedAnimation<Color>(
            _getProgressColor(context, progress),
          ),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }

  /// Ligne des statistiques détaillées
  Widget _buildStatisticsRow(BuildContext context, viewModel) {
    return Row(
      children: [
        Expanded(
          child: _buildStatisticCard(
            context,
            'Total',
            viewModel.totalTodosCount.toString(),
            Icons.list,
            Theme.of(context).colorScheme.primary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _buildStatisticCard(
            context,
            'En cours',
            viewModel.activeTodosCount.toString(),
            Icons.pending,
            Colors.orange,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _buildStatisticCard(
            context,
            'Terminées',
            viewModel.completedTodosCount.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
      ],
    );
  }

  /// Carte de statistique individuelle
  Widget _buildStatisticCard(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Détermine la couleur de la barre de progression selon le pourcentage
  /// Logique d'affichage simple acceptable dans un widget
  Color _getProgressColor(BuildContext context, double progress) {
    if (progress == 1.0) {
      return Colors.green;
    } else if (progress >= 0.7) {
      return Colors.lightGreen;
    } else if (progress >= 0.4) {
      return Colors.orange;
    } else {
      return Theme.of(context).colorScheme.primary;
    }
  }
}