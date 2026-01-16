import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// Enhanced visualizer wrapper with reset, fullscreen, and improved gestures.
///
/// Features:
/// - Reset button to return to initial state
/// - Fullscreen toggle with parameter panel
/// - Grab-and-drag (not swipe) for panning
/// - Pinch-to-zoom with momentum
/// - Scroll pass-through when at bounds
class EnhancedVisualizerWrapper extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget Function(VisualizerController controller) builder;
  final Widget? parameterPanel;
  final VoidCallback? onReset;
  final double minZoom;
  final double maxZoom;
  final bool enablePan;
  final bool enableZoom;
  final bool allowScrollPassthrough;

  const EnhancedVisualizerWrapper({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.builder,
    this.parameterPanel,
    this.onReset,
    this.minZoom = 0.5,
    this.maxZoom = 4.0,
    this.enablePan = true,
    this.enableZoom = true,
    this.allowScrollPassthrough = true,
  });

  @override
  State<EnhancedVisualizerWrapper> createState() =>
      _EnhancedVisualizerWrapperState();
}

class _EnhancedVisualizerWrapperState extends State<EnhancedVisualizerWrapper>
    with SingleTickerProviderStateMixin {
  late VisualizerController _controller;
  bool _isFullscreen = false;
  bool _showParameters = false;

  // Gesture state
  Offset _pan = Offset.zero;
  double _zoom = 1.0;
  Offset _lastFocalPoint = Offset.zero;
  double _lastZoom = 1.0;
  // ignore: unused_field
  bool _isDragging = false;

  // Momentum animation
  late AnimationController _momentumController;
  Offset _velocity = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = VisualizerController(
      getPan: () => _pan,
      getZoom: () => _zoom,
      setPan: (p) => setState(() => _pan = p),
      setZoom: (z) =>
          setState(() => _zoom = z.clamp(widget.minZoom, widget.maxZoom)),
      reset: _reset,
    );

    _momentumController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..addListener(_applyMomentum);
  }

  @override
  void dispose() {
    _momentumController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _pan = Offset.zero;
      _zoom = 1.0;
    });
    widget.onReset?.call();
  }

  void _applyMomentum() {
    if (!_momentumController.isAnimating) {
      return;
    }

    final t = 1 - _momentumController.value;
    final dampedVelocity = _velocity * t * 0.05;

    setState(() {
      _pan += dampedVelocity;
    });
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
      if (!_isFullscreen) {
        _showParameters = false;
      }
    });
  }

  void _toggleParameters() {
    setState(() {
      _showParameters = !_showParameters;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();

    if (_isFullscreen) {
      return _buildFullscreenOverlay(content);
    }

    return _buildCard(content);
  }

  Widget _buildCard(Widget content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_buildHeader(), content],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: widget.accentColor.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          Icon(widget.icon, color: widget.accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    color: widget.accentColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    style: TextStyle(
                      color: widget.accentColor.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          _buildControlButtons(),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Reset button
        _IconButton(
          icon: Icons.refresh,
          tooltip: 'Reset',
          color: widget.accentColor,
          onPressed: _reset,
        ),
        const SizedBox(width: 4),
        // Fullscreen button
        _IconButton(
          icon: _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
          tooltip: _isFullscreen ? 'Exit Fullscreen' : 'Fullscreen',
          color: widget.accentColor,
          onPressed: _toggleFullscreen,
        ),
      ],
    );
  }

  Widget _buildContent() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      child: Listener(
        onPointerSignal: _handlePointerSignal,
        child: GestureDetector(
          onScaleStart: _handleScaleStart,
          onScaleUpdate: _handleScaleUpdate,
          onScaleEnd: _handleScaleEnd,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: BoxConstraints(minHeight: _isFullscreen ? 400 : 280),
            child: widget.builder(_controller),
          ),
        ),
      ),
    );
  }

  Widget _buildFullscreenOverlay(Widget content) {
    return Material(
      color: const Color(0xFF0D0D1A),
      child: SafeArea(
        child: Column(
          children: [
            // Fullscreen header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: widget.accentColor.withValues(alpha: 0.1),
              ),
              child: Row(
                children: [
                  Icon(widget.icon, color: widget.accentColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: widget.accentColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  if (widget.parameterPanel != null)
                    _IconButton(
                      icon: _showParameters ? Icons.tune : Icons.tune_outlined,
                      tooltip: 'Toggle Parameters',
                      color: widget.accentColor,
                      onPressed: _toggleParameters,
                    ),
                  _IconButton(
                    icon: Icons.refresh,
                    tooltip: 'Reset',
                    color: widget.accentColor,
                    onPressed: _reset,
                  ),
                  _IconButton(
                    icon: Icons.close,
                    tooltip: 'Close',
                    color: widget.accentColor,
                    onPressed: _toggleFullscreen,
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Row(
                children: [
                  Expanded(child: content),
                  if (_showParameters && widget.parameterPanel != null)
                    Container(
                      width: 280,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        border: Border(
                          left: BorderSide(
                            color: widget.accentColor.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: widget.parameterPanel,
                      ),
                    ),
                ],
              ),
            ),
            // Zoom indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.zoom_out, color: Colors.white54, size: 16),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 150,
                    child: Slider(
                      value: _zoom,
                      min: widget.minZoom,
                      max: widget.maxZoom,
                      onChanged: (v) => setState(() => _zoom = v),
                      activeColor: widget.accentColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.zoom_in, color: Colors.white54, size: 16),
                  const SizedBox(width: 16),
                  Text(
                    '${(_zoom * 100).round()}%',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      // Only handle zoom when ctrl/cmd is pressed, otherwise pass through
      if (event.kind == PointerDeviceKind.mouse) {
        // Let vertical scroll pass through to parent
        // This allows page scrolling over the visualization
      }
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _momentumController.stop();
    _lastFocalPoint = details.focalPoint;
    _lastZoom = _zoom;
    setState(() => _isDragging = true);
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Handle zoom
      if (widget.enableZoom && details.scale != 1.0) {
        _zoom = (_lastZoom * details.scale).clamp(
          widget.minZoom,
          widget.maxZoom,
        );
      }

      // Handle pan (grab-and-drag)
      if (widget.enablePan) {
        final delta = details.focalPoint - _lastFocalPoint;
        _pan += delta;
        _lastFocalPoint = details.focalPoint;
        _velocity = delta;
      }
    });
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    setState(() => _isDragging = false);

    // Apply momentum
    if (_velocity.distance > 1) {
      _momentumController.forward(from: 0);
    }
  }
}

/// Controller for managing visualizer state from child widgets
class VisualizerController {
  final Offset Function() getPan;
  final double Function() getZoom;
  final void Function(Offset) setPan;
  final void Function(double) setZoom;
  final VoidCallback reset;

  const VisualizerController({
    required this.getPan,
    required this.getZoom,
    required this.setPan,
    required this.setZoom,
    required this.reset,
  });

  Offset get pan => getPan();
  double get zoom => getZoom();
}

/// Small icon button for visualizer controls
class _IconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _IconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      ),
    );
  }
}
