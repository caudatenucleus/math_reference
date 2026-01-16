import 'package:flutter/material.dart';
import 'dart:ui'; // For BackdropFilter
import 'package:math_reference/screens/library/library_screen.dart';
import 'package:math_reference/screens/editor/editor_panel.dart';
import 'package:math_reference/screens/docs/docs_panel.dart';
import 'package:math_reference/core/layout/workbench_controller.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:provider/provider.dart';

enum ToolbarSide { left, right }

class WorkbenchLayout extends StatelessWidget {
  final Widget center;

  const WorkbenchLayout({super.key, required this.center});

  @override
  Widget build(BuildContext context) {
    final wb = context.watch<WorkbenchController>();

    return Stack(
      children: [
        // 1. Full-screen background (Viewport)
        Positioned.fill(child: center),

        // 2. Activity Bars (Permanent on edges)
        _buildActivityBars(context, wb),

        // 3. Overlay Panels
        _buildOverlays(context, wb),
      ],
    );
  }

  Widget _buildActivityBars(BuildContext context, WorkbenchController wb) {
    return Row(
      children: [
        // Left Edge - Single continuous column
        _buildSimpleSidebar(context, wb, ToolbarSide.left),
        const Spacer(),
        // Right Edge - Single continuous column
        _buildSimpleSidebar(context, wb, ToolbarSide.right),
      ],
    );
  }

