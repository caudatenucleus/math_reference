import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';

/// Wrapper for visualizers that adds fullscreen and reset functionality.
class VisualizerWrapper extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget Function(VisualizerController controller) builder;
  final VoidCallback? onReset;

  const VisualizerWrapper({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.builder,
    this.onReset,
  });

  @override
  State<VisualizerWrapper> createState() => _VisualizerWrapperState();
}

class _VisualizerWrapperState extends State<VisualizerWrapper> {
  late VisualizerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VisualizerController();
  }

  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullscreenVisualizer(
          title: widget.title,
          subtitle: widget.subtitle,
          accentColor: widget.accentColor,
          builder: widget.builder,
          onReset: widget.onReset,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: widget.accentColor, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.subtitle,
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Reset button (always visible)
                IconButton(
                  icon: const Icon(Icons.refresh, size: 18),
                  color: Colors.white54,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  tooltip: 'Reset Scale & Position',
                  onPressed: () {
                    widget.onReset?.call();
                    _controller.notifyReset();
                  },
                ),
                // Fullscreen button
                IconButton(
                  icon: const Icon(Icons.fullscreen, size: 20),
                  color: Colors.white54,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  tooltip: 'Fullscreen',
                  onPressed: _openFullscreen,
                ),
              ],
            ),
          ),
          // Visualizer content - wrapped to prevent scroll conflicts
          Padding(
            padding: const EdgeInsets.all(12),
            child: GestureDetector(
              // Prevent vertical drag from scrolling parent
              onVerticalDragStart: (_) {},
              onVerticalDragUpdate: (_) {},
              onHorizontalDragStart: (_) {},
              onHorizontalDragUpdate: (_) {},
              behavior: HitTestBehavior.opaque,
              child: widget.builder(_controller),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fullscreen visualizer with mobile-optimized controls.
class _FullscreenVisualizer extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final Widget Function(VisualizerController controller) builder;
  final VoidCallback? onReset;

  const _FullscreenVisualizer({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.builder,
    this.onReset,
  });

  @override
  State<_FullscreenVisualizer> createState() => _FullscreenVisualizerState();
}

class _FullscreenVisualizerState extends State<_FullscreenVisualizer> {
  bool _showControls = true;
  late VisualizerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VisualizerController();
    // Enter immersive mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Restore normal mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => setState(() => _showControls = !_showControls),
          child: Stack(
            children: [
              // Visualizer content expanded
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: _showControls ? 60 : 16,
                    bottom: _showControls ? 80 : 16,
                    left: 16,
                    right: 16,
                  ),
                  child: widget.builder(_controller),
                ),
              ),

              // Top bar (collapsible)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                top: _showControls ? 0 : -60,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.primaryDark,
                        AppTheme.primaryDark.withValues(alpha: 0),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: AppTheme.headingSmall.copyWith(
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              widget.subtitle,
                              style: AppTheme.bodyMedium.copyWith(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom controls (collapsible)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                bottom: _showControls ? 0 : -80,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppTheme.primaryDark,
                        AppTheme.primaryDark.withValues(alpha: 0),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Reset button
                      _ControlButton(
                        icon: Icons.refresh,
                        label: 'Reset',
                        color: widget.accentColor,
                        onTap: () {
                          widget.onReset?.call();
                          _controller.notifyReset();
                        },
                      ),
                      const SizedBox(width: 24),
                      // Toggle controls hint
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Tap to hide controls',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Controller for visualizer state management.
class VisualizerController extends ChangeNotifier {
  bool _shouldReset = false;

  bool get shouldReset => _shouldReset;

  void notifyReset() {
    _shouldReset = true;
    notifyListeners();
    _shouldReset = false;
  }
}
