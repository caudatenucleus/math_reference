import 'package:flutter/material.dart';
import 'package:math_reference/screens/shell/widgets/workbench_layout.dart';
import 'package:flutter_geometry_nodes/core/theme/app_theme.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';
import 'package:math_reference/screens/shell/widgets/viewport_sync_manager.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  ViewportController? _viewController;

  @override
  void initState() {
    super.initState();
    _viewController = ViewportController();
  }

  @override
  void dispose() {
    _viewController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: WorkbenchLayout(center: _buildCenterWorkspace()),
    );
  }

  Widget _buildCenterWorkspace() {
    if (_viewController == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ViewportSyncManager(
      controller: _viewController!,
      child: BlenderViewport(controller: _viewController!),
    );
  }
}
