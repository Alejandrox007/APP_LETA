/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Pantalla de perfil
/// ProfileScreen - Perfil de usuario y métricas de productividad.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/task_controller.dart';
import '../../controller/user_controller.dart';
import '../../theme/app_colors.dart';
import '../components/stats_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UserController>().fetchProfile();
      context.read<TaskController>().fetchTasks();
    });
  }

  static const List<({String label, String value, String source, String icon})>
  _mvcMetrics = <({String label, String value, String source, String icon})>[
    (
      label: 'Reducción Complejidad Ciclomática',
      value: '28%',
      source: 'Zhang et al., 2024',
      icon: '📉',
    ),
    (
      label: 'Ahorro en Cambios de UI',
      value: '35%',
      source: 'Jabangwe et al., 2022',
      icon: '⚡',
    ),
    (
      label: 'Reducción Deuda Técnica',
      value: '3x',
      source: 'Minelli et al., 2018',
      icon: '🛡',
    ),
    (
      label: 'Cobertura de Mantenimiento',
      value: '80%',
      source: 'Pressman & Maxim, 2020',
      icon: '🔧',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserController, TaskController>(
      builder:
          (
            BuildContext context,
            UserController userCtrl,
            TaskController taskCtrl,
            _,
          ) {
            final stats = userCtrl.computeStats(taskCtrl.allTasks);
            return Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: Column(
                  children: <Widget>[
                    _Header(onBack: () => Navigator.of(context).pop()),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: <Widget>[
                          _ProfileCard(
                            initials: userCtrl.avatarInitials,
                            name: userCtrl.user?.name ?? 'Usuario TaskFlow',
                            email:
                                userCtrl.user?.email ?? 'usuario@taskflow.app',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const _SectionTitle('📊 Estadísticas'),
                          StatsCard(
                            totalTasks: stats.totalTasks,
                            completedTasks: stats.completedTasks,
                            pendingTasks: stats.pendingTasks,
                            overdueTasks: stats.overdueTasks,
                            completionRate: stats.completionRate,
                            streak: stats.streak,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const _SectionTitle('🔬 Métricas MVC (del paper)'),
                          const _SectionSubtitle(
                            'Beneficios medibles del patrón MVC según la RSL '
                            'con metodología PRISMA',
                          ),
                          for (final ({
                                String label,
                                String value,
                                String source,
                                String icon,
                              })
                              metric
                              in _mvcMetrics) ...<Widget>[
                            _MetricCard(
                              label: metric.label,
                              value: metric.value,
                              source: metric.source,
                              icon: metric.icon,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          const _SectionTitle('🏗 Arquitectura del Prototipo'),
                          const _ArchitectureCard(),
                          const SizedBox(height: AppSpacing.md),
                          const _IsoCard(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Material(
            color: AppColors.backgroundCard,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: const Text(
                  '←',
                  style: TextStyle(
                    fontSize: AppFontSize.xl,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const Text(
            'Mi Perfil',
            style: TextStyle(
              fontSize: AppFontSize.lg,
              fontWeight: AppFontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.initials,
    required this.name,
    required this.email,
  });
  final String initials;
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.medium,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: AppFontSize.xxl,
                fontWeight: AppFontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            name,
            style: const TextStyle(
              fontSize: AppFontSize.xl,
              fontWeight: AppFontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            email,
            style: const TextStyle(
              fontSize: AppFontSize.sm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: AppColors.primary),
            ),
            child: const Text(
              '⭐ Desarrollador MVC',
              style: TextStyle(
                fontSize: AppFontSize.sm,
                color: AppColors.primary,
                fontWeight: AppFontWeight.semibold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: AppFontSize.lg,
          fontWeight: AppFontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _SectionSubtitle extends StatelessWidget {
  const _SectionSubtitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: AppFontSize.sm,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.source,
    required this.icon,
  });
  final String label;
  final String value;
  final String source;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.backgroundElevated,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(icon, style: const TextStyle(fontSize: AppFontSize.xl)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: AppFontSize.sm,
                    fontWeight: AppFontWeight.semibold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  source,
                  style: const TextStyle(
                    fontSize: AppFontSize.xs,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: AppFontSize.xl,
              fontWeight: AppFontWeight.extrabold,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchitectureCard extends StatelessWidget {
  const _ArchitectureCard();

  static const List<({String layer, String files, Color color, String icon})>
  _layers = <({String layer, String files, Color color, String icon})>[
    (
      layer: 'Model',
      files: 'task.dart, user.dart, *_repository.dart (in-memory)',
      color: AppColors.accent,
      icon: '🗃',
    ),
    (
      layer: 'View',
      files: 'home_screen.dart, task_detail_screen.dart, profile_screen.dart',
      color: AppColors.primary,
      icon: '🎨',
    ),
    (
      layer: 'Controller',
      files: 'task_controller.dart, user_controller.dart (ChangeNotifier)',
      color: AppColors.warning,
      icon: '⚙️',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final ({String layer, String files, Color color, String icon})
              layer
              in _layers) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: layer.color.withAlpha(0x20),
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: layer.color),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    layer.icon,
                    style: const TextStyle(fontSize: AppFontSize.md),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    layer.layer,
                    style: TextStyle(
                      fontSize: AppFontSize.sm,
                      fontWeight: AppFontWeight.bold,
                      color: layer.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              layer.files,
              style: const TextStyle(
                fontSize: AppFontSize.xs,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _IsoCard extends StatelessWidget {
  const _IsoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.info),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '📐 ISO/IEC 25010',
            style: TextStyle(
              fontSize: AppFontSize.md,
              fontWeight: AppFontWeight.bold,
              color: AppColors.info,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Este prototipo mide cohesión (LCOM) y acoplamiento (CBO) como '
            'métricas de mantenibilidad siguiendo el estándar internacional '
            'de calidad del software.',
            style: TextStyle(
              fontSize: AppFontSize.sm,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
