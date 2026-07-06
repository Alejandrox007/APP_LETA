/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: CONTROLLER
/// UserController - Lógica de presentación del perfil de usuario.
library;

import 'package:flutter/foundation.dart';

import '../model/task.dart';
import '../model/user.dart';
import '../model/user_repository.dart';

class UserController extends ChangeNotifier {
  UserController({UserRepository? repository})
    : _repo = repository ?? InMemoryUserRepository();

  final UserRepository _repo;

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get displayName {
    final name = _user?.name ?? '';
    if (name.isEmpty) return 'Usuario';
    final spaceIdx = name.indexOf(' ');
    return spaceIdx == -1 ? name : name.substring(0, spaceIdx);
  }

  String get avatarInitials {
    final name = _user?.name ?? '';
    if (name.isEmpty) return 'TF';
    final trimmed = name.trim();
    if (trimmed.length >= 2) return trimmed.substring(0, 2).toUpperCase();
    return trimmed.toUpperCase();
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.getProfile();
    } catch (e) {
      _error = 'Error al cargar el perfil.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(UpdateUserDto dto) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.updateProfile(dto);
      return true;
    } catch (e) {
      _error = 'No se pudo actualizar el perfil.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calcula estadísticas del usuario a partir de sus tareas.
  UserStats computeStats(List<Task> tasks) {
    final total = tasks.length;
    final completed = tasks
        .where((Task t) => t.status == TaskStatus.completed)
        .length;
    final pending = tasks
        .where((Task t) => t.status == TaskStatus.pending)
        .length;
    final overdue = tasks.where(isTaskOverdue).length;
    final completionRate = total == 0 ? 0 : ((completed * 100) / total).round();
    final streak = computeStreak(tasks);
    return UserStats(
      totalTasks: total,
      completedTasks: completed,
      pendingTasks: pending,
      overdueTasks: overdue,
      completionRate: completionRate,
      streak: streak,
    );
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

/// Calcula días consecutivos de actividad (tareas completadas).
int computeStreak(List<Task> tasks) {
  final completedDates = <String>{};
  for (final t in tasks) {
    if (t.status == TaskStatus.completed) {
      completedDates.add(_dateKey(t.updatedAt));
    }
  }
  final sortedDesc = completedDates.toList()..sort((a, b) => b.compareTo(a));

  var streak = 0;
  final today = DateTime.now();
  for (var i = 0; i < sortedDesc.length; i++) {
    final expected = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: i));
    if (sortedDesc[i] == _dateKey(expected)) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

String _dateKey(DateTime dt) {
  return '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')}';
}
