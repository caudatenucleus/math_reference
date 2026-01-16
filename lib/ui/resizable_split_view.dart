import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResizableSplitView extends StatefulWidget {
  final Widget? left;
  final Widget? right;
  final bool vertical;
  final double initialRatio;
  final double minSize; // In pixels
  final double snapTolerance; // 0.05 = 5%
  final String? persistenceKey;
  final VoidCallback? onLeftClose;
  final VoidCallback? onRightClose;

  const ResizableSplitView({
    super.key,
    this.left,
    this.right,
    this.vertical = false,
    this.initialRatio = 0.5,
    this.minSize = 50,
    this.snapTolerance = 0.05,
    this.persistenceKey,
    this.onLeftClose,
    this.onRightClose,
  });

  @override
  State<ResizableSplitView> createState() => _ResizableSplitViewState();
}

class _ResizableSplitViewState extends State<ResizableSplitView> {
  late double _ratio;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio;
    if (widget.persistenceKey != null) {
      _loadRatio();
    }
  }

  // ... _loadRatio and _saveRatio ...
  Future<void> _loadRatio() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(widget.persistenceKey!);
      if (saved != null && mounted) {
        setState(() {
          _ratio = saved.clamp(0.0, 1.0);
        });
      }
    } catch (e) {
      debugPrint('Error loading split ratio: $e');
    }
  }

  Future<void> _saveRatio() async {
    if (widget.persistenceKey == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(widget.persistenceKey!, _ratio);
    } catch (e) {
      debugPrint('Error saving split ratio: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.left == null && widget.right == null) {
      return const SizedBox.shrink();
    }
    if (widget.left == null) {
      return widget.right!;
    }
    if (widget.right == null) {
      return widget.left!;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSize = widget.vertical
            ? constraints.maxHeight
            : constraints.maxWidth;

        final size1 = totalSize * _ratio;

        return widget.vertical
            ? Column(
                children: [
                  SizedBox(height: size1, child: widget.left),
                  _buildDivider(totalSize, true),
                  Expanded(child: widget.right!),
                ],
              )
            : Row(
                children: [
                  SizedBox(width: size1, child: widget.left),
                  _buildDivider(totalSize, false),
                  Expanded(child: widget.right!),
                ],
              );
      },
    );
  }

  Widget _buildDivider(double totalSize, bool isVertical) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanUpdate: (details) {
        final delta = isVertical ? details.delta.dy : details.delta.dx;
        setState(() {
          _ratio += delta / totalSize;
          _ratio = _ratio.clamp(0.0, 1.0);
        });
      },
      onPanEnd: (_) {
        if (_ratio < widget.snapTolerance && widget.onLeftClose != null) {
          widget.onLeftClose!();
        } else if (_ratio > (1.0 - widget.snapTolerance) &&
            widget.onRightClose != null) {
          widget.onRightClose!();
        } else {
          _saveRatio();
        }
      },
      child: MouseRegion(
        cursor: isVertical
            ? SystemMouseCursors.resizeRow
            : SystemMouseCursors.resizeColumn,
        child: Container(
          width: isVertical ? double.infinity : 6,
          height: isVertical ? 6 : double.infinity,
          color: Colors.black,
          child: Center(
            child: Container(
              width: isVertical ? double.infinity : 1,
              height: isVertical ? 1 : double.infinity,
              color: Colors.grey[800],
            ),
          ),
        ),
      ),
    );
  }
}
