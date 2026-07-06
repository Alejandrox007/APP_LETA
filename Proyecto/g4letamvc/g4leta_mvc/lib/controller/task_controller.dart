/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: CONTROLLER
/// TaskController - Lógica de presentación y gestión de estado para Tareas.
library;

import 'package:flutter/foundation.dart';

import '../model/task.dart';
import '../model/task_repository.dart';

enum FilterType {
  all,
  pending,
  inProgress,
  completed,
  overdue;

  static FilterType fromName(String value) {
    return FilterType.values.firstWhere(
      (FilterType f) => f.name == value,
      orElse: () => FilterType.all,
    );
  }
}

enum SortType { createdAt, dueDate, priority }

@immutable
class TaskStats {
  const TaskStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.inProgress,
    required this.overdue,
    required this.completionRate,
  });

  final int total;
  final int completed;
  final int pending;
  final int inProgress;
  final int overdue;
  final int completionRate;
}

@immutable
class FilterCounts {
  const FilterCounts({
    required this.all,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.overdue,
  });

  final int all;
  final int pending;
  final int inProgress;
  final int completed;
  final int overdue;
}

class TaskController extends ChangeNotifier {
  TaskController({TaskRepository? repository})
    : _repo = repository ?? InMemoryTaskRepository();

  final TaskRepository _repo;

  static const Map<Priority, int> _priorityWeight = <Priority, int>{
    Priority.high: 3,
    Priority.medium: 2,
    Priority.low: 1,
  };

  List<Task> _tasks = <Task>[];
  List<Task> _filteredTasks = <Task>[];
  FilterType _activeFilter = FilterType.all;
  SortType _activeSort = SortType.createdAt;
  bool _isLoading = false;
  String? _error;
  Task? _selectedTask;

  List<Task> get tasks => _filteredTasks;
  List<Task> get allTasks => List<Task>.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  String? get error => _error;
  FilterType get activeFilter => _activeFilter;
  SortType get activeSort => _activeSort;
  Task? get selectedTask => _selectedTask;

  FilterCounts get filterCounts {
    return FilterCounts(
      all: _tasks.length,
      pending: _tasks.where((Task t) => t.status == TaskStatus.pending).length,
      inProgress: _tasks
          .where((Task t) => t.status == TaskStatus.inProgress)
          .length,
      completed: _tasks
          .where((Task t) => t.status == TaskStatus.completed)
          .length,
      overdue: _tasks.where(isTaskOverdue).length,
    );
  }

  TaskStats get stats {
    final int total = _tasks.length;
    final int completed = _tasks
        .where((Task t) => t.status == TaskStatus.completed)
        .length;
    final int pending = _tasks
        .where((Task t) => t.status == TaskStatus.pending)
        .length;
    final int inProgress = _tasks
        .where((Task t) => t.status == TaskStatus.inProgress)
        .length;
    final int overdue = _tasks.where(isTaskOverdue).length;
    final int completionRate = total == 0
        ? 0
        : ((completed * 100) / total).round();
    return TaskStats(
      total: total,
      completed: completed,
      pending: pending,
      inProgress: inProgress,
      overdue: overdue,
      completionRate: completionRate,
    );
  }

  // ─── Operaciones de Modelo ────────────────────────────────────────────

  Future<void> fetchTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final List<Task> all = await _repo.findAll();
      _tasks = all;
      _applyFilterAndSort();
    } catch (e) {
      _error = 'Error al cargar las tareas. Intente de nuevo.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Task?> createTask(CreateTaskDto dto) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final Task newTask = await _repo.create(dto);
      _tasks = <Task>[newTask, ..._tasks];
      _applyFilterAndSort();
      return newTask;
    } catch (e) {
      _error = 'No se pudo crear la tarea.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTask(String id, UpdateTaskDto dto) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final Task updated = await _repo.update(id, dto);
      _tasks = _tasks
          .map((Task t) => t.id == id ? updated : t)
          .toList(growable: false);
      _applyFilterAndSort();
      if (_selectedTask?.id == id) {
        _selectedTask = updated;
      }
      return true;
    } catch (e) {
      _error = 'No se pudo actualizar la tarea.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTask(String id) async {
    _error = null;
    notifyListeners();
    try {
      await _repo.delete(id);
      _tasks = _tasks.where((Task t) => t.id != id).toList(growable: false);
      _applyFilterAndSort();
      return true;
    } catch (e) {
      _error = 'No se pudo eliminar la tarea.';
      return false;
    }
  }

  Future<void> toggleComplete(String id) async {
    final Task? task = _findById(id);
    if (task == null) return;
    final TaskStatus newStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;
    await updateTask(id, UpdateTaskDto(status: newStatus));
  }

  // ─── Operaciones de Presentación ──────────────────────────────────────

  void applyFilter(FilterType filter) {
    _activeFilter = filter;
    _applyFilterAndSort();
    notifyListeners();
  }

  void applySort(SortType sort) {
    _activeSort = sort;
    _applyFilterAndSort();
    notifyListeners();
  }

  void selectTask(Task? task) {
    _selectedTask = task;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── Lógica de Filtrado y Ordenamiento ────────────────────────────────

  void _applyFilterAndSort() {
    List<Task> result = List<Task>.from(_tasks);

    switch (_activeFilter) {
      case FilterType.all:
        break;
      case FilterType.pending:
        result = result
            .where((Task t) => t.status == TaskStatus.pending)
            .toList();
        break;
      case FilterType.inProgress:
        result = result
            .where((Task t) => t.status == TaskStatus.inProgress)
            .toList();
        break;
      case FilterType.completed:
        result = result
            .where((Task t) => t.status == TaskStatus.completed)
            .toList();
        break;
      case FilterType.overdue:
        result = result.where(isTaskOverdue).toList();
        break;
    }

    result.sort((Task a, Task b) {
      switch (_activeSort) {
        case SortType.dueDate:
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        case SortType.priority:
          return (_priorityWeight[b.priority] ?? 0) -
              (_priorityWeight[a.priority] ?? 0);
        case SortType.createdAt:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    _filteredTasks = result;
  }

  Task? _findById(String id) {
    for (final Task t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }
}
