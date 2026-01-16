import 'package:flutter/material.dart';
import 'core/logging/logging.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:math_reference/core/content/content_adapter.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart'
    as local_geo;
import 'package:flutter_geometry_nodes/core/geometry_context.dart'
    as package_geo;
import 'package:flutter_geometry_nodes/core/theme/app_theme.dart';
import 'package:flutter_geometry_nodes/core/shaders/shader_manager.dart';
import 'package:math_reference/core/layout/workbench_controller.dart';
import 'package:math_reference/core/selection/selection_manager.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:blender_flutter/blender_flutter.dart';

final _log = Logger('MathVisualizerApp');

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      setupLogging();

      // Initialize Shaders
      await ShaderManager.instance.preloadAll();

      // Enable immersive fullscreen mode for Android
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

      // Initialize Blender Engine (C++ Backend)
      try {
        BlenderEngine.init();
        final server = LiveLinkServer();
        await server.start(port: 8080);
        _log.info("Blender LiveLink Server running on port 8080");
      } catch (e) {
        _log.severe("Failed to initialize Blender Integration", e);
      }

      // Initialize content registry
      ContentAdapter().initializeFromNapkinData();

      runApp(const MathVisualizerApp());
    },
    (error, stack) {
      _log.severe("Uncaught Error", error, stack);
    },
  );
}

class MathVisualizerApp extends StatelessWidget {
  const MathVisualizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Visualizer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<local_geo.NodeTree>(
            create: (_) => local_geo.NodeTree(),
          ),
          // ChangeNotifierProvider<package_geo.NodeTree>(
          //   create: (_) => package_geo.NodeTree(),
          // ),
          ChangeNotifierProvider(
            create: (_) {
              final wb = WorkbenchController();
              wb.init();
              return wb;
            },
          ),
          ChangeNotifierProvider(create: (_) => SelectionManager()),
        ],
        child: const AppShell(),
      ),
    );
  }
}
