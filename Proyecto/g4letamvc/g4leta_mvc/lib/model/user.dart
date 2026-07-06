/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: MODEL
/// Entidad de dominio User (Usuario).
library;

import 'package:flutter/foundation.dart';

import 'task.dart';

enum AppThemeMode {
  dark,
  light;

  static AppThemeMode fromName(String value) {
    return AppThemeMode.values.firstWhere(
      (AppThemeMode t) => t.name == value,
      orElse: () => AppThemeMode.dark,
    );
  }
}

@immutable
class UserPreferences {
  factory UserPreferences.fromMap(Map<String, Object?> map) {
    return UserPreferences(
      theme: AppThemeMode.fromName((map['theme'] as String?) ?? 'dark'),
      notificationsEnabled: ((map['notifications_enabled'] as int?) ?? 1) == 1,
      defaultPriority: Priority.fromName(
        (map['default_priority'] as String?) ?? 'medium',
      ),
    );
  }
  const UserPreferences({
    this.theme = AppThemeMode.dark,
    this.notificationsEnabled = true,
    this.defaultPriority = Priority.medium,
  });

  final AppThemeMode theme;
  final bool notificationsEnabled;
  final Priority defaultPriority;

  UserPreferences copyWith({
    AppThemeMode? theme,
    bool? notificationsEnabled,
    Priority? defaultPriority,
  }) {
    return UserPreferences(
      theme: theme ?? this.theme,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultPriority: defaultPriority ?? this.defaultPriority,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'theme': theme.name,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'default_priority': defaultPriority.name,
    };
  }
}

@immutable
class User {
  factory User.fromMap(Map<String, Object?> map) {
    return User(
      id: map['id']! as String,
      name: map['name']! as String,
      email: map['email']! as String,
      avatarUrl: map['avatar_url'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
      preferences: UserPreferences.fromMap(map),
    );
  }
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.createdAt,
    required this.preferences,
  });

  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final DateTime createdAt;
  final UserPreferences preferences;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      ...preferences.toMap(),
    };
  }
}

User createDefaultUser() {
  return User(
    id: 'user_01',
    name: 'Usuario TaskFlow',
    email: 'usuario@taskflow.app',
    avatarUrl: null,
    createdAt: DateTime.now(),
    preferences: const UserPreferences(),
  );
}

@immutable
class UpdateUserDto {
  const UpdateUserDto({
    this.name,
    this.email,
    this.avatarUrl,
    this.clearAvatar = false,
    this.preferences,
  });

  final String? name;
  final String? email;
  final String? avatarUrl;
  final bool clearAvatar;
  final UserPreferences? preferences;
}

@immutable
class UserStats {
  const UserStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.streak,
  });

  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionRate;
  final int streak;
}
