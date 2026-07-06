/// Tests del UserController SIN widgets.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:g4leta_mvc/controller/user_controller.dart';
import 'package:g4leta_mvc/model/task.dart';
import 'package:g4leta_mvc/model/user.dart';
import 'package:g4leta_mvc/model/user_repository.dart';

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository([User? initial]) : _current = initial;
  User? _current;
  int getProfileCalls = 0;
  int updateCalls = 0;

  @override
  Future<User> getProfile() async {
    getProfileCalls++;
    _current ??= createDefaultUser();
    return _current!;
  }

  @override
  Future<User> updateProfile(UpdateUserDto dto) async {
    updateCalls++;
    final c = _current ?? createDefaultUser();
    _current = User(
      id: c.id,
      name: dto.name ?? c.name,
      email: dto.email ?? c.email,
      avatarUrl: dto.clearAvatar ? null : (dto.avatarUrl ?? c.avatarUrl),
      createdAt: c.createdAt,
      preferences: dto.preferences ?? c.preferences,
    );
    return _current!;
  }
}

Task _t({
  String id = 'x',
  TaskStatus status = TaskStatus.pending,
  DateTime? updatedAt,
}) {
  final now = updatedAt ?? DateTime.now();
  final base = createTask(CreateTaskDto(title: 'T-$id'));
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
  group('UserController', () {
    test('fetchProfile expone displayName y avatarInitials', () async {
      final ctrl = UserController(repository: _FakeUserRepository());
      await ctrl.fetchProfile();
      expect(ctrl.user, isNotNull);
      expect(ctrl.displayName, isNotEmpty);
      expect(ctrl.avatarInitials, isNotEmpty);
    });

    test('avatarInitials a partir de "Juan Pérez" devuelve "JU"', () async {
      final repo = _FakeUserRepository(
        User(
          id: 'u',
          name: 'Juan Pérez',
          email: 'a@b.c',
          avatarUrl: null,
          createdAt: DateTime(2024),
          preferences: const UserPreferences(),
        ),
      );
      final ctrl = UserController(repository: repo);
      await ctrl.fetchProfile();
      expect(ctrl.avatarInitials, 'JU');
    });

    test('computeStats agrega métricas', () async {
      final ctrl = UserController(repository: _FakeUserRepository());
      await ctrl.fetchProfile();
      final s = ctrl.computeStats(<Task>[
        _t(id: '1', status: TaskStatus.completed),
        _t(id: '2', status: TaskStatus.completed),
        _t(id: '3', status: TaskStatus.pending),
      ]);
      expect(s.totalTasks, 3);
      expect(s.completedTasks, 2);
      expect(s.pendingTasks, 1);
      expect(s.completionRate, 67);
    });

    test('updateProfile modifica nombre', () async {
      final repo = _FakeUserRepository();
      final ctrl = UserController(repository: repo);
      await ctrl.fetchProfile();
      final ok = await ctrl.updateProfile(
        const UpdateUserDto(name: 'Nuevo Nombre'),
      );
      expect(ok, isTrue);
      expect(ctrl.user?.name, 'Nuevo Nombre');
      expect(repo.updateCalls, 1);
    });
  });

  group('computeStreak', () {
    test('devuelve 0 si no hay tareas completadas', () {
      expect(computeStreak(<Task>[]), 0);
    });

    test('cuenta días consecutivos hacia atrás desde hoy', () {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      final twoDaysAgo = today.subtract(const Duration(days: 2));
      final streak = computeStreak(<Task>[
        _t(status: TaskStatus.completed, updatedAt: today),
        _t(status: TaskStatus.completed, updatedAt: yesterday),
        _t(status: TaskStatus.completed, updatedAt: twoDaysAgo),
      ]);
      expect(streak, 3);
    });

    test('se corta en el primer hueco', () {
      final today = DateTime.now();
      final twoDaysAgo = today.subtract(const Duration(days: 2));
      final streak = computeStreak(<Task>[
        _t(status: TaskStatus.completed, updatedAt: today),
        _t(status: TaskStatus.completed, updatedAt: twoDaysAgo),
      ]);
      expect(streak, 1);
    });
  });
}
