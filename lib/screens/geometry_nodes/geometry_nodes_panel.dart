import 'package:flutter/material.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';
import '../shell/widgets/resizable_container.dart';
import 'node_graph_editor.dart';
import 'core/node_project_state.dart';

class GeometryNodesPanel extends StatefulWidget {
  const GeometryNodesPanel({super.key});

  @override
  State<GeometryNodesPanel> createState() => _GeometryNodesPanelState();
}

class _GeometryNodesPanelState extends State<GeometryNodesPanel> {
  // Simulating expanded state for folders
  final Set<String> _expandedFolders = {'demos', 'basics'};

  void _toggleFolder(String folderId) {
    setState(() {
      if (_expandedFolders.contains(folderId)) {
        _expandedFolders.remove(folderId);
      } else {
        _expandedFolders.add(folderId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // JetBrains-like dark theme colors
    const bgColor = Color(0xFF2B2D30); // Darker gray
    const headerColor = Color(0xFF3C3F41); // Title bar
    const textColor = Color(0xFFBBBBBB);

    return ResizableContainer(
      initialWidth: 250,
      edge: ResizeEdge.right,
      child: Container(
        color: bgColor,
        child: Column(
          children: [
            // Tool Window Header
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: headerColor,
              child: Row(
                children: [
                  const Text(
                    'Project',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add, size: 14, color: textColor),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'New Node Tree',
                    onPressed: () {},
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.play_arrow,
                      size: 14,
                      color: Colors.green,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Run (Open Viewport)',
                    onPressed: () {
                      ShellState().setRightPanelMode(RightPanelMode.viewport);
                    },
                  ),
                ],
              ),
            ),

            // File Tree
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: [_buildProjectRoot(context)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectRoot(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProjectItem(
          label: 'geometry_nodes',
          icon: Icons.folder,
          depth: 0,
          isFolder: true,
          isExpanded: true,
          onTap: () {},
        ),

        // Demos Folder
        _ProjectItem(
          label: 'demos',
          icon: Icons.folder,
          depth: 1,
          isFolder: true,
          isExpanded: _expandedFolders.contains('demos'),
          onTap: () => _toggleFolder('demos'),
        ),
        if (_expandedFolders.contains('demos')) ...[
          _ProjectItem(
            label: 'fractal_crystal.geo',
            icon: Icons.hub, // Node icon
            depth: 2,
            onTap: () => _openTree(context, 'fractal', 'Fractal Crystal'),
          ),
          _ProjectItem(
            label: 'terrain_generator.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () => _openTree(context, 'terrain', 'Terrain Generator'),
          ),
          _ProjectItem(
            label: 'led_panel.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () => _openTree(context, 'led_panel', 'LED Panel'),
          ),
          _ProjectItem(
            label: 'cellular_automata.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () =>
                _openTree(context, 'cellular_automata', 'Cellular Automata'),
          ),
        ],

        // Basics Folder
        _ProjectItem(
          label: 'basics',
          icon: Icons.folder,
          depth: 1,
          isFolder: true,
          isExpanded: _expandedFolders.contains('basics'),
          onTap: () => _toggleFolder('basics'),
        ),
        if (_expandedFolders.contains('basics')) ...[
          _ProjectItem(
            label: 'main_geometry.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () => _openTree(context, 'main', 'Main Geometry'),
          ),
          _ProjectItem(
            label: 'transform_test.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () => _openTree(context, 'translated', 'Transform Test'),
          ),
          _ProjectItem(
            label: 'grid_layout.geo',
            icon: Icons.hub,
            depth: 2,
            onTap: () => _openTree(context, 'grid', 'Grid Layout'),
          ),
        ],
      ],
    );
  }

  void _openTree(BuildContext context, String treeId, String title) {
    final tree = NodeProjectState().getTree(treeId);
    NodeProjectState().setActiveTree(treeId);

    // Update Shell to show this tab
    ShellState().openTab(
      ContentTab(
        id: 'geo_nodes_$treeId',
        title: title,
        icon: Icons.hub,
        content: NodeGraphEditor(tree: tree),
      ),
    );
  }
}

class _ProjectItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final int depth;
  final bool isFolder;
  final bool isExpanded;
  final VoidCallback onTap;

  const _ProjectItem({
    required this.label,
    required this.icon,
    required this.depth,
    this.isFolder = false,
    this.isExpanded = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const textColor = Color(0xFFBBBBBB);

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 24,
        padding: EdgeInsets.only(left: 8.0 + (depth * 16.0)),
        child: Row(
          children: [
            // Chevron for folders
            if (isFolder)
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_right,
                size: 14,
                color: textColor,
              )
            else
              const SizedBox(width: 14),

            const SizedBox(width: 4),

            // File/Folder Icon
            Icon(
              icon,
              size: 16,
              color: isFolder
                  ? textColor
                  : const Color(0xFF6A8759), // Green for nodegraphs
            ),

            const SizedBox(width: 8),

            // Label
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontFamily: 'Roboto', // Or a mono font slightly
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
