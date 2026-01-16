import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum ResizeEdge { left, right }

class ResizableContainer extends StatefulWidget {
  final Widget child;
  final double initialWidth;
  final double minWidth;
  final double maxWidth;
  final ResizeEdge edge;

  const ResizableContainer({
    super.key,
    required this.child,
    this.initialWidth = 250,
    this.minWidth = 100,
    this.maxWidth = 600,
    this.edge = ResizeEdge.right,
  });

  @override
  State<ResizableContainer> createState() => _ResizableContainerState();
}

class _ResizableContainerState extends State<ResizableContainer> {
  late double _width;

  @override
  void initState() {
    super.initState();
    _width = widget.initialWidth;
  }

  @override
  void didUpdateWidget(ResizableContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialWidth != oldWidget.initialWidth) {
      _width = widget.initialWidth;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: 0,
            bottom: 0,
            left: widget.edge == ResizeEdge.left ? 0 : null,
            right: widget.edge == ResizeEdge.right ? 0 : null,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeColumn,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    if (widget.edge == ResizeEdge.right) {
                      _width += details.delta.dx;
                    } else {
                      _width -= details.delta.dx;
                    }
                    _width = _width.clamp(widget.minWidth, widget.maxWidth);
                  });
                },
                child: Container(
                  width: 4,
                  color: Colors.transparent, // Invisible but grabbable
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    color: AppTheme.border, // Visible divider line
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
