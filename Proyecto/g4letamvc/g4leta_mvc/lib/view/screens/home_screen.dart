/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Pantalla principal
/// HomeScreen - Lista de tareas, estadísticas, filtros y FAB.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controller/task_controller.dart';
import '../../controller/user_controller.dart';
import '../../model/task.dart';
import '../../navigation/route_names.dart';
import '../../navigation/task_detail_args.dart';
import '../../theme/app_colors.dart';
import '../components/empty_state.dart';
import '../components/filter_bar.dart';
import '../components/stats_card.dart';
import '../components/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TaskController>().fetchTasks();
      context.read<UserController>().fetchProfile();
    });
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundCard,
          title: const Text('Eliminar tarea'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar esta tarea?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
    if ((ok ?? false) && mounted) {
      await context.read<TaskController>().deleteTask(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskController, UserController>(
      builder:
          (
            BuildContext context,
            TaskController taskCtrl,
            UserController userCtrl,
            _,
          ) {
            final err = taskCtrl.error;
            if (err != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                taskCtrl.clearError();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(err),
                      backgroundColor: AppColors.danger,
                    ),
                  );
              });
            }

            return Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: taskCtrl.isLoading && taskCtrl.allTasks.isEmpty
                    ? const _LoadingView()
                    : RefreshIndicator(
                        onRefresh: taskCtrl.fetchTasks,
                        color: AppColors.primary,
                        backgroundColor: AppColors.backgroundCard,
                        child: _TaskList(
                          taskCtrl: taskCtrl,
                          userCtrl: userCtrl,
                          onDelete: (String id) => _confirmDelete(context, id),
                        ),
                      ),
              ),
              floatingActionButton: FloatingActionButton(
                backgroundColor: AppColors.primary,
                elevation: 6,
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    RouteNames.taskDetail,
                    arguments: const TaskDetailArgs(
                      mode: TaskDetailMode.create,
                    ),
                  );
                },
                child: const Text(
                  '+',
                  style: TextStyle(
                    fontSize: 32,
                    color: AppColors.textOnPrimary,
                    fontWeight: AppFontWeight.regular,
                    height: 1,
                  ),
                ),
              ),
            );
          },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: AppSpacing.md),
          Text(
            'Cargando tareas...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppFontSize.md,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.taskCtrl,
    required this.userCtrl,
    required this.onDelete,
  });

  final TaskController taskCtrl;
  final UserController userCtrl;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: taskCtrl.tasks.length + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return _HomeHeader(taskCtrl: taskCtrl, userCtrl: userCtrl);
        }
        final task = taskCtrl.tasks[index - 1];
        return TaskCard(
          key: ValueKey<String>(task.id),
          task: task,
          onPress: (Task t) {
            Navigator.of(context).pushNamed(
              RouteNames.taskDetail,
              arguments: TaskDetailArgs(
                mode: TaskDetailMode.edit,
                taskId: t.id,
              ),
            );
          },
          onToggleComplete: taskCtrl.toggleComplete,
          onDelete: onDelete,
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.taskCtrl, required this.userCtrl});

  final TaskController taskCtrl;
  final UserController userCtrl;

  String _emptyTitle(FilterType filter) {
    switch (filter) {
      case FilterType.completed:
        return '¡Sin completadas aún!';
      case FilterType.overdue:
        return '¡Sin vencidas! Excelente.';
      case FilterType.all:
      case FilterType.pending:
      case FilterType.inProgress:
        return '¡Sin tareas aquí!';
    }
  }

  String _emptySubtitle(FilterType filter) {
    if (filter == FilterType.all) {
      return 'Crea tu primera tarea con el botón +';
    }
    return 'Cambia el filtro para ver otras tareas.';
  }

  @override
  Widget build(BuildContext context) {
    final stats = taskCtrl.stats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Buenos días,',
                    style: TextStyle(
                      fontSize: AppFontSize.sm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${userCtrl.displayName} 👋',
                    style: const TextStyle(
                      fontSize: AppFontSize.xxl,
                      fontWeight: AppFontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Material(
                color: AppColors.primaryGlow,
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.primary, width: 2),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () =>
                      Navigator.of(context).pushNamed(RouteNames.profile),
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    child: Text(
                      userCtrl.avatarInitials,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: AppFontWeight.bold,
                        fontSize: AppFontSize.md,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        StatsCard(
          totalTasks: stats.total,
          completedTasks: stats.completed,
          pendingTasks: stats.pending,
          overdueTasks: stats.overdue,
          completionRate: stats.completionRate,
          streak: context
              .read<UserController>()
              .computeStats(taskCtrl.allTasks)
              .streak,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Mis Tareas',
                style: TextStyle(
                  fontSize: AppFontSize.lg,
                  fontWeight: AppFontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${taskCtrl.tasks.length} tareas',
                style: const TextStyle(
                  fontSize: AppFontSize.sm,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        FilterBar(
          activeFilter: taskCtrl.activeFilter,
          onFilterChange: taskCtrl.applyFilter,
          counts: taskCtrl.filterCounts,
        ),
        if (taskCtrl.tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: EmptyState(
              icon: '🎉',
              title: _emptyTitle(taskCtrl.activeFilter),
              subtitle: _emptySubtitle(taskCtrl.activeFilter),
            ),
          ),
      ],
    );
  }
}
