/// Tests del TaskController SIN instanciar widgets.
/// Esto demuestra la afirmación central del paper: el Controller
/// es testeable de forma aislada gracias al patrón MVC.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:g4leta_mvc/controller/task_controller.dart';
import 'package:g4leta_mvc/model/task.dart';
import 'package:g4leta_mvc/model/task_repository.dart';

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository([this._initial = const <Task>[]]);
  final List<Task> _initial;
  final List<Task> _store = <Task>[];
  int calls = 0;
  bool throwOnNext = false;

  @override
  Future<List<Task>> findAll() async {
    calls++;
    if (throwOnNext) {
      throwOnNext = false;
      throw StateError('boom');
    }
    if (_store.isEmpty && _initial.isNotEmpty) {
      _store.addAll(_initial);
    }
    return List<Task>.unmodifiable(_store);
  }

  @override
  Future<Task?> findById(String id) async {
    for (final t in _store) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Future<Task> create(CreateTaskDto dto) async {
    final t = createTask(dto);
    _store.insert(0, t);
    return t;
  }

  @override
  Future<Task> update(String id, UpdateTaskDto dto) async {
    final i = _store.indexWhere((Task t) => t.id == id);
    if (i == -1) throw StateError('not found');
    final t = _store[i].copyWith(
      title: dto.title,
      description: dto.description,
      priority: dto.priority,
      status: dto.status,
      dueDate: dto.dueDate,
      clearDueDate: dto.clearDueDate,
      tags: dto.tags,
      updatedAt: DateTime.now(),
    );
    _store[i] = t;
    return t;
  }

  @override
  Future<void> delete(String id) async {
    _store.removeWhere((Task t) => t.id == id);
  }
}

Task _task({
  String id = 't1',
  String title = 'A',
  TaskStatus status = TaskStatus.pending,
  Priority priority = Priority.medium,
  DateTime? dueDate,
  DateTime? updatedAt,
}) {
  final now = updatedAt ?? DateTime.now();
  final base = createTask(
    CreateTaskDto(title: title, priority: priority, dueDate: dueDate),
  );
  return Task(
    id: id,
    title: base.title,
    description: base.description,
    priority: base.priority,
    status: status,
    dueDate: base.dueDate,
    createdAt: base.createdAt,
    updatedAt: now,
    categoryId: base.categoryId,
    tags: base.tags,
  );
}

void main() {
  group('TaskController', () {
    test('fetchTasks carga y notifica listeners', () async {
      final repo = _FakeTaskRepository(<Task>[_task()]);
      final controller = TaskController(repository: repo);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.fetchTasks();

      expect(controller.allTasks, hasLength(1));
      expect(controller.tasks, hasLength(1));
      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('fetchTasks reporta error y no rompe', () async {
      final repo = _FakeTaskRepository();
      repo.throwOnNext = true;
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();
      expect(controller.error, isNotNull);
      expect(controller.isLoading, isFalse);
    });

    test('createTask agrega al inicio y aplica filtro', () async {
      final controller = TaskController(repository: _FakeTaskRepository());
      await controller.fetchTasks();

      final created = await controller.createTask(
        const CreateTaskDto(title: 'Nueva'),
      );
      expect(created, isNotNull);
      expect(controller.allTasks.first.title, 'Nueva');
    });

    test('updateTask cambia el status y mueve selección', () async {
      final controller = TaskController(
        repository: _FakeTaskRepository(<Task>[_task()]),
      );
      await controller.fetchTasks();
      final id = controller.allTasks.first.id;

      final ok = await controller.updateTask(
        id,
        const UpdateTaskDto(status: TaskStatus.completed),
      );
      expect(ok, isTrue);
      expect(controller.allTasks.first.status, TaskStatus.completed);
    });

    test('deleteTask remueve la tarea', () async {
      final controller = TaskController(
        repository: _FakeTaskRepository(<Task>[_task()]),
      );
      await controller.fetchTasks();
      final id = controller.allTasks.first.id;
      final ok = await controller.deleteTask(id);
      expect(ok, isTrue);
      expect(controller.allTasks, isEmpty);
    });

    test('toggleComplete alterna el estado', () async {
      final controller = TaskController(
        repository: _FakeTaskRepository(<Task>[_task()]),
      );
      await controller.fetchTasks();
      final id = controller.allTasks.first.id;

      await controller.toggleComplete(id);
      expect(controller.allTasks.first.status, TaskStatus.completed);

      await controller.toggleComplete(id);
      expect(controller.allTasks.first.status, TaskStatus.pending);
    });

    test('applyFilter filtra por estado', () async {
      final repo = _FakeTaskRepository(<Task>[
        _task(title: 'p1', status: TaskStatus.pending),
        _task(title: 'c1', status: TaskStatus.completed),
      ]);
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();

      controller.applyFilter(FilterType.completed);
      expect(controller.tasks, hasLength(1));
      expect(controller.tasks.first.status, TaskStatus.completed);
    });

    test('applySort por prioridad ordena high → low', () async {
      final repo = _FakeTaskRepository(<Task>[
        _task(title: 'low', priority: Priority.low),
        _task(title: 'high', priority: Priority.high),
        _task(title: 'mid', priority: Priority.medium),
      ]);
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();
      controller.applySort(SortType.priority);
      expect(controller.tasks.map((Task t) => t.priority).toList(), <Priority>[
        Priority.high,
        Priority.medium,
        Priority.low,
      ]);
    });

    test('filterCounts expone conteos consistentes', () async {
      final repo = _FakeTaskRepository(<Task>[
        _task(title: 'a', status: TaskStatus.pending),
        _task(title: 'b', status: TaskStatus.completed),
        _task(title: 'c', status: TaskStatus.completed),
      ]);
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();
      final c = controller.filterCounts;
      expect(c.all, 3);
      expect(c.pending, 1);
      expect(c.completed, 2);
    });

    test('stats calcula completionRate', () async {
      final repo = _FakeTaskRepository(<Task>[
        _task(title: 'a', status: TaskStatus.completed),
        _task(title: 'b', status: TaskStatus.completed),
        _task(title: 'c', status: TaskStatus.pending),
        _task(title: 'd', status: TaskStatus.pending),
      ]);
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();
      expect(controller.stats.completed, 2);
      expect(controller.stats.total, 4);
      expect(controller.stats.completionRate, 50);
    });

    test('clearError limpia el mensaje', () async {
      final repo = _FakeTaskRepository();
      repo.throwOnNext = true;
      final controller = TaskController(repository: repo);
      await controller.fetchTasks();
      expect(controller.error, isNotNull);
      controller.clearError();
      expect(controller.error, isNull);
    });
  });
}
