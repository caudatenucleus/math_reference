import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum SplitAxis { horizontal, vertical }

class SplitView extends StatefulWidget {
  final Widget firstChild;
  final Widget secondChild;
  final SplitAxis axis;
  final double initialRatio;
  final double minRatio;
  final double maxRatio;

  const SplitView({
    super.key,
    required this.firstChild,
    required this.secondChild,
    this.axis = SplitAxis.horizontal,
    this.initialRatio = 0.5,
    this.minRatio = 0.1,
    this.maxRatio = 0.9,
  });

  @override
  State<SplitView> createState() => _SplitViewState();
}

class _SplitViewState extends State<SplitView> {
  late double _ratio;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSize = widget.axis == SplitAxis.horizontal
            ? constraints.maxWidth
            : constraints.maxHeight;

        // Ensure ratio stays within bounds
        _ratio = _ratio.clamp(widget.minRatio, widget.maxRatio);

        final size1 = totalSize * _ratio;

        return widget.axis == SplitAxis.horizontal
            ? Row(
                children: [
                  SizedBox(width: size1, child: widget.firstChild),
                  _buildDivider(isHorizontal: true),
                  Expanded(child: widget.secondChild),
                ],
              )
            : Column(
                children: [
                  SizedBox(height: size1, child: widget.firstChild),
                  _buildDivider(isHorizontal: false),
                  Expanded(child: widget.secondChild),
                ],
              );
      },
    );
  }

  Widget _buildDivider({required bool isHorizontal}) {
    return MouseRegion(
      cursor: isHorizontal
          ? SystemMouseCursors.resizeColumn
          : SystemMouseCursors.resizeRow,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanUpdate: (details) {
          final renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox == null) return;

          final totalSize = isHorizontal
              ? renderBox.size.width
              : renderBox.size.height;

          final delta = isHorizontal ? details.delta.dx : details.delta.dy;

          setState(() {
            _ratio += delta / totalSize;
            _ratio = _ratio.clamp(widget.minRatio, widget.maxRatio);
          });
        },
        child: Container(
          width: isHorizontal ? 8 : double.infinity,
          height: isHorizontal ? double.infinity : 8,
          color: Colors.transparent, // Hit target
          child: Center(
            child: Container(
              width: isHorizontal ? 1 : double.infinity,
              height: isHorizontal ? double.infinity : 1,
              color: AppTheme.border,
            ),
          ),
        ),
      ),
    );
  }
}
