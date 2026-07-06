/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: VIEW - Pantalla de detalle
/// TaskDetailScreen - Crear / Editar tarea.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controller/task_controller.dart';
import '../../model/task.dart';
import '../../navigation/task_detail_args.dart';
import '../../theme/app_colors.dart';
import '../components/primary_button.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.args});
  final TaskDetailArgs args;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _dueDateCtrl;
  late final TextEditingController _tagsCtrl;
  Priority _priority = Priority.medium;
  TaskStatus _status = TaskStatus.pending;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _descriptionCtrl = TextEditingController();
    _dueDateCtrl = TextEditingController();
    _tagsCtrl = TextEditingController();
    if (widget.args.mode == TaskDetailMode.edit && widget.args.taskId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctrl = context.read<TaskController>();
        Task? found;
        for (final t in ctrl.allTasks) {
          if (t.id == widget.args.taskId) {
            found = t;
            break;
          }
        }
        if (found != null) {
          // Capturar como local no-nullable: las promociones de nulidad
          // no se propagan dentro de closures en Dart.
          final task = found;
          setState(() {
            _titleCtrl.text = task.title;
            _descriptionCtrl.text = task.description;
            _priority = task.priority;
            _status = task.status;
            _dueDateCtrl.text = task.dueDate == null
                ? ''
                : DateFormat('yyyy-MM-dd').format(task.dueDate!);
            _tagsCtrl.text = task.tags.join(', ');
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _dueDateCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _showSnack('El título de la tarea es obligatorio.');
      return;
    }

    final tags = _tagsCtrl.text
        .split(',')
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();

    final dueDate = _dueDateCtrl.text.trim().isEmpty
        ? null
        : DateTime.tryParse(_dueDateCtrl.text.trim());

    final ctrl = context.read<TaskController>();
    final isEditing = widget.args.mode == TaskDetailMode.edit;

    final ok = isEditing
        ? await ctrl.updateTask(
            widget.args.taskId!,
            UpdateTaskDto(
              title: title,
              description: _descriptionCtrl.text.trim(),
              priority: _priority,
              status: _status,
              dueDate: dueDate,
              tags: tags,
            ),
          )
        : (await ctrl.createTask(
                CreateTaskDto(
                  title: title,
                  description: _descriptionCtrl.text.trim(),
                  priority: _priority,
                  dueDate: dueDate,
                  tags: tags,
                ),
              )) !=
              null;

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
      return;
    }

    // Mostrar el error del controller al usuario (antes no había feedback).
    final errMsg = ctrl.error;
    debugPrint('[TaskDetailScreen] save failed: $errMsg');
    if (errMsg != null && errMsg.isNotEmpty) {
      _showSnack(errMsg, isError: true);
    } else {
      _showSnack(
        isEditing
            ? 'No se pudo guardar la tarea.'
            : 'No se pudo crear la tarea.',
        isError: true,
      );
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.danger : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.args.mode == TaskDetailMode.edit;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _Header(
              title: isEditing ? 'Editar Tarea' : 'Nueva Tarea',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _Label('Título *'),
                    TextField(
                      controller: _titleCtrl,
                      autofocus: !isEditing,
                      maxLength: 100,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: '¿Qué necesitas hacer?',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _Label('Descripción'),
                    TextField(
                      controller: _descriptionCtrl,
                      maxLines: 4,
                      maxLength: 500,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Añade más detalles...',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _Label('Prioridad'),
                    _PrioritySelector(
                      value: _priority,
                      onChanged: (Priority p) => setState(() => _priority = p),
                    ),
                    if (isEditing) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      const _Label('Estado'),
                      _StatusSelector(
                        value: _status,
                        onChanged: (TaskStatus s) =>
                            setState(() => _status = s),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    const _Label('📅 Fecha límite (YYYY-MM-DD)'),
                    TextField(
                      controller: _dueDateCtrl,
                      maxLength: 10,
                      keyboardType: TextInputType.datetime,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp('[0-9-]')),
                      ],
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Ej: 2026-07-15',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _Label('🏷 Etiquetas (separadas por coma)'),
                    TextField(
                      controller: _tagsCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Ej: MVC, Flutter, análisis',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Consumer<TaskController>(
                      builder: (BuildContext context, TaskController ctrl, _) {
                        return Column(
                          children: <Widget>[
                            PrimaryButton(
                              label: isEditing
                                  ? 'Guardar cambios'
                                  : 'Crear tarea',
                              icon: isEditing ? '💾' : '✚',
                              loading: ctrl.isLoading,
                              onPressed: () => _save(),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            PrimaryButton(
                              label: 'Cancelar',
                              variant: PrimaryButtonVariant.ghost,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack});
  final String title;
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
          Text(
            title,
            style: const TextStyle(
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

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: AppFontSize.sm,
          fontWeight: AppFontWeight.semibold,
          color: AppColors.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.value, required this.onChanged});
  final Priority value;
  final ValueChanged<Priority> onChanged;

  static const List<({Priority value, String label, Color color, String icon})>
  _options = <({Priority value, String label, Color color, String icon})>[
    (
      value: Priority.high,
      label: 'Alta',
      color: AppColors.priorityHigh,
      icon: '🔴',
    ),
    (
      value: Priority.medium,
      label: 'Media',
      color: AppColors.priorityMedium,
      icon: '🟡',
    ),
    (
      value: Priority.low,
      label: 'Baja',
      color: AppColors.priorityLow,
      icon: '🟢',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final ({Priority value, String label, Color color, String icon})
            opt
            in _options)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: _OptionChip(
                label: opt.label,
                icon: opt.icon,
                color: opt.color,
                selected: value == opt.value,
                onTap: () => onChanged(opt.value),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({required this.value, required this.onChanged});
  final TaskStatus value;
  final ValueChanged<TaskStatus> onChanged;

  static const List<({TaskStatus value, String label, String icon})> _options =
      <({TaskStatus value, String label, String icon})>[
        (value: TaskStatus.pending, label: 'Pendiente', icon: '⏳'),
        (value: TaskStatus.inProgress, label: 'En progreso', icon: '🔄'),
        (value: TaskStatus.completed, label: 'Completada', icon: '✅'),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final ({TaskStatus value, String label, String icon}) opt
            in _options)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _StatusRow(
              label: opt.label,
              icon: opt.icon,
              selected: value == opt.value,
              onTap: () => onChanged(opt.value),
            ),
          ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withAlpha(0x20) : AppColors.backgroundCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? color : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(icon, style: const TextStyle(fontSize: AppFontSize.md)),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: AppFontSize.sm,
                  fontWeight: selected
                      ? AppFontWeight.bold
                      : AppFontWeight.medium,
                  color: selected ? color : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryGlow : AppColors.backgroundCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Text(icon, style: const TextStyle(fontSize: AppFontSize.md)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFontSize.md,
                    fontWeight: selected
                        ? AppFontWeight.semibold
                        : AppFontWeight.medium,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (selected)
                const Text(
                  '✓',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: AppFontSize.lg,
                    fontWeight: AppFontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
