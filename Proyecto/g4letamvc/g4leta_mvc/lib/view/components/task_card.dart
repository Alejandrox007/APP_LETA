/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Componente reutilizable
/// TaskCard - Tarjeta de tarea con animación de press.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../model/task.dart';
import '../../theme/app_colors.dart';

class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onPress,
    required this.onToggleComplete,
    required this.onDelete,
  });

  final Task task;
  final ValueChanged<Task> onPress;
  final ValueChanged<String> onToggleComplete;
  final ValueChanged<String> onDelete;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  double _scale = 1;

  static const Map<Priority, _PriorityConfig> _priorityConfigs =
      <Priority, _PriorityConfig>{
        Priority.high: _PriorityConfig(
          color: AppColors.priorityHigh,
          label: 'Alta',
          bg: AppColors.dangerBg,
        ),
        Priority.medium: _PriorityConfig(
          color: AppColors.priorityMedium,
          label: 'Media',
          bg: AppColors.warningBg,
        ),
        Priority.low: _PriorityConfig(
          color: AppColors.priorityLow,
          label: 'Baja',
          bg: AppColors.successBg,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final pCfg = _priorityConfigs[task.priority]!;
    final overdue = isTaskOverdue(task);
    final isCompleted = task.status == TaskStatus.completed;

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Opacity(
        opacity: isCompleted ? 0.6 : 1.0,
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadow.small,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () => widget.onPress(task),
              onTapDown: (_) => setState(() => _scale = 0.97),
              onTapUp: (_) => setState(() => _scale = 1.0),
              onTapCancel: () => setState(() => _scale = 1.0),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: pCfg.color,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.lg),
                          bottomLeft: Radius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _Checkbox(
                                  isCompleted: isCompleted,
                                  onTap: () => widget.onToggleComplete(task.id),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    task.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: AppFontSize.md,
                                      fontWeight: AppFontWeight.semibold,
                                      color: AppColors.textPrimary,
                                      height: 1.4,
                                      decoration: isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (task.description.isNotEmpty) ...<Widget>[
                              const SizedBox(height: AppSpacing.xs),
                              Padding(
                                padding: const EdgeInsets.only(left: 30),
                                child: Text(
                                  task.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: AppFontSize.sm,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xs,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      _Pill(
                                        label: pCfg.label,
                                        color: pCfg.color,
                                        bg: pCfg.bg,
                                      ),
                                      for (final String tag in task.tags.take(
                                        2,
                                      ))
                                        _Pill(
                                          label: '#$tag',
                                          color: AppColors.primaryLight,
                                          bg: AppColors.primaryGlow,
                                        ),
                                      if (task.dueDate != null)
                                        _Pill(
                                          label:
                                              '${overdue && !isCompleted ? '⚠ ' : '📅 '}'
                                              '${DateFormat('dd MMM', 'es').format(task.dueDate!)}',
                                          color: overdue && !isCompleted
                                              ? AppColors.danger
                                              : AppColors.textSecondary,
                                          bg: overdue && !isCompleted
                                              ? AppColors.dangerBg
                                              : AppColors.backgroundElevated,
                                          bold: overdue && !isCompleted,
                                        ),
                                    ],
                                  ),
                                ),
                                InkResponse(
                                  radius: 18,
                                  onTap: () => widget.onDelete(task.id),
                                  child: const Padding(
                                    padding: EdgeInsets.all(AppSpacing.xs),
                                    child: Text(
                                      '🗑',
                                      style: TextStyle(
                                        fontSize: AppFontSize.md,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityConfig {
  const _PriorityConfig({
    required this.color,
    required this.label,
    required this.bg,
  });
  final Color color;
  final String label;
  final Color bg;
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.bg,
    this.bold = false,
  });
  final String label;
  final Color color;
  final Color bg;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppFontSize.xs,
          fontWeight: bold ? AppFontWeight.semibold : AppFontWeight.medium,
          color: color,
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.isCompleted, required this.onTap});
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 22,
        height: 22,
        margin: const EdgeInsets.only(top: 1),
        decoration: BoxDecoration(
          color: isCompleted ? AppColors.primary : Colors.transparent,
          border: Border.all(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        alignment: Alignment.center,
        child: isCompleted
            ? const Text(
                '✓',
                style: TextStyle(
                  color: AppColors.textOnPrimary,
                  fontSize: AppFontSize.xs,
                  fontWeight: AppFontWeight.bold,
                ),
              )
            : null,
      ),
    );
  }
}
