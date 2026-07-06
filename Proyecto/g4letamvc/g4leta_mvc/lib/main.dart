/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// Paper de referencia: "Impacto del patrón MVC en el mantenimiento
/// de aplicaciones móviles multiplataforma".
///
/// Entry point: MultiProvider + MaterialApp + Navigator 1.0.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'controller/task_controller.dart';
import 'controller/user_controller.dart';
import 'navigation/route_names.dart';
import 'navigation/task_detail_args.dart';
import 'theme/app_theme.dart';
import 'view/screens/home_screen.dart';
import 'view/screens/profile_screen.dart';
import 'view/screens/task_detail_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('es', null);

  if (!kIsWeb) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF0D0F14),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  runApp(const TaskFlowApp());
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<TaskController>(create: (_) => TaskController()),
        ChangeNotifierProvider<UserController>(create: (_) => UserController()),
      ],
      child: MaterialApp(
        title: 'TaskFlow',
        debugShowCheckedModeBanner: false,
        theme: buildDarkTheme(),
        themeMode: ThemeMode.dark,
        initialRoute: RouteNames.home,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
      case RouteNames.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case RouteNames.taskDetail:
        final Object? args = settings.arguments;
        if (args is! TaskDetailArgs) {
          throw StateError(
            'TaskDetailScreen requires TaskDetailArgs arguments',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          fullscreenDialog: args.mode == TaskDetailMode.create,
          builder: (_) => TaskDetailScreen(args: args),
        );
    }
    return null;
  }
}
