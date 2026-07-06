/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: MODEL
/// TaskRepository - Abstracción de persistencia para Tareas.
///
/// Almacenamiento en memoria (List<Task>). Los datos se pierden al cerrar la app.
library;

import 'task.dart';

abstract class TaskRepository {
  Future<List<Task>> findAll();
  Future<Task?> findById(String id);
  Future<Task> create(CreateTaskDto dto);
  Future<Task> update(String id, UpdateTaskDto dto);
  Future<void> delete(String id);
}

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({List<Task>? seed})
      : _tasks = List<Task>.of(seed ?? _defaultSeed());

  final List<Task> _tasks;

  @override
  Future<List<Task>> findAll() async {
    return List<Task>.unmodifiable(_tasks);
  }

  @override
  Future<Task?> findById(String id) async {
    for (final Task t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Future<Task> create(CreateTaskDto dto) async {
    final Task newTask = createTask(dto);
    _tasks.insert(0, newTask);
    return newTask;
  }

  @override
  Future<Task> update(String id, UpdateTaskDto dto) async {
    final int i = _tasks.indexWhere((Task t) => t.id == id);
    if (i == -1) {
      throw StateError('Task $id not found');
    }
    final Task current = _tasks[i];
    final DateTime? newDue =
        dto.clearDueDate ? null : (dto.dueDate ?? current.dueDate);
    final Task updated = current.copyWith(
      title: dto.title,
      description: dto.description,
      priority: dto.priority,
      status: dto.status,
      dueDate: newDue,
      clearDueDate: dto.clearDueDate,
      tags: dto.tags,
      updatedAt: DateTime.now(),
    );
    _tasks[i] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    _tasks.removeWhere((Task t) => t.id == id);
  }

  static List<Task> _defaultSeed() {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = now.add(const Duration(days: 1));
    final DateTime yesterday = now.subtract(const Duration(days: 1));

    return <Task>[
      createTask(CreateTaskDto(
        title: 'Revisar métricas de mantenibilidad',
        description:
            'Analizar complejidad ciclomática con dart_code_metrics y comparar con implementación sin patrón.',
        priority: Priority.high,
        dueDate: tomorrow,
        tags: const <String>['MVC', 'Flutter', 'análisis'],
      )),
      createTask(CreateTaskDto(
        title: 'Implementar capa Controller de TaskFlow',
        description:
            'Crear TaskController con métodos fetch, create, update, delete desacoplados de la UI.',
        priority: Priority.high,
        dueDate: now,
        tags: const <String>['MVC', 'controller'],
      )),
      createTask(CreateTaskDto(
        title: 'Documentar patrón MVC en Flutter',
        description:
            'Escribir sección 3 del paper con diagrama de flujo de control e intermediación del estado.',
        priority: Priority.medium,
        dueDate: yesterday,
        tags: const <String>['paper', 'documentación'],
      )),
      createTask(const CreateTaskDto(
        title: 'Configurar Zotero con referencias PRISMA',
        description:
            'Organizar 9 estudios empíricos seleccionados y crear carpetas por categoría.',
        priority: Priority.low,
        tags: <String>['bibliografía', 'PRISMA'],
      )),
      createTask(const CreateTaskDto(
        title: 'Pruebas unitarias del controlador',
        description:
            'Escribir tests sin instanciar widgets: ventaja clave de MVC en Flutter.',
        priority: Priority.medium,
        tags: <String>['testing', 'MVC'],
      )),
    ];
  }
}
