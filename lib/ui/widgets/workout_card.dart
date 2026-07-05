import 'package:flutter/material.dart';
import '../../models/workout_session.dart';
import '../../core/app_theme.dart';
import 'package:intl/intl.dart';

class WorkoutCard extends StatelessWidget {
  final WorkoutSession session;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const WorkoutCard({
    super.key,
    required this.session,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: AppTheme.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: onTap,
        onLongPress: onLongPress,
        title: Text(
          session.routineName ?? 'Quick Start',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  DateFormat('EEE, MMM d • HH:mm').format(session.startTime),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.fitness_center_outlined, size: 14, color: AppTheme.accent),
                const SizedBox(width: 6),
                Text(
                  '${session.sets.length} Sets • ${session.totalVolume.toStringAsFixed(0)} kg Volume',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      ),
    );
  }
}