  Widget _buildSimpleSidebar(
    BuildContext context,
    WorkbenchController wb,
    ToolbarSide side,
  ) {
    // Define position pairs (Upper, Lower) for each section
    final topPair = side == ToolbarSide.left
        ? (WorkbenchPosition.leftTopUpper, WorkbenchPosition.leftTopLower)
        : (WorkbenchPosition.rightTopUpper, WorkbenchPosition.rightTopLower);

    final bottomPair = side == ToolbarSide.left
        ? (WorkbenchPosition.leftBottomUpper, WorkbenchPosition.leftBottomLower)
        : (
            WorkbenchPosition.rightBottomUpper,
            WorkbenchPosition.rightBottomLower,
          );

    // Build widgets for each section
    final topWidgets = _buildPositionPair(wb, topPair.$1, topPair.$2);
    final bottomWidgets = _buildPositionPair(wb, bottomPair.$1, bottomPair.$2);

    return Container(
      width: 40,
      color: const Color(0xFF2B2D31),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [...topWidgets, ...bottomWidgets],
      ),
    );
  }

  /// Builds widgets for a position pair, adding divider between them if both have tools
  List<Widget> _buildPositionPair(
    WorkbenchController wb,
    WorkbenchPosition upper,
    WorkbenchPosition lower,
  ) {
    final upperTools = wb.registry.values
        .where((t) => t.position == upper)
        .toList();
    final lowerTools = wb.registry.values
        .where((t) => t.position == lower)
        .toList();

    final List<Widget> widgets = [];

    // Add upper tools
    widgets.addAll(upperTools.map((t) => _ToolbarIcon(tool: t)));

    // Add divider between upper and lower if BOTH have tools
    if (upperTools.isNotEmpty && lowerTools.isNotEmpty) {
      widgets.add(_buildDivider());
    }

    // Add lower tools
    widgets.addAll(lowerTools.map((t) => _ToolbarIcon(tool: t)));

    return widgets;
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      width: 20,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.white.withValues(alpha: 0.08),
    );
  }

  Widget _buildOverlays(BuildContext context, WorkbenchController wb) {
    return Stack(
      children: [
        // Left Panel Overlay
        if (wb.isLeftAreaVisible || wb.isLeftSecondaryVisible)
          Positioned(
            left:
                40, // Width of one activity bar (assuming they are stacked or next to each other)
            // Wait, in my previous sidebar impl, they were 40px wide.
            // If they are side-by-side, it's 80px.
            top: 0,
            bottom: 0,
            child: _buildLeftOverlay(context, wb),
          ),

        // Right Panel Overlay
        if (wb.isRightAreaVisible)
          Positioned(
            right: 40,
            top: 0,
            bottom: 0,
            child: _buildRightOverlay(context, wb),
          ),

        // Bottom Panel Overlay
        if (wb.isBottomAreaVisible)
          Positioned(
            left: wb.isLeftAreaVisible
                ? 40 + (wb.panelProportions['left'] ?? 300)
                : 40,
            right: wb.isRightAreaVisible
                ? 40 + (wb.panelProportions['right'] ?? 300)
                : 40,
            bottom: 0,
            child: _buildBottomOverlay(context, wb),
          ),
      ],
    );
  }

  Widget _buildLeftOverlay(BuildContext context, WorkbenchController wb) {
    // Use saved proportion or default to 250px (narrow enough to see viewport)
    final width = wb.panelProportions['left'] ?? 250.0;

    return Row(
      children: [
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: width,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1F22).withValues(alpha: 0.7),
                border: Border(
                  right: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: _buildLeftContent(context, wb),
            ),
          ),
        ),
        _buildResizeHandle(context, wb, 'left', isHorizontal: true),
      ],
    );
  }

  Widget _buildLeftContent(BuildContext context, WorkbenchController wb) {
    final ltUpper = wb.getActiveTool(WorkbenchPosition.leftTopUpper);
    final ltLower = wb.getActiveTool(WorkbenchPosition.leftTopLower);
    final lbUpper = wb.getActiveTool(WorkbenchPosition.leftBottomUpper);

    final List<Widget> children = [];
    if (ltUpper != null) {
      children.add(Expanded(child: ToolPanelContainer(tool: ltUpper)));
    }
    if (ltLower != null) {
      if (children.isNotEmpty) {
        children.add(Container(height: 1, color: Colors.white10));
      }
      children.add(Expanded(child: ToolPanelContainer(tool: ltLower)));
    }
    if (lbUpper != null) {
      if (children.isNotEmpty) {
        children.add(Container(height: 1, color: Colors.white10));
      }
      children.add(Expanded(child: ToolPanelContainer(tool: lbUpper)));
    }

    return Column(children: children);
  }

  Widget _buildRightOverlay(BuildContext context, WorkbenchController wb) {
    // Use saved proportion or default to 250px
    final width = wb.panelProportions['right'] ?? 250.0;

    return Row(
      children: [
        _buildResizeHandle(context, wb, 'right', isHorizontal: true),
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: width,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1F22).withValues(alpha: 0.7),
                border: Border(
                  left: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: _buildRightContent(context, wb),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightContent(BuildContext context, WorkbenchController wb) {
    final rtUpper = wb.getActiveTool(WorkbenchPosition.rightTopUpper);
    final rtLower = wb.getActiveTool(WorkbenchPosition.rightTopLower);
    final rbUpper = wb.getActiveTool(WorkbenchPosition.rightBottomUpper);
    final rbLower = wb.getActiveTool(WorkbenchPosition.rightBottomLower);

    final List<Widget> children = [];
    if (rtUpper != null) {
      children.add(Expanded(child: ToolPanelContainer(tool: rtUpper)));
    }
    if (rtLower != null) {
      if (children.isNotEmpty) {
        children.add(Container(height: 1, color: Colors.white10));
      }
      children.add(Expanded(child: ToolPanelContainer(tool: rtLower)));
    }
    if (rbUpper != null) {
      if (children.isNotEmpty) {
        children.add(Container(height: 1, color: Colors.white10));
      }
      children.add(Expanded(child: ToolPanelContainer(tool: rbUpper)));
    }
    if (rbLower != null) {
      if (children.isNotEmpty) {
        children.add(Container(height: 1, color: Colors.white10));
      }
      children.add(Expanded(child: ToolPanelContainer(tool: rbLower)));
    }

    return Column(children: children);
  }

  Widget _buildResizeHandle(
    BuildContext context,
    WorkbenchController wb,
    String side, {
    required bool isHorizontal,
  }) {
    return GestureDetector(
      onHorizontalDragUpdate: isHorizontal
          ? (details) {
              final current = wb.panelProportions[side] ?? 300.0;
              final delta = side == 'left'
                  ? details.delta.dx
                  : -details.delta.dx;
              wb.updateProportion(side, (current + delta).clamp(100.0, 800.0));
            }
          : null,
      child: MouseRegion(
        cursor: isHorizontal
            ? SystemMouseCursors.resizeLeftRight
            : SystemMouseCursors.resizeUpDown,
        child: Container(
          width: isHorizontal ? 4 : double.infinity,
          height: isHorizontal ? double.infinity : 4,
          color: Colors.transparent, // Invisible but draggable
        ),
      ),
    );
  }

  Widget _buildBottomOverlay(BuildContext context, WorkbenchController wb) {
    // We can use leftBottomLower, rightBottomLower, or a new 'bottom' concept for full width.
    // Let's use leftBottomUpper as a "Bottom Panel" if the controller interprets it that way,
    // or just check specific tools.
    // Actually, let's treat 'leftBottomUpper' and 'rightBottomUpper' as bottom-docked if we want to stick to the enum.
    // BUT, the enum has rigid positions.
    // Let's just say: Tools in 'leftBottomUpper' are rendered in a full-width bottom panel for now
    // to support the user's request for a "Bottom Node Editor".

    // Better: Add a new WorkbenchPosition if possible, but let's stick to existing.
    // Let's assume 'leftBottomUpper' is the designated "Bottom Panel" slot for this specific layout override.
    // Wait, the existing `_buildLeftContent` uses `leftBottomUpper`.
    // We should probably rely on `leftBottomLower` which is currently unused in the left overlay?
    // No, `_buildLeftContent` checks `ltUpper`, `ltLower`, `lbUpper`. It does NOT check `lbLower`.

    // So `leftBottomLower` is free! Let's use it for the full-width bottom panel.

    final bottomTool = wb.getActiveTool(WorkbenchPosition.leftBottomLower);
    if (bottomTool == null) return const SizedBox.shrink();

    final height = wb.panelProportions['bottom'] ?? 300.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Resize Handle
        _buildResizeHandle(context, wb, 'bottom', isHorizontal: false),
        // Panel Content
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1F22).withValues(alpha: 0.7),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: ToolPanelContainer(tool: bottomTool),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToolbarIcon extends StatelessWidget {
  final ToolWindow tool;
  const _ToolbarIcon({required this.tool});

  @override
  Widget build(BuildContext context) {
    final wb = context.watch<WorkbenchController>();
    final isActive = wb.isToolActive(tool.id);

    return InkWell(
      onTap: () => wb.toggleTool(tool.id),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: isActive
              ? Border(
                  left: tool.position.name.contains('left')
                      ? const BorderSide(color: Color(0xFF3574F0), width: 2)
                      : BorderSide.none,
                  right: tool.position.name.contains('right')
                      ? const BorderSide(color: Color(0xFF3574F0), width: 2)
                      : BorderSide.none,
                )
              : null,
        ),
        child: Icon(
          tool.icon,
          size: 20,
          color: isActive ? Colors.white : Colors.white30,
        ),
      ),
    );
  }
}

class ToolPanelContainer extends StatelessWidget {
  final ToolWindow tool;
  const ToolPanelContainer({super.key, required this.tool});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1F22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            color: const Color(0xFF2B2D31),
            child: Row(
              children: [
                Text(
                  tool.title.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, size: 14),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () =>
                      context.read<WorkbenchController>().toggleTool(tool.id),
                ),
              ],
            ),
          ),
          Expanded(child: _buildToolContent(tool.id)),
        ],
      ),
    );
  }

  Widget _buildToolContent(String id) {
    if (id == 'library') return const LibraryScreen();
    if (id == 'editor') return const EditorPanel();
    if (id == 'docs') {
      return const DocsPanel(title: 'Documentation');
    }
    if (id == 'guides') {
      return const DocsPanel(title: 'Guides');
    }
    if (id == 'search') return _buildSearchPlaceholder();
    if (id == 'properties') return _buildPropertiesPlaceholder();
    if (id == 'terminal') return _buildTerminalPlaceholder();
    if (id == 'log') return _buildLogPlaceholder();
    return Center(
      child: Text(
        "Tool Content: $id",
        style: const TextStyle(color: Colors.white24, fontSize: 12),
      ),
    );
  }

  Widget _buildTerminalPlaceholder() {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            r'user@antigravity:~$ ',
            style: TextStyle(
              color: AppTheme.accentGreen,
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogPlaceholder() {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        _buildLogEntry("10:24:05", "INFO", "Viewport initialized successfully"),
        _buildLogEntry("10:24:06", "DEBUG", "Loaded 124 content blocks"),
        _buildLogEntry("10:24:08", "INFO", "Workbench overlay mode active"),
        _buildLogEntry("10:24:10", "WARNING", "Shaders compiling..."),
      ],
    );
  }

  Widget _buildLogEntry(String time, String level, String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        "[$time] $level: $msg",
        style: TextStyle(
          color: level == "WARNING" ? Colors.orange : Colors.white30,
          fontFamily: 'JetBrains Mono',
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildSearchPlaceholder() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search blocks...',
              prefixIcon: const Icon(Icons.search, size: 16),
              filled: true,
              fillColor: Colors.black26,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 8,
              ),
            ),
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
        ),
        const Expanded(
          child: Center(
            child: Text(
              "Recent Searches",
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPropertiesPlaceholder() {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        _buildPropertyRow("Transform", isHeader: true),
        _buildPropertyRow("Position", value: "0.0, 0.0, 0.0"),
        _buildPropertyRow("Rotation", value: "0°, 0°, 0°"),
        _buildPropertyRow("Scale", value: "1.0, 1.0, 1.0"),
        const Divider(color: Colors.white10),
        _buildPropertyRow("Material", isHeader: true),
        _buildPropertyRow("Color", value: "#3574F0"),
        _buildPropertyRow("Roughness", value: "0.5"),
      ],
    );
  }

  Widget _buildPropertyRow(
    String label, {
    String? value,
    bool isHeader = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isHeader ? Colors.white70 : Colors.white38,
              fontSize: isHeader ? 11 : 10,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (value != null) ...[
            const Spacer(),
            Text(
              value,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
