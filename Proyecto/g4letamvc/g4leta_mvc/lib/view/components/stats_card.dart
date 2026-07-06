/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Componente reutilizable
/// StatsCard - Tarjeta de estadísticas con barra de progreso animada.
library;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.streak,
  });

  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionRate;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Resumen de productividad',
                    style: TextStyle(
                      fontSize: AppFontSize.lg,
                      fontWeight: AppFontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tu progreso de hoy',
                    style: TextStyle(
                      fontSize: AppFontSize.sm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x26F59E0B),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: const Color(0x4DF59E0B)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      '🔥',
                      style: TextStyle(fontSize: AppFontSize.md),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${streak}d',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: AppFontWeight.bold,
                        fontSize: AppFontSize.md,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Tasa de completación',
                style: TextStyle(
                  fontSize: AppFontSize.sm,
                  fontWeight: AppFontWeight.medium,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$completionRate%',
                style: const TextStyle(
                  fontSize: AppFontSize.sm,
                  fontWeight: AppFontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: completionRate.toDouble().clamp(0, 100),
            ),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: LinearProgressIndicator(
                  value: value / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.backgroundElevated,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _StatItem(
                value: totalTasks,
                label: 'Total',
                color: AppColors.textPrimary,
                icon: '📋',
              ),
              _StatItem(
                value: completedTasks,
                label: 'Completadas',
                color: AppColors.success,
                icon: '✅',
              ),
              _StatItem(
                value: pendingTasks,
                label: 'Pendientes',
                color: AppColors.warning,
                icon: '⏳',
              ),
              _StatItem(
                value: overdueTasks,
                label: 'Vencidas',
                color: AppColors.danger,
                icon: '⚠️',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  final int value;
  final String label;
  final Color color;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(icon, style: const TextStyle(fontSize: AppFontSize.xl)),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: TextStyle(
              fontSize: AppFontSize.xl,
              fontWeight: AppFontWeight.extrabold,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppFontSize.xs,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
