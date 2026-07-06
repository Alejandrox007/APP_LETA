import 'package:flutter_test/flutter_test.dart';
import 'package:g4leta_mvc/model/task.dart';

void main() {
  group('createTask factory', () {
    test('aplica valores por defecto razonables', () {
      final task = createTask(const CreateTaskDto(title: 'Una tarea'));
      expect(task.title, 'Una tarea');
      expect(task.description, '');
      expect(task.priority, Priority.medium);
      expect(task.status, TaskStatus.pending);
      expect(task.dueDate, isNull);
      expect(task.tags, isEmpty);
      expect(task.categoryId, isNull);
    });

    test('respeta priority y dueDate provistos', () {
      final due = DateTime(2030, 1, 2);
      final task = createTask(
        CreateTaskDto(
          title: 'A',
          priority: Priority.high,
          dueDate: due,
          tags: const <String>['x', 'y'],
        ),
      );
      expect(task.priority, Priority.high);
      expect(task.dueDate, due);
      expect(task.tags, <String>['x', 'y']);
    });
  });

  group('isTaskOverdue', () {
    test('false cuando dueDate es null', () {
      final task = createTask(const CreateTaskDto(title: 'A'));
      expect(isTaskOverdue(task), isFalse);
    });

    test('false cuando ya está completada', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      var t = createTask(CreateTaskDto(title: 'A', dueDate: past));
      t = t.copyWith(status: TaskStatus.completed);
      expect(isTaskOverdue(t), isFalse);
    });

    test('true cuando dueDate está en el pasado y no completada', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      final t = createTask(CreateTaskDto(title: 'A', dueDate: past));
      expect(isTaskOverdue(t), isTrue);
    });

    test('false cuando dueDate es futuro', () {
      final future = DateTime.now().add(const Duration(days: 1));
      final t = createTask(CreateTaskDto(title: 'A', dueDate: future));
      expect(isTaskOverdue(t), isFalse);
    });
  });

  group('serialización toMap / fromMap', () {
    test('round-trip preserva campos', () {
      final due = DateTime(2026, 7, 15);
      final original = createTask(
        CreateTaskDto(
          title: 'X',
          description: 'desc',
          priority: Priority.high,
          dueDate: due,
          tags: const <String>['a', 'b'],
        ),
      );
      final parsed = Task.fromMap(original.toMap());
      expect(parsed.id, original.id);
      expect(parsed.title, original.title);
      expect(parsed.description, original.description);
      expect(parsed.priority, original.priority);
      expect(parsed.status, original.status);
      expect(parsed.dueDate, original.dueDate);
      expect(parsed.tags, original.tags);
    });
  });

  group('Priority / TaskStatus parsing', () {
    test('Priority.fromName tolera nombres desconocidos', () {
      expect(Priority.fromName('high'), Priority.high);
      expect(Priority.fromName('???'), Priority.medium);
    });
    test('TaskStatus.storageName usa snake_case para inProgress', () {
      expect(TaskStatus.inProgress.storageName, 'in_progress');
      expect(TaskStatus.fromName('in_progress'), TaskStatus.inProgress);
    });
  });
}
