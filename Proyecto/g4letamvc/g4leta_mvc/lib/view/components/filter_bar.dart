/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Componente reutilizable
/// FilterBar - Chips horizontales de filtro.
library;

import 'package:flutter/material.dart';

import '../../controller/task_controller.dart';
import '../../theme/app_colors.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.activeFilter,
    required this.onFilterChange,
    required this.counts,
  });

  final FilterType activeFilter;
  final ValueChanged<FilterType> onFilterChange;
  final FilterCounts counts;

  static const List<_FilterEntry> _filters = <_FilterEntry>[
    _FilterEntry(FilterType.all, 'Todas', '📋'),
    _FilterEntry(FilterType.pending, 'Pendientes', '⏳'),
    _FilterEntry(FilterType.inProgress, 'En curso', '🔄'),
    _FilterEntry(FilterType.completed, 'Completadas', '✅'),
    _FilterEntry(FilterType.overdue, 'Vencidas', '⚠️'),
  ];

  int _countFor(FilterType key) {
    switch (key) {
      case FilterType.all:
        return counts.all;
      case FilterType.pending:
        return counts.pending;
      case FilterType.inProgress:
        return counts.inProgress;
      case FilterType.completed:
        return counts.completed;
      case FilterType.overdue:
        return counts.overdue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final entry = _filters[index];
          final isActive = activeFilter == entry.key;
          final count = _countFor(entry.key);
          final isOverdueWithCount =
              entry.key == FilterType.overdue && count > 0;

          return _FilterChip(
            label: entry.label,
            icon: entry.icon,
            count: count,
            isActive: isActive,
            highlightOverdue: isOverdueWithCount,
            onTap: () => onFilterChange(entry.key),
          );
        },
      ),
    );
  }
}

class _FilterEntry {
  const _FilterEntry(this.key, this.label, this.icon);
  final FilterType key;
  final String label;
  final String icon;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.count,
    required this.isActive,
    required this.highlightOverdue,
    required this.onTap,
  });

  final String label;
  final String icon;
  final int count;
  final bool isActive;
  final bool highlightOverdue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlightOverdue
        ? AppColors.danger
        : (isActive ? AppColors.primary : AppColors.border);
    final background = isActive
        ? AppColors.primaryGlow
        : AppColors.backgroundCard;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: <Widget>[
              Text(icon, style: const TextStyle(fontSize: AppFontSize.sm)),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: AppFontSize.sm,
                  fontWeight: isActive
                      ? AppFontWeight.semibold
                      : AppFontWeight.medium,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
              if (count > 0) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.backgroundElevated,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: AppFontSize.xs,
                      fontWeight: AppFontWeight.bold,
                      color: isActive
                          ? AppColors.textOnPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
