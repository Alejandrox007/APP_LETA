/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// Argumentos para la pantalla TaskDetail.
library;

import 'package:flutter/foundation.dart';

@immutable
class TaskDetailArgs {
  const TaskDetailArgs({required this.mode, this.taskId});

  final String? taskId;
  final TaskDetailMode mode;
}

enum TaskDetailMode {
  create,
  edit;
}
