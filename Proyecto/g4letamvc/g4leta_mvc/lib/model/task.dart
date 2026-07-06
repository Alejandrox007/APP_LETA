/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
/// Paper de referencia: "Impacto del patrón MVC en el mantenimiento
/// de aplicaciones móviles multiplataforma".
///
/// CAPA: MODEL
/// Entidad de dominio Task (Tarea)
/// El Modelo no posee conocimiento de la interfaz gráfica (ISO/IEC 25010).
library;

import 'package:flutter/foundation.dart';

enum Priority {
  low,
  medium,
  high;

  static Priority fromName(String value) {
    return Priority.values.firstWhere(
      (Priority p) => p.name == value,
      orElse: () => Priority.medium,
    );
  }
}

enum TaskStatus {
  pending,
  inProgress,
  completed;

  String get storageName {
    switch (this) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.completed:
        return 'completed';
    }
  }

  static TaskStatus fromName(String value) {
    return TaskStatus.values.firstWhere(
      (TaskStatus s) => s.storageName == value,
      orElse: () => TaskStatus.pending,
    );
  }
}

@immutable
class Task {
  factory Task.fromMap(Map<String, Object?> map) {
    final Object? rawTags = map['tags'];
    final List<String> parsedTags = rawTags is String && rawTags.isNotEmpty
        ? rawTags.split(',')
        : <String>[];
    final Object? rawDue = map['due_date'];
    return Task(
      id: map['id']! as String,
      title: map['title']! as String,
      description: (map['description'] as String?) ?? '',
      priority: Priority.fromName((map['priority'] as String?) ?? 'medium'),
      status: TaskStatus.fromName((map['status'] as String?) ?? 'pending'),
      dueDate: rawDue is String ? DateTime.tryParse(rawDue) : null,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
      categoryId: map['category_id'] as String?,
      tags: parsedTags,
    );
  }
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    required this.categoryId,
    required this.tags,
  });

  final String id;
  final String title;
  final String description;
  final Priority priority;
  final TaskStatus status;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? categoryId;
  final List<String> tags;

  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    TaskStatus? status,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? updatedAt,
    String? categoryId,
    bool clearCategoryId = false,
    List<String>? tags,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      tags: tags ?? this.tags,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.name,
      'status': status.storageName,
      'due_date': dueDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'category_id': categoryId,
      'tags': tags.join(','),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.priority == priority &&
        other.status == status &&
        other.dueDate == dueDate &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.categoryId == categoryId &&
        _listEquals(other.tags, tags);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    priority,
    status,
    dueDate,
    createdAt,
    updatedAt,
    categoryId,
    Object.hashAll(tags),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

@immutable
class CreateTaskDto {
  const CreateTaskDto({
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.dueDate,
    this.categoryId,
    this.tags = const <String>[],
  });

  final String title;
  final String description;
  final Priority priority;
  final DateTime? dueDate;
  final String? categoryId;
  final List<String> tags;
}

@immutable
class UpdateTaskDto {
  const UpdateTaskDto({
    this.title,
    this.description,
    this.priority,
    this.status,
    this.dueDate,
    this.clearDueDate = false,
    this.tags,
  });

  final String? title;
  final String? description;
  final Priority? priority;
  final TaskStatus? status;
  final DateTime? dueDate;
  final bool clearDueDate;
  final List<String>? tags;
}

/// Crea una nueva instancia de Task con valores por defecto (Factory method).
Task createTask(CreateTaskDto dto) {
  final now = DateTime.now();
  return Task(
    id: generateId(),
    title: dto.title,
    description: dto.description,
    priority: dto.priority,
    status: TaskStatus.pending,
    dueDate: dto.dueDate,
    createdAt: now,
    updatedAt: now,
    categoryId: dto.categoryId,
    tags: List<String>.from(dto.tags),
  );
}

/// Verifica si una tarea está vencida.
bool isTaskOverdue(Task task) {
  if (task.dueDate == null || task.status == TaskStatus.completed) return false;
  return task.dueDate!.isBefore(DateTime.now());
}

/// Genera un ID único simple (en producción usar uuid).
String generateId() {
  final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  final rnd = (DateTime.now().microsecondsSinceEpoch % 1000000)
      .toRadixString(36)
      .padLeft(4, '0');
  return '$ts-$rnd';
}
