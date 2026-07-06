/// Smoke test del HomeScreen con repositorios fake.
/// Demuestra integración de las 3 capas MVC.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:g4leta_mvc/controller/task_controller.dart';
import 'package:g4leta_mvc/controller/user_controller.dart';
import 'package:g4leta_mvc/model/task.dart';
import 'package:g4leta_mvc/model/task_repository.dart';
import 'package:g4leta_mvc/model/user.dart';
import 'package:g4leta_mvc/model/user_repository.dart';
import 'package:g4leta_mvc/view/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository(this._tasks);
  List<Task> _tasks;
  @override
  Future<List<Task>> findAll() async => List<Task>.unmodifiable(_tasks);
  @override
  Future<Task?> findById(String id) async => _tasks
      .where((Task t) => t.id == id)
      .cast<Task?>()
      .firstWhere((Task? t) => t != null, orElse: () => null);
  @override
  Future<Task> create(CreateTaskDto dto) async {
    final t = createTask(dto);
    _tasks = <Task>[t, ..._tasks];
    return t;
  }

  @override
  Future<Task> update(String id, UpdateTaskDto dto) async =>
      _tasks.firstWhere((Task t) => t.id == id);
  @override
  Future<void> delete(String id) async {
    _tasks = _tasks.where((Task t) => t.id != id).toList();
  }
}

class _FakeUserRepository implements UserRepository {
  @override
  Future<User> getProfile() async => createDefaultUser();
  @override
  Future<User> updateProfile(UpdateUserDto dto) async => createDefaultUser();
}

Widget _harness({required Widget child}) {
  return MultiProvider(
    providers: <SingleChildWidget>[
      ChangeNotifierProvider<TaskController>(
        create: (_) => TaskController(
          repository: _FakeTaskRepository(<Task>[
            createTask(const CreateTaskDto(title: 'Tarea de prueba')),
          ]),
        ),
      ),
      ChangeNotifierProvider<UserController>(
        create: (_) => UserController(repository: _FakeUserRepository()),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('HomeScreen renderiza título, stats y la tarea seed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness(child: const HomeScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Buenos días,'), findsOneWidget);
    expect(find.text('Resumen de productividad'), findsOneWidget);
    expect(find.text('Mis Tareas'), findsOneWidget);
    expect(find.text('Tarea de prueba'), findsOneWidget);
  });
}
