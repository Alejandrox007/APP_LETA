# TaskFlow — Grupo 4 (G4 LETA)

Réplica 1:1 del prototipo **TaskFlow** (originalmente en React Native + TypeScript), construida en **Flutter + Dart** conservando la arquitectura **MVC**.

> Paper de referencia:
> *"Impacto del patrón MVC en el mantenimiento de aplicaciones móviles multiplataforma"*
> Egas Jacome, Montufar Calvache, Villacres Guerrero — NRC 31139

---

## Quick start

```bash
# 1) Instalar dependencias
flutter pub get

# 2) Analizar estáticamente
flutter analyze

# 3) Ejecutar tests (Model + Controller sin widgets + Widget smoke)
flutter test

# 4) Ejecutar en un dispositivo/emulador
flutter run
```

> **Importante:** este proyecto conserva las carpetas nativas generadas por `flutter create` (`android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/`). No es necesario correr `flutter create` de nuevo.

---

## Arquitectura MVC

```
lib/
├── model/              # ── CAPA MODEL ── (sin imports de UI)
│   ├── task.dart
│   ├── task_repository.dart
│   ├── user.dart
│   └── user_repository.dart
│
├── controller/         # ── CAPA CONTROLLER (ChangeNotifier) ──
│   ├── task_controller.dart
│   └── user_controller.dart
│
├── view/               # ── CAPA VIEW ──
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── task_detail_screen.dart
│   │   └── profile_screen.dart
│   └── components/
│       ├── task_card.dart
│       ├── filter_bar.dart
│       ├── stats_card.dart
│       ├── primary_button.dart
│       └── empty_state.dart
│
├── navigation/         # Constantes y args de rutas
│   ├── route_names.dart
│   └── task_detail_args.dart
│
├── theme/              # Design system (dark)
│   ├── app_colors.dart
│   └── app_theme.dart
│
└── main.dart           # MultiProvider + MaterialApp + onGenerateRoute
```

### Reglas del patrón aplicadas

| Capa | Puede importar | NO puede importar |
|---|---|---|
| Model | `dart:*`, `package:flutter/foundation` (solo `@immutable`) | `package:flutter/material.dart`, controllers, vistas |
| Controller | Model, `package:flutter/foundation` (`ChangeNotifier`) | Widgets, navegación, temas |
| View | Controller (vía `Provider`), `package:flutter/material.dart`, Model (tipos inmutables) | Repositorios directamente |

---

## Funcionalidad

- **Tareas (CRUD)**: title, description, priority (low/med/high), status (pending/in_progress/completed), dueDate, tags
- **5 filtros**: Todas, Pendientes, En curso, Completadas, Vencidas
- **3 ordenamientos**: createdAt, dueDate, priority
- **Stats en vivo**: total, completadas, pendientes, vencidas, tasa de completación, **streak**
- **Perfil**: avatar con iniciales, nombre, email, preferencias
- **Persistencia**: en memoria (`List<Task>` / `User?` en el repositorio)
- **Seed data**: 5 tareas + usuario por defecto en primera ejecución
- **Animaciones**: scale al presionar, barra de progreso interpolada
- **Pull-to-refresh** y FAB para crear tarea

---

## Tests

La batería de tests demuestra el **beneficio central que el paper atribuye a MVC**: la lógica de negocio es testeable **sin instanciar widgets**.

```bash
flutter test
```

| Suite | Cobertura |
|---|---|
| `test/model/task_test.dart` | Factory, `isTaskOverdue`, `toMap`/`fromMap`, enum parsing |
| `test/model/user_test.dart` | Default user, `UserPreferences` round-trip |
| `test/controller/task_controller_test.dart` | **Sin widgets** — fetch, create, update, delete, toggle, filtros, ordenamientos, stats, errores |
| `test/controller/user_controller_test.dart` | **Sin widgets** — perfil, stats, `computeStreak` |
| `test/widget/home_screen_test.dart` | Smoke test del HomeScreen con repos fake |

---

## Métricas del paper (mostradas en la pantalla Perfil)

| Métrica | Valor | Cita |
|---|---|---|
| Reducción complejidad ciclomática | 28% | Zhang et al., 2024 |
| Ahorro en cambios de UI | 35% | Jabangwe et al., 2022 |
| Reducción deuda técnica | 3x | Minelli et al., 2018 |
| Cobertura de mantenimiento | 80% | Pressman & Maxim, 2020 |

Más una referencia al estándar **ISO/IEC 25010** (mantenibilidad, LCOM, CBO).

---

## Grupo 4 — G4 LETA

Proyecto académico desarrollado como parte del estudio del patrón MVC en aplicaciones móviles multiplataforma.

## Licencia

MIT — ver `LICENSE`.
