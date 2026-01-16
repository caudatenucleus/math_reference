import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'dart:io'; // Platform check
import 'package:flutter/services.dart'; // For HardwareKeyboard
import 'package:flutter/gestures.dart'; // For PointerEvents
import 'package:provider/provider.dart';
import 'dart:ui' as ui;
import 'package:vector_math/vector_math_64.dart'
    hide Colors; // Avoid conflict with Material Colors

import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';
import '../rendering/gpu_renderer.dart';
import 'geometry_painter.dart';
import '../widgets/node_search_palette.dart'; // Add import
import '../../../core/platform/cursor_warp_service.dart';
import '../core/ray_utils.dart';
import 'grid_painter.dart';
import '../widgets/performance_overlay.dart';
import '../interaction/object_mode_manager.dart';
import '../interaction/hierarchy_manager.dart';
import '../core/object_nodes.dart';
import '../../../../core/selection/selection_manager.dart';

enum _GizmoHandle {
  none,
  // Translate Axis
  translateX,
  translateY,
  translateZ,
  // Translate Plane
  translatePlaneXY,
  translatePlaneXZ,
  translatePlaneYZ,

  // Scale Axis
  scaleAxisX,
  scaleAxisY,
  scaleAxisZ,
  // Scale Plane
  scalePlaneXY,
  scalePlaneXZ,
  scalePlaneYZ,

  // Rotate Rings
  rotateX,
  rotateY,
  rotateZ,

  // Legacy aliases (mapped to Translate for now, or removed if possible)
  // We will remove x,y,z to force update code to explicit names
  // planeXY -> translatePlaneXY
}

enum _TransformAxis { none, x, y, z }

class GeometryRenderTab extends StatefulWidget {
  final NodeTree tree;
  final VoidCallback? onAddObject; // Callback to trigger Add Object menu

  const GeometryRenderTab({super.key, required this.tree, this.onAddObject});

  @override
  State<GeometryRenderTab> createState() => _GeometryRenderTabState();
}

class _GeometryRenderTabState extends State<GeometryRenderTab> {
  // State
  // Object Mode
  late ObjectModeManager _objectModeManager;
  late HierarchyManager _hierarchyManager;

  List<GeoMesh> _meshes = [];
  List<GeoPoints> _pointClouds = [];
  List<GeoInstances> _instances = []; // New
  bool _isLoading = false;
  // Previously cached screen geometry, now handled by Painter in world space
  // Float32List? _gridVertices;
  // Float32List? _axesVertices;
  // Map<String, Float32List>? _sceneGizmos;

  Size? _viewportSize;

  RenderMode _renderMode = RenderMode.solid;
  bool _showGrid = true;
  bool _showAxes = true;
  bool _showGizmos = true;

  // Granular Axis Toggles
  bool _showAxesXY = true; // All planes visible by default
  bool _showAxesXZ = true;
  bool _showAxesYZ = true;
  bool _showAxisX = true;
  bool _showAxisY = true;
  bool _showAxisZ = true;

  // Viewport Mode
  // Viewport Mode managed by SelectionManager
  // Helpers
  InteractionMode get _interactionMode =>
      context.read<SelectionManager>().interactionMode;
  ElementSelectionMode get _elementMode =>
      context.read<SelectionManager>().elementMode;

  // Transform Settings
  _TransformOrientation _orientation = _TransformOrientation.global;
  _TransformPivot _pivot = _TransformPivot.medianPoint;
  bool _snapEnabled = false;
  bool _proportionalEditing = false;
  // Removed duplicate declaration

  // Navigation State
  // Spherical coordinates for Orbit
  double _orbitRadius = 10.0;
  double _startOrbitRadius = 10.0;
  double _orbitTheta = 45.0 * (3.14159 / 180.0); // Polar angle (from Y axis)
  double _orbitPhi = 45.0 * (3.14159 / 180.0); // Azimuthal angle (in XZ plane)
  Vector3 _panOffset = Vector3.zero();
  Timer? _updateDebounce;

  // Cached Camera State for Gizmo
  Vector3 _cameraPosition = Vector3(10, 10, 10);
  Vector3 _cameraTarget = Vector3.zero();

  // Mouse drag tracking
  Offset? _lastMousePos;
  bool _isOrbiting = false;
  bool _isPanning = false;
  bool _isZooming = false;
  bool _isGizmoDragging = false;

  // Box Selection State
  bool _isBoxSelecting = false;
  Offset? _boxSelectStart;
  Rect? _selectionBox;
  double _scaleStartRadius = 5.0;

  // Focus used for keyboard shortcuts
  final FocusNode _viewportFocus = FocusNode();

  // Key repeat acceleration
  LogicalKeyboardKey? _lastHeldKey;
  int _keyRepeatCount = 0;

  // Perspective/Orthographic toggle
  bool _isOrthographic = false;

  // Gizmo hover state
  bool _isGizmoHovered = false;

  // 3D Cursor
  final Vector3 _cursor3DPosition = Vector3.zero();
  final bool _showCursor3D = true;

  // Object Selection
  bool _isObjectSelected = true; // Default: mesh is selected

  // Local View (isolate selected object)
  bool _isLocalView = false;

  // Snap Controls
  bool _isSnapEnabled = false;
  _SnapMode _snapMode = _SnapMode.increment;

  // Viewport Option State
  // Transformation Logic
  _TransformOperation _currentOperation = _TransformOperation.none;
  _TransformAxis _lockedAxis = _TransformAxis.none;
  Offset? _transformStartMouse;
  Offset? _currentMousePos;
  Vector3? _currentWorldMousePos;
  Vector3? _constraintAxis;
  Vector3? _constraintPlaneNormal;
  Vector3? _startGizmoHit; // 3D Hit point at start of drag
  _GizmoHandle _activeHandle = _GizmoHandle.none;

  // Helpers for Ray-Casting
  Vector3? _intersectRayPlane(
    Vector3 rayOrigin,
    Vector3 rayDir,
    Vector3 planePoint,
    Vector3 planeNormal,
  ) {
    final denom = planeNormal.dot(rayDir);
    if (denom.abs() < 1e-6) return null; // Parallel
    final t = (planePoint - rayOrigin).dot(planeNormal) / denom;
    if (t < 0) return null; // Behind ray
    return rayOrigin + rayDir * t;
  }

  (Vector3, Vector3) _getMouseRay(Offset screenPos) {
    if (_viewportSize == null) return (Vector3.zero(), Vector3(0, 0, 1));

    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);

    final Matrix4 projMatrix;
    if (_isOrthographic) {
      final distance = (_cameraPosition - _cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = _viewportSize!.width / _viewportSize!.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        _viewportSize!.width / _viewportSize!.height,
        0.1,
        100.0,
      );
    }

    return RayUtils.screenToWorldRay(
      screenX: screenPos.dx,
      screenY: screenPos.dy,
      screenWidth: _viewportSize!.width,
      screenHeight: _viewportSize!.height,
      viewMatrix: viewMatrix,
      projMatrix: projMatrix,
    );
  }

  // Undo/Redo
  final List<_UndoCommand> _undoStack = [];
  final List<_UndoCommand> _redoStack = [];

  // UI Feedback
  final String _activeKeymapName = "";
  List<String> _activeKeymapKeys = [];
  // Track current mouse position for re-calculation
  // Store initial values for object transform
  // Store initial values for object transform
  Vector3 _transformStartTranslation = Vector3.zero();
  Quaternion _transformStartRotation = Quaternion.identity();
  // Vector3 _transformStartRotationEuler removed
  Vector3 _transformStartScale = Vector3(1, 1, 1);

  // Gizmo Interaction State
  _GizmoHandle _hoveredHandle = _GizmoHandle.none;
  _TransformOperation _activeGizmoMode =
      _TransformOperation.translate; // Which gizmo is shown default

  // Sidebar State
  bool _showSidebar = false;

  @override
  void initState() {
    super.initState();
    widget.tree.addListener(_onTreeChanged);

    // Initialize Managers
    _objectModeManager = ObjectModeManager(widget.tree);
    _hierarchyManager = HierarchyManager(widget.tree);

    _objectModeManager.addListener(_onObjectModeChanged);

    // Initialize Camera
    _updateCamera();
    // Initial render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runRender(_viewportSize ?? const Size(100, 100), widget.tree);
    });
  }

  @override
  void dispose() {
    widget.tree.removeListener(_onTreeChanged);
    _objectModeManager.removeListener(_onObjectModeChanged);
    _objectModeManager.dispose();
    _updateDebounce?.cancel();
    _viewportFocus.dispose();
    super.dispose();
  }

  void _onObjectModeChanged() {
    if (mounted) {
      // Re-render when object transforms change
      // Ideally we only re-render if topology changes, but for now we re-render all to reflect matrix updates
      // Optimization: HierarchyManager updates runtime matrices, Viewport reads them.
      // If we are just moving an object, we might not need full GpuRenderer compute?
      // But GpuRenderer needs to know the new World Matrix to bake geometry?
      // If GpuRenderer uses ObjectNodes, it needs to re-eval.

      // Update Hierarchy
      _hierarchyManager.updateMatrices();

      setState(() {}); // Trigger UI rebuild (Gizmo position etc)

      // If not transforming (idle), trigger full render?
      // Or if transforming, trigger full render?
      // Real-time render is heavy.
      // Maybe we interpret Gizmo drag as "Preview" and only commit on release?
      // But user wants "Viewport sync".

      // For now, simple re-render.
      _onTreeChanged();
    }
  }

  @override
  void didUpdateWidget(GeometryRenderTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tree != oldWidget.tree) {
      oldWidget.tree.removeListener(_onTreeChanged);
      widget.tree.addListener(_onTreeChanged);

      _objectModeManager.removeListener(_onObjectModeChanged);
      _objectModeManager.dispose();
      _objectModeManager = ObjectModeManager(widget.tree);
      _hierarchyManager = HierarchyManager(widget.tree);
      _objectModeManager.addListener(_onObjectModeChanged);

      // Trigger Re-render with new tree
      _runRender(_viewportSize ?? Size.zero, widget.tree);
    }
  }

  void _onTreeChanged() {
    if (mounted) {
      print("GeometryRenderTab _onTreeChanged called!");
      _runRender(_viewportSize ?? Size(100, 100), widget.tree);
    }
  }

  void _updateCamera() {
    // Convert Spherical to Cartesian for Camera Position
    // Y is Up.
    // x = r * sin(theta) * sin(phi)
    // z = r * sin(theta) * cos(phi)
    // y = r * cos(theta)

    // Clamp Theta to avoid gimbal lock at poles (nearly 0 to nearly π)
    // Allow 360 rotation (User Request).
    // Avoid exact poles where sin(theta) == 0 to prevent ViewMatrix singularity (Up || ViewDir).
    // Loop theta or clamp? Unrestricted is requested.
    // Just ensure we don't land EXACTLY on k*Pi.
    if ((_orbitTheta % pi).abs() < 0.001) {
      _orbitTheta += 0.001;
    }
    // _orbitTheta = _orbitTheta.clamp(0.001, pi - 0.001); // Removed strict clamp

    final x = _orbitRadius * sin(_orbitTheta) * sin(_orbitPhi);
    final y = _orbitRadius * cos(_orbitTheta);
    final z = _orbitRadius * sin(_orbitTheta) * cos(_orbitPhi);

    _cameraPosition = Vector3(x, y, z) + _panOffset;
    _cameraTarget = _panOffset; // Looking at pan center
  }

  // Performance Metrics
  PerformanceMetrics? _metrics;

  Future<void> _runRender(Size size, NodeTree? tree) async {
    if (tree == null) return;

    // Debounce to prevent UI freeze during rapid updates
    _updateDebounce?.cancel();
    _updateDebounce = Timer(const Duration(milliseconds: 16), () async {
      await _executeRender(size, tree);
    });
  }

  Future<void> _executeRender(Size size, NodeTree tree) async {
    if (_isLoading) return; // Simple lock
    if (!mounted) return;

    // Set loading *after* async gap check? No, before.
    // Ideally we set it in setState, but we want to avoid flicker.
    // _isLoading = true;

    final stopwatch = Stopwatch()..start();
    // Approximate memory usage: Vertices * 12 bytes + Colors * 4 bytes + Overhead
    int primitiveCount = 0;
    int memoryEstimate = 0;

    try {
      final result = await GpuRenderer().computeGeometry(tree);
      stopwatch.stop();

      if (mounted) {
        setState(() {
          _meshes.clear();
          _pointClouds.clear();
          _instances.clear();

          if (result is List) {
            for (final item in result) {
              if (item is GeoMesh)
                _meshes.add(item);
              else if (item is GeoPoints)
                _pointClouds.add(item);
              else if (item is GeoInstances)
                _instances.add(item);
            }
          } else if (result is GeoMesh) {
            _meshes.add(result);
          } else if (result is GeoPoints) {
            _pointClouds.add(result);
          } else if (result is GeoInstances) {
            _instances.add(result);
          }

          primitiveCount = 0;
          memoryEstimate = 0;

          for (final m in _meshes) {
            primitiveCount += m.vertexCount;
            memoryEstimate += (m.vertexCount * 12) + (m.colors.length * 4);
          }
          for (final p in _pointClouds) {
            primitiveCount += p.count;
            memoryEstimate += (p.count * 12);
          }
          for (final i in _instances) {
            primitiveCount += i.count * i.referenceMesh.vertexCount;
            // Shared mesh data, lightweight instance transforms
            memoryEstimate += (i.count * 64);
          }

          _isLoading = false;

          // Update Metrics
          // FPS is hard to measure accurately here without frame callbacks,
          // but we can track render frequency.
          // For now, let's use a simple moving average of eval time or just show Eval Time.
          // True FPS comes from the Painter loop which is driven by user interaction mostly.
          // Let's assume 60fps nominal or 1000/evalTime for "potential" max fps of logic.
          double potentialFps = stopwatch.elapsedMilliseconds > 0
              ? 1000.0 / stopwatch.elapsedMilliseconds
              : 60.0;
          if (potentialFps > 60.0) potentialFps = 60.0; // Cap visual

          _metrics = PerformanceMetrics(
            fps: potentialFps,
            evaluationTimeMs: stopwatch.elapsedMilliseconds,
            primitiveCount: primitiveCount,
            memoryMB: (memoryEstimate / 1024 / 1024).ceil(),
          );
        });
      }
    } catch (e) {
      debugPrint("Render Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    // Update active keys for UI
    if (event is KeyDownEvent || event is KeyUpEvent) {
      if (mounted) {
        setState(() {
          _activeKeymapKeys = HardwareKeyboard.instance.logicalKeysPressed
              .map((k) => k.keyLabel)
              .toList();
        });
      }
    }

    // Ensure we are mounted before using context
    if (!mounted) return KeyEventResult.ignored;
    // Watch/Read logic handles updates, but here we just read specific state if needed.

    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final logicalKey = event.logicalKey;

    final isCtrl = HardwareKeyboard.instance.isControlPressed;
    final isShift = HardwareKeyboard.instance.isShiftPressed;

    // Key repeat acceleration
    if (_lastHeldKey == logicalKey) {
      _keyRepeatCount++;
    } else {
      _lastHeldKey = logicalKey;
      _keyRepeatCount = 1;
    }

    // Acceleration multiplier: starts at 1.0, ramps up to 5.0 over 20 repeats
    final acceleration = 1.0 + (_keyRepeatCount / 5).clamp(0.0, 4.0);

    bool handled = false;
    final panStep = 0.5 * acceleration;
    final zoomStep = 0.5 * acceleration;
    final orbitStep = 0.1 * acceleration;

    setState(() {
      // --- VIEW ALIGNMENT (Numpad 1/3/7/9) ---
      // Numpad 1: Front / Ctrl+1: Back
      if (logicalKey == LogicalKeyboardKey.numpad1) {
        _orbitTheta = pi / 2;
        _orbitPhi = isCtrl ? pi : 0;
        handled = true;
      }
      // Numpad 3: Right / Ctrl+3: Left
      else if (logicalKey == LogicalKeyboardKey.numpad3) {
        _orbitTheta = pi / 2;
        _orbitPhi = isCtrl ? -pi / 2 : pi / 2;
        handled = true;
      }
      // Numpad 7: Top / Ctrl+7: Bottom
      else if (logicalKey == LogicalKeyboardKey.numpad7) {
        _orbitTheta = isCtrl ? pi - 0.001 : 0.001;
        _orbitPhi = 0;
        handled = true;
      }
      // Numpad 9: Orbit 180 (Opposite)
      else if (logicalKey == LogicalKeyboardKey.numpad9) {
        _orbitPhi += pi;
        handled = true;
      }
      // Numpad 5: Toggle Perspective/Orthographic
      else if (logicalKey == LogicalKeyboardKey.numpad5) {
        _isOrthographic = !_isOrthographic;
        handled = true;
      }
      // Numpad /: Toggle Local View (isolate selected object)
      else if (logicalKey == LogicalKeyboardKey.numpadDivide ||
          logicalKey == LogicalKeyboardKey.slash) {
        if (_isObjectSelected) {
          _isLocalView = !_isLocalView;
          handled = true;
        }
      }
      // --- ORBIT (Numpad 2/4/6/8) ---
      else if (logicalKey == LogicalKeyboardKey.numpad2) {
        if (isCtrl) {
          // Pan down
          _panOffset.y -= panStep;
        } else {
          _orbitTheta += orbitStep; // Orbit down
        }
        handled = true;
      } else if (logicalKey == LogicalKeyboardKey.numpad8) {
        if (isCtrl) {
          // Pan up
          _panOffset.y += panStep;
        } else {
          _orbitTheta -= orbitStep; // Orbit up
        }
        handled = true;
      } else if (logicalKey == LogicalKeyboardKey.numpad4) {
        if (isShift) {
          // Roll left (currently not affecting render, but tracked)
          // _rollAngle -= rollAngle; // Would need state
        } else if (isCtrl) {
          // Pan left
          _panOffset.x -= panStep;
        } else {
          _orbitPhi -= orbitStep; // Orbit left
        }
        handled = true;
      } else if (logicalKey == LogicalKeyboardKey.numpad6) {
        if (isShift) {
          // Roll right
        } else if (isCtrl) {
          // Pan right
          _panOffset.x += panStep;
        } else {
          _orbitPhi += orbitStep; // Orbit right
        }
        handled = true;
      }
      // --- AXIS LOCKING (X, Y, Z) ---
      if (_currentOperation != _TransformOperation.none) {
        // G/R/S Active -> Handle Axis Constraints
        // If Shift is pressed -> Plane Lock
        // Else -> Axis Lock
        _constraintAxis = null;
        _constraintPlaneNormal = null;

        if (logicalKey == LogicalKeyboardKey.keyX) {
          if (isShift) {
            _constraintPlaneNormal = Vector3(1, 0, 0); // Lock YZ Plane
          } else {
            _constraintAxis = Vector3(1, 0, 0); // Lock X Axis
          }
          handled = true;
        } else if (logicalKey == LogicalKeyboardKey.keyY) {
          if (isShift) {
            _constraintPlaneNormal = Vector3(0, 1, 0); // Lock XZ Plane
          } else {
            _constraintAxis = Vector3(0, 1, 0); // Lock Y Axis
          }
          handled = true;
        } else if (logicalKey == LogicalKeyboardKey.keyZ) {
          if (isShift) {
            _constraintPlaneNormal = Vector3(0, 0, 1); // Lock XY Plane
          } else {
            _constraintAxis = Vector3(0, 0, 1); // Lock Z Axis
          }
          handled = true;
        }
        if (handled) _reapplyTransform();
      }
      // --- ZOOM (Numpad +/-) ---
      else if (isCtrl &&
          (logicalKey == LogicalKeyboardKey.numpadAdd ||
              logicalKey == LogicalKeyboardKey.equal)) {
        _orbitRadius -= zoomStep;
        _orbitRadius = _orbitRadius.clamp(0.1, 100.0);
        handled = true;
      } else if (isCtrl &&
          (logicalKey == LogicalKeyboardKey.numpadSubtract ||
              logicalKey == LogicalKeyboardKey.minus)) {
        _orbitRadius += zoomStep;
        _orbitRadius = _orbitRadius.clamp(0.1, 100.0);
        handled = true;
      }
      // --- FRAMING ---
      // Home: Frame All
      else if (logicalKey == LogicalKeyboardKey.home) {
        _panOffset = Vector3.zero();
        _orbitRadius = 10.0;
        _startOrbitRadius = 10.0; // For Pinch Zoom tracking
        _orbitTheta = 45.0 * (pi / 180.0);
        _orbitPhi = 45.0 * (pi / 180.0);
        handled = true;
      }
      // Numpad . (Period): Frame Selected (Center)
      else if (logicalKey == LogicalKeyboardKey.numpadDecimal ||
          logicalKey == LogicalKeyboardKey.period) {
        _panOffset = Vector3.zero();
        handled = true;
      }
      // --- MODE TOGGLE ---
      // Tab: Toggle Edit Mode (Blender standard)
      else if (logicalKey == LogicalKeyboardKey.tab) {
        // Only toggle mode if the viewport has direct focus (not editing text)
        if (_viewportFocus.hasPrimaryFocus) {
          final sel = context.read<SelectionManager>();
          if (sel.interactionMode == InteractionMode.object) {
            sel.interactionMode = InteractionMode.edit;
          } else {
            sel.interactionMode = InteractionMode.object;
          }
          handled = true;
        }
      }
      // --- SELECTION ELEMENT MODE (1, 2, 3) ---
      else if (logicalKey == LogicalKeyboardKey.digit1) {
        context.read<SelectionManager>().elementMode =
            ElementSelectionMode.vertex;
        handled = true;
      } else if (logicalKey == LogicalKeyboardKey.digit2) {
        context.read<SelectionManager>().elementMode =
            ElementSelectionMode.edge;
        handled = true;
      } else if (logicalKey == LogicalKeyboardKey.digit3) {
        context.read<SelectionManager>().elementMode =
            ElementSelectionMode.face;
        handled = true;
      }
      // --- OBJECT TRANSFORMATION (G, R, S) ---
      else if (_isObjectSelected &&
          context.read<SelectionManager>().interactionMode ==
              InteractionMode.object) {
        // Delegate to ObjectModeManager
        // Map G/R/S to startTransform
        if (_objectModeManager.handleKeyEvent(event)) {
          handled = true;
          // Sync internal state if needed, but Manager handles logic.
          // We just need to trigger repaints via the listener.
          debugPrint('ObjectModeManager handled key: $logicalKey');
        } else if (logicalKey == LogicalKeyboardKey.keyG) {
          // Legacy/Fallback safe-guard if manager doesn't handle (it should)
          handled = true;
        }
      }

      if (!handled && logicalKey == LogicalKeyboardKey.keyN) {
        _showSidebar = !_showSidebar;
        handled = true;
      }

      // Shift+A: Add Object
      if (isShift && logicalKey == LogicalKeyboardKey.keyA) {
        _showSearchPalette();
        handled = true;
      }

      // Undo/Redo
      if (isCtrl && logicalKey == LogicalKeyboardKey.keyZ) {
        if (isShift) {
          _redo();
        } else {
          _undo();
        }
        handled = true;
      }

      // --- CONFIRM / CANCEL TRANSFORM ---
      if (_currentOperation != _TransformOperation.none) {
        if (logicalKey == LogicalKeyboardKey.escape) {
          _cancelTransform();
          handled = true;
        } else if (logicalKey == LogicalKeyboardKey.enter ||
            logicalKey == LogicalKeyboardKey.numpadEnter) {
          _confirmTransform();
          handled = true;
        }
      }
    });

    if (handled) {
      _updateCamera();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // --- TRANSFORMATION LOGIC ---

  void _showSearchPalette() {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black54),
            ),
          ),
          Positioned(
            left: _lastMousePos?.dx ?? 100,
            top: _lastMousePos?.dy ?? 200,
            width: 250,
            height: 300,
            child: Material(
              color: Colors.transparent,
              child: NodeSearchPalette(
                onDismiss: () => Navigator.of(context).pop(),
                onNodeSelected: (node) {
                  Navigator.of(context).pop();
                  // Add node to tree
                  // Center it at origin or cursor?
                  // For now, let's just add it.
                  widget.tree.addNode(node);

                  // Auto-connect to Output if first geo
                  // (Simplified from Editor logic)
                  try {
                    if (node.outputs.any(
                      (s) => s.type == SocketType.geometry,
                    )) {
                      // Connect if empty?
                      // widget.tree.addLink(...)
                      // Let's keep it simple for now and just add the node.
                    }
                  } catch (_) {}
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startTransform(_TransformOperation op) {
    if (widget.tree.nodes.isEmpty) return;

    // Find the active TransformNode (simplified: find first TransformNode)
    // In a real app, this would be the 'active' node based on selection
    TransformNode? targetNode;
    try {
      targetNode =
          widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
              as TransformNode;
    } catch (_) {
      debugPrint('No TransformNode found!');
      return;
    }

    // cache initial values
    // We need to read from the socket inputs (value)
    // Since we are editing the inputs of the node
    final translationSocket = targetNode.inputs.firstWhere(
      (s) => s.id == 'in_translation',
    );
    final rotationSocket = targetNode.inputs.firstWhere(
      (s) => s.id == 'in_rotation',
    );
    final scaleSocket = targetNode.inputs.firstWhere((s) => s.id == 'in_scale');

    if (_lastMousePos == null) return;

    setState(() {
      _currentOperation = op;
      _activeGizmoMode = op; // Update the gizmo that is displayed
      _lockedAxis = _TransformAxis.none;
      _transformStartMouse = _lastMousePos!;
      _currentMousePos = _lastMousePos!;
      _transformStartTranslation = (translationSocket.value as Vector3).clone();
      _transformStartRotation = (rotationSocket.value as Quaternion).clone();
      _transformStartScale = (scaleSocket.value as Vector3).clone();

      _constraintAxis = null;
      _constraintPlaneNormal = null;
      _startGizmoHit = null;

      // Determine Constraints from Handle
      // Logic moved/duplicated here to ensure _startGizmoHit is calculated correctly at start
      if (_hoveredHandle != _GizmoHandle.none) {
        _activeHandle = _hoveredHandle;
        switch (_hoveredHandle) {
          case _GizmoHandle.translateX:
          case _GizmoHandle.scaleAxisX:
          case _GizmoHandle.rotateX:
            _lockedAxis = _TransformAxis.x;
            _constraintAxis = Vector3(1, 0, 0);
            break;
          case _GizmoHandle.translateY:
          case _GizmoHandle.scaleAxisY:
          case _GizmoHandle.rotateY:
            _lockedAxis = _TransformAxis.y;
            _constraintAxis = Vector3(0, 1, 0);
            break;
          case _GizmoHandle.translateZ:
          case _GizmoHandle.scaleAxisZ:
          case _GizmoHandle.rotateZ:
            _lockedAxis = _TransformAxis.z;
            _constraintAxis = Vector3(0, 0, 1);
            break;
          case _GizmoHandle.translatePlaneXY:
          case _GizmoHandle.scalePlaneXY:
            _lockedAxis = _TransformAxis.z;
            _constraintPlaneNormal = Vector3(0, 0, 1);
            break;
          case _GizmoHandle.translatePlaneXZ:
          case _GizmoHandle.scalePlaneXZ:
            _lockedAxis = _TransformAxis.y;
            _constraintPlaneNormal = Vector3(0, 1, 0);
            break;
          case _GizmoHandle.translatePlaneYZ:
          case _GizmoHandle.scalePlaneYZ:
            _lockedAxis = _TransformAxis.x;
            _constraintPlaneNormal = Vector3(1, 0, 0);
            break;
          default:
            break;
        }

        // Apply Local Rotation to constraints if needed
        if (_orientation == _TransformOrientation.local) {
          if (_constraintAxis != null) {
            _constraintAxis = _transformStartRotation.rotate(_constraintAxis!);
          }
          if (_constraintPlaneNormal != null) {
            _constraintPlaneNormal = _transformStartRotation.rotate(
              _constraintPlaneNormal!,
            );
          }
        }

        final cAxis = _constraintAxis;
        final cNormal = _constraintPlaneNormal;

        // Calculate Start Gizmo Hit (3D)
        if (_transformStartMouse != null) {
          final (rayOrigin, rayDir) = _getMouseRay(_transformStartMouse!);

          if (cNormal != null) {
            // Planar Interaction (Translate/Scale Plane)
            _startGizmoHit = _intersectRayPlane(
              rayOrigin,
              rayDir,
              _transformStartTranslation,
              cNormal,
            );
          } else if (cAxis != null) {
            // Linear (Axis) Interaction OR Rotation (Axis is Normal)
            if (op == _TransformOperation.rotate) {
              // Rotate: Intersection with Plane perp to Axis
              _startGizmoHit = _intersectRayPlane(
                rayOrigin,
                rayDir,
                _transformStartTranslation,
                cAxis,
              );
            } else {
              // Translate/Scale Axis: Intersection with Plane containing Axis facing camera
              final viewDir = (_cameraTarget - _cameraPosition).normalized();
              // Plane Normal = Cross(Axis, Cross(Axis, ViewDir))
              // This vector is perp to Axis, and lies in the plane defined by Axis and ViewDir.
              // So it faces the camera as much as possible while being perpendicular to Axis?
              // Wait. We want a plane that CONTAINS the axis. So Plane Normal must be perpendicular to Axis.
              // Correct.

              Vector3 planeNormal = cAxis.cross(cAxis.cross(viewDir));
              if (planeNormal.length2 < 0.001) {
                planeNormal = viewDir; // Fallback
              }
              planeNormal.normalize();

              final planeHit = _intersectRayPlane(
                rayOrigin,
                rayDir,
                _transformStartTranslation,
                planeNormal,
              );
              if (planeHit != null) {
                // Project hit onto Axis Line to ensure 1D movement
                // Closest point on line
                final toPoint = planeHit - _transformStartTranslation;
                final proj = toPoint.dot(cAxis);
                _startGizmoHit = _transformStartTranslation + cAxis * proj;
              }
            }
          }
        }
      } else {
        // Keyboard start or no handle - default to center
        _startGizmoHit = _transformStartTranslation;
      }
    });
  }

  String _getTransformStatusText() {
    String opName = '';
    switch (_currentOperation) {
      case _TransformOperation.translate:
        opName = 'Translate';
        break;
      case _TransformOperation.rotate:
        opName = 'Rotate';
        break;
      case _TransformOperation.scale:
        opName = 'Scale';
        break;
      default:
        return '';
    }

    String axisInfo = '';
    if (_lockedAxis != _TransformAxis.none) {
      axisInfo = ' among ${_getAxisLabel(_lockedAxis)}';
    } else if (_constraintPlaneNormal != null) {
      if (_constraintPlaneNormal!.x.abs() > 0.9)
        axisInfo = ' on YZ Plane';
      else if (_constraintPlaneNormal!.y.abs() > 0.9)
        axisInfo = ' on XZ Plane';
      else
        axisInfo = ' on XY Plane';
    }

    // TODO: Add actual values (delta) here if available
    return '$opName$axisInfo';
  }

  String _getAxisLabel(_TransformAxis axis) {
    switch (axis) {
      case _TransformAxis.x:
        return 'X';
      case _TransformAxis.y:
        return 'Y';
      case _TransformAxis.z:
        return 'Z';
      default:
        return '';
    }
  }

  void _confirmTransform() {
    if (_currentOperation == _TransformOperation.none) return;

    // Capture Undo Command
    final targetNode =
        widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
            as TransformNode;

    final t =
        targetNode.inputs.firstWhere((s) => s.id == 'in_translation').value
            as Vector3;
    final r =
        targetNode.inputs.firstWhere((s) => s.id == 'in_rotation').value
            as Quaternion;
    final s =
        targetNode.inputs.firstWhere((s) => s.id == 'in_scale').value
            as Vector3;

    final cmd = _TransformCommand(
      node: targetNode,
      oldTranslation: _transformStartTranslation,
      oldRotation: _transformStartRotation,
      oldScale: _transformStartScale,
      newTranslation: t.clone(),
      newRotation: r.clone(),
      newScale: s.clone(),
    );
    _pushCommand(cmd);

    setState(() {
      _currentOperation = _TransformOperation.none;
      _lockedAxis = _TransformAxis.none;
      _transformStartMouse = null;
      _constraintAxis = null;
      _constraintPlaneNormal = null;
    });

    _runRender(_viewportSize ?? Size.zero, widget.tree);
  }

  void _cancelTransform() {
    if (_currentOperation == _TransformOperation.none) return;

    // Revert values
    final targetNode =
        widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
            as TransformNode;

    targetNode.inputs.firstWhere((s) => s.id == 'in_translation').value =
        _transformStartTranslation;
    targetNode.inputs.firstWhere((s) => s.id == 'in_rotation').value =
        _transformStartRotation;
    targetNode.inputs.firstWhere((s) => s.id == 'in_scale').value =
        _transformStartScale;

    setState(() {
      _currentOperation = _TransformOperation.none;
      _lockedAxis = _TransformAxis.none;
      _transformStartMouse = null;
      _constraintAxis = null;
      _constraintPlaneNormal = null;
    });

    _runRender(_viewportSize ?? Size.zero, widget.tree);
  }

  void _pushCommand(_UndoCommand cmd) {
    if (_undoStack.length >= 200) {
      _undoStack.removeAt(0);
    }
    _undoStack.add(cmd);
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    final cmd = _undoStack.removeLast();
    cmd.undo();
    _redoStack.add(cmd);
    _runRender(_viewportSize ?? Size.zero, widget.tree);
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    final cmd = _redoStack.removeLast();
    cmd.redo();
    _undoStack.add(cmd);
    _runRender(_viewportSize ?? Size.zero, widget.tree);
  }

  void _reapplyTransform() {
    if (_currentOperation == _TransformOperation.none ||
        _transformStartMouse == null ||
        _currentMousePos == null ||
        _startGizmoHit == null) {
      return;
    }

    final targetNode =
        widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
            as TransformNode;

    // --- Dynamic Frame Reconstruction (RTR Ch3) ---
    // 1. Get Current Rotation (Local)
    final currentRot =
        targetNode.inputs.firstWhere((s) => s.id == 'in_rotation').value
            as Quaternion;

    // 2. Build World Basis Vectors
    Vector3 right = Vector3(1, 0, 0);
    Vector3 up = Vector3(0, 1, 0);
    Vector3 forward = Vector3(0, 0, 1);

    if (_orientation == _TransformOrientation.local) {
      right = currentRot.rotated(Vector3(1, 0, 0));
      up = currentRot.rotated(Vector3(0, 1, 0));
      forward = currentRot.rotated(Vector3(0, 0, 1));
    }

    // 3. Determine Dynamic Constraint (Every Frame)
    Vector3? constraintAxis;
    Vector3? constraintNormal;

    switch (_activeHandle) {
      // Translate Axis
      case _GizmoHandle.translateX:
        constraintAxis = right;
        break;
      case _GizmoHandle.translateY:
        constraintAxis = up;
        break;
      case _GizmoHandle.translateZ:
        constraintAxis = forward;
        break;
      // Translate Plane (Constraint Normal is the Missing Axis)
      case _GizmoHandle.translatePlaneXY:
        constraintNormal = forward;
        break; // Z
      case _GizmoHandle.translatePlaneXZ:
        constraintNormal = up;
        break; // Y
      case _GizmoHandle.translatePlaneYZ:
        constraintNormal = right;
        break; // X

      // Rotate Rings (Axis of Rotation)
      case _GizmoHandle.rotateX:
        constraintNormal = right;
        break; // Plane normal IS axis
      case _GizmoHandle.rotateY:
        constraintNormal = up;
        break;
      case _GizmoHandle.rotateZ:
        constraintNormal = forward;
        break;

      // Scale Axis
      case _GizmoHandle.scaleAxisX:
        constraintAxis = right;
        break;
      case _GizmoHandle.scaleAxisY:
        constraintAxis = up;
        break;
      case _GizmoHandle.scaleAxisZ:
        constraintAxis = forward;
        break;
      // Scale Planes
      case _GizmoHandle.scalePlaneXY:
        constraintNormal = forward;
        break;
      case _GizmoHandle.scalePlaneXZ:
        constraintNormal = up;
        break;
      case _GizmoHandle.scalePlaneYZ:
        constraintNormal = right;
        break;

      default:
        break;
    }

    // 4. Raycast against Dynamic Constraint (RTR Ch3)
    final (rayOrigin, rayDir) = _getMouseRay(_currentMousePos!);
    final origin = _transformStartTranslation;

    // Helper closure for intersection (captures variables)
    Vector3? intersectDynamic(Vector3 rO, Vector3 rD) {
      if (constraintNormal != null) {
        return _intersectRayPlane(rO, rD, origin, constraintNormal);
      } else if (constraintAxis != null) {
        // Project Ray onto Line (Axis)
        // Plane defined by Axis and ViewVector
        final viewDir = (_cameraTarget - _cameraPosition).normalized();
        Vector3 planeN = constraintAxis.cross(constraintAxis.cross(viewDir));
        if (planeN.length2 < 0.001) planeN = viewDir;
        planeN.normalize();

        final hit = _intersectRayPlane(rO, rD, origin, planeN);
        if (hit != null) {
          // Project plane hit onto the Axis line
          final toPoint = hit - origin;
          final proj = toPoint.dot(constraintAxis);
          return origin + constraintAxis * proj;
        }
      }
      // Fallback relative to view
      final viewDir = (_cameraTarget - _cameraPosition).normalized();
      return _intersectRayPlane(rO, rD, origin, viewDir);
    }

    final currentHit = intersectDynamic(rayOrigin, rayDir);
    if (currentHit == null) return;

    // 5. Re-project Start Mouse onto Dynamic Constraint (Zero Drift)
    // We CANNOT use _startGizmoHit because the frame might have rotated.
    // We must find where the start mouse *would* hit the *current* constraint.
    final (startRayO, startRayD) = _getMouseRay(_transformStartMouse!);
    final dynamicStartHit = intersectDynamic(startRayO, startRayD);

    if (dynamicStartHit == null) return;

    // 6. Apply Deltas
    if (_currentOperation == _TransformOperation.translate) {
      // Delta = Current - DynamicStart
      Vector3 delta = currentHit - dynamicStartHit;

      // Snap Delta
      if (_isSnapEnabled) {
        const step = 1.0;
        if (constraintAxis != null) {
          double dist = delta.dot(constraintAxis);
          dist = (dist / step).round() * step;
          delta = constraintAxis * dist;
        } else {
          delta.x = (delta.x / step).round() * step;
          delta.y = (delta.y / step).round() * step;
          delta.z = (delta.z / step).round() * step;
        }
      }

      final newPos = _transformStartTranslation + delta;

      targetNode.inputs.firstWhere((s) => s.id == 'in_translation').value =
          newPos;
    } else if (_currentOperation == _TransformOperation.rotate) {
      // Angle between DynamicStart and Current relative to Origin

      Vector3 vStart = (dynamicStartHit - origin).normalized();
      Vector3 vCurr = (currentHit - origin).normalized();
      Vector3 axis = constraintNormal ?? Vector3(0, 1, 0);

      double angle = atan2(vStart.cross(vCurr).dot(axis), vStart.dot(vCurr));

      if (_isSnapEnabled &&
          (_snapMode == _SnapMode.increment || _snapMode == _SnapMode.grid)) {
        const snapAngle = 5.0 * pi / 180.0;
        angle = (angle / snapAngle).round() * snapAngle;
      }

      final dynamicDelta = Quaternion.axisAngle(axis, angle);
      final newQuat = dynamicDelta * _transformStartRotation;

      targetNode.inputs.firstWhere((s) => s.id == 'in_rotation').value =
          newQuat;
    } else if (_currentOperation == _TransformOperation.scale) {
      // Scale Delta
      double distStart = (dynamicStartHit - origin).length;
      double distCurr = (currentHit - origin).length;

      if (distStart < 0.001) distStart = 0.001;

      Vector3 checkVec = (constraintAxis != null)
          ? constraintAxis
          : (dynamicStartHit - origin).normalized();

      if ((dynamicStartHit - origin).dot(checkVec) < 0) distStart = -distStart;
      if ((currentHit - origin).dot(checkVec) < 0) distCurr = -distCurr;

      double scaleFactor = distCurr / distStart;

      if (_isSnapEnabled) {
        scaleFactor = (scaleFactor * 10).round() / 10.0;
      }

      final startScale = _transformStartScale;
      Vector3 newScale = startScale.clone();

      if (_activeHandle == _GizmoHandle.scaleAxisX) {
        newScale.x *= scaleFactor;
      } else if (_activeHandle == _GizmoHandle.scaleAxisY) {
        newScale.y *= scaleFactor;
      } else if (_activeHandle == _GizmoHandle.scaleAxisZ) {
        newScale.z *= scaleFactor;
      } else if (_activeHandle == _GizmoHandle.scalePlaneXY) {
        newScale.x *= scaleFactor;
        newScale.y *= scaleFactor;
      } else if (_activeHandle == _GizmoHandle.scalePlaneXZ) {
        newScale.x *= scaleFactor;
        newScale.z *= scaleFactor;
      } else if (_activeHandle == _GizmoHandle.scalePlaneYZ) {
        newScale.y *= scaleFactor;
        newScale.z *= scaleFactor;
      }

      targetNode.inputs.firstWhere((s) => s.id == 'in_scale').value = newScale;
    }

    // Force Render Update
    _runRender(_viewportSize ?? Size.zero, widget.tree);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_currentOperation != _TransformOperation.none) {
      setState(() {
        _currentMousePos = event.localPosition;
        _reapplyTransform();
      });
      return;
    }

    final dx = event.delta.dx;
    final dy = event.delta.dy;
    _lastMousePos = event.localPosition;

    if (_isGizmoDragging) return;

    if (_isBoxSelecting && _boxSelectStart != null) {
      setState(() {
        _selectionBox = Rect.fromPoints(_boxSelectStart!, event.localPosition);
      });
      return;
    }

    if (_isOrbiting) {
      setState(() {
        _orbitPhi -= dx * 0.01;
        _orbitTheta -= dy * 0.01;
        _updateCamera();
      });
    } else if (_isPanning) {
      setState(() {
        final sensitivity = _orbitRadius * 0.002;
        // Calculate camera basis
        final camDir =
            (Vector3(0, 0, 0) -
                    Vector3(
                      _orbitRadius * sin(_orbitTheta) * sin(_orbitPhi),
                      _orbitRadius * cos(_orbitTheta),
                      _orbitRadius * sin(_orbitTheta) * cos(_orbitPhi),
                    ))
                .normalized();

        final worldUp = Vector3(0, 1, 0);
        // Fix: Use correct Right-Handed cross product (ViewDir x WorldUp = Right)
        final camRight = camDir.cross(worldUp).normalized();
        final camUp = camRight.cross(camDir).normalized();

        // Pan Logic (Hand Tool Style):
        // Drag Right (+dx) -> Camera Left (-Right) -> Scene Right
        // Drag Up (-dy) -> Camera Down (-Up) -> Scene Up

        _panOffset -= camRight * dx * sensitivity;
        _panOffset += camUp * dy * sensitivity;

        _updateCamera();
        // Sync Target for proper Panning (Moves Pivot)
        _cameraTarget = _panOffset; // Or keep separate?
        // If we want to rotate around the NEW center:
        // _cameraTarget = _panOffset;
        // In _updateCamera, we set _cameraTarget = _panOffset.
        // So just calling _updateCamera() updates position using _panOffset.
        // And sets target to _panOffset.
        // So we are orbiting around the panned location.
      });
    } else if (_isZooming) {
      setState(() {
        _orbitRadius += dy * 0.05;
        _orbitRadius = _orbitRadius.clamp(0.1, 100.0);
        _updateCamera();
      });
    }
  }

  _GizmoHandle _hitTestGizmo(Offset mousePos) {
    if (_viewportSize == null) return _GizmoHandle.none;
    // Hit testing now supports all modes

    // 1. Build MVP Matrix
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);
    final Matrix4 projMatrix;
    final size = _viewportSize;

    if (size == null) {
      // Just populate a default if not ready
      projMatrix = Matrix4.identity();
    } else if (_isOrthographic) {
      final distance = (_cameraPosition - _cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    final mvp = projMatrix * viewMatrix;

    Offset? toScreen(Vector3 v) {
      if (size == null) return null;
      final p = Vector4(v.x, v.y, v.z, 1.0);
      mvp.transform(p);
      if (p.w <= 0) {
        return null;
      }
      final ndcX = p.x / p.w;
      final ndcY = p.y / p.w;
      return Offset(
        (ndcX + 1) * 0.5 * size.width,
        (1 - ndcY) * 0.5 * size.height,
      );
    }

    // 2. Gizmo Properties
    // 2. Gizmo Properties
    Vector3 currentPos = Vector3.zero();
    Quaternion currentRot = Quaternion.identity();
    try {
      final transformNode =
          widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
              as TransformNode;
      currentPos =
          (transformNode.inputs
                  .firstWhere((s) => s.id == 'in_translation')
                  .value
              as Vector3);
      currentRot =
          (transformNode.inputs.firstWhere((s) => s.id == 'in_rotation').value
              as Quaternion);
    } catch (_) {
      currentPos = _transformStartTranslation;
      // Keep identity rotation
    }

    // Calculate Rotated Axes based on Orientation
    Vector3 axisX = Vector3(1, 0, 0);
    Vector3 axisY = Vector3(0, 1, 0);
    Vector3 axisZ = Vector3(0, 0, 1);

    if (_orientation == _TransformOrientation.local) {
      axisX = currentRot.rotated(Vector3(1, 0, 0));
      axisY = currentRot.rotated(Vector3(0, 1, 0));
      axisZ = currentRot.rotated(Vector3(0, 0, 1));
    }

    final distToCamera = (currentPos - _cameraPosition).length;
    // Base Gizmo Scale (Matches Paint)
    final baseScale = _isOrthographic ? 1.0 : distToCamera * 0.12;

    // Sub-Scales for different gizmo parts (Matching Paint calls)
    final scaleGizmoScale = baseScale * 0.6; // Paint: gizmoScale * 0.6
    final translateGizmoScale = baseScale * 1.0; // Paint: gizmoScale
    final rotateGizmoScale = baseScale * 1.2; // Paint: gizmoScale * 1.2

    // 3. Define Hit Zones (Screen Space)
    final originScreen = toScreen(currentPos);

    // 1. Check Scale Handles (Inner Squares - Precision First)
    // Uses scaleGizmoScale
    final scaleOneOffset = 0.0;
    final scaleOneSize = scaleGizmoScale * 0.7;

    // Scale XY Plane (Norm Z)
    {
      final originXY =
          axisX * scaleOneOffset + axisY * scaleOneOffset + currentPos;
      if (_checkPlaneHit(
        mousePos,
        toScreen,
        originXY,
        axisX,
        axisY,
        scaleOneSize,
      )) {
        _activeGizmoMode = _TransformOperation.scale;
        return _GizmoHandle.scalePlaneXY;
      }
    }
    // Scale XZ Plane (Norm Y)
    {
      final originXZ =
          axisX * scaleOneOffset + axisZ * scaleOneOffset + currentPos;
      if (_checkPlaneHit(
        mousePos,
        toScreen,
        originXZ,
        axisX,
        axisZ,
        scaleOneSize,
      )) {
        _activeGizmoMode = _TransformOperation.scale;
        return _GizmoHandle.scalePlaneXZ;
      }
    }
    // Scale YZ Plane (Norm X)
    {
      final originYZ =
          axisY * scaleOneOffset + axisZ * scaleOneOffset + currentPos;
      if (_checkPlaneHit(
        mousePos,
        toScreen,
        originYZ,
        axisY,
        axisZ,
        scaleOneSize,
      )) {
        _activeGizmoMode = _TransformOperation.scale;
        return _GizmoHandle.scalePlaneYZ;
      }
    }

    // 2. Check Translate Handles (Outer Squares)
    // Uses translateGizmoScale
    final transPlaneOffset = translateGizmoScale * 0.8;
    final transPlaneSize = translateGizmoScale * 0.4;

    // Translate XY Plane (Blue)
    if (_checkPlaneHit(
      mousePos,
      toScreen,
      currentPos + axisX * transPlaneOffset + axisY * transPlaneOffset,
      axisX,
      axisY,
      transPlaneSize,
    )) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translatePlaneXY;
    }
    // Translate XZ Plane (Green)
    if (_checkPlaneHit(
      mousePos,
      toScreen,
      currentPos + axisX * transPlaneOffset + axisZ * transPlaneOffset,
      axisX,
      axisZ,
      transPlaneSize,
    )) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translatePlaneXZ;
    }
    // Translate YZ Plane (Red)
    if (_checkPlaneHit(
      mousePos,
      toScreen,
      currentPos + axisY * transPlaneOffset + axisZ * transPlaneOffset,
      axisY,
      axisZ,
      transPlaneSize,
    )) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translatePlaneYZ;
    }

    // 4. Check Translate Arrows (Axis End at 2.5) - PRIORITIZED over Cube
    // Uses translateGizmoScale
    final transAxisLen = translateGizmoScale * 2.5;
    const lineThreshold = 12.0;

    // Line segments (Shafts)
    // We check TWO segments to avoid the Scale Cube dead zone.
    // Scale Cube Center: 1.2 * base. Size: 0.27 * base.
    // Cube extends approx 1.065 to 1.335.

    // Segment 1: Origin to 0.9 (Pre-Cube)
    final shaft1Len = translateGizmoScale * 0.9;

    // Segment 2: 1.5 to 2.2 (Post-Cube, Pre-Cone)
    // Start after cube (~1.35). End before cone (~2.2).
    final shaft2Start = translateGizmoScale * 1.5;
    final shaft2End = translateGizmoScale * 2.2;

    bool checkShaft(Vector3 axis) {
      if (originScreen == null) return false;

      // Segment 1
      final pEnd1 = toScreen(currentPos + axis * shaft1Len);
      if (pEnd1 != null &&
          _distToSegment(mousePos, originScreen, pEnd1) < lineThreshold) {
        return true;
      }
      // Segment 2
      final pStart2 = toScreen(currentPos + axis * shaft2Start);
      final pEnd2 = toScreen(currentPos + axis * shaft2End);
      if (pStart2 != null &&
          pEnd2 != null &&
          _distToSegment(mousePos, pStart2, pEnd2) < lineThreshold) {
        return true;
      }
      return false;
    }

    final transTipX = toScreen(currentPos + axisX * transAxisLen);
    final transTipY = toScreen(currentPos + axisY * transAxisLen);
    final transTipZ = toScreen(currentPos + axisZ * transAxisLen);

    // Cone Detection (Sphere at tip)
    final coneThreshold = (translateGizmoScale * 0.3 * 100).clamp(15.0, 30.0);
    if (transTipX != null && (transTipX - mousePos).distance < coneThreshold) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateX;
    }
    if (transTipY != null && (transTipY - mousePos).distance < coneThreshold) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateY;
    }
    if (transTipZ != null && (transTipZ - mousePos).distance < coneThreshold) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateZ;
    }

    // Shaft Detection (Dual Segment)
    if (checkShaft(axisX)) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateX;
    }
    if (checkShaft(axisY)) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateY;
    }
    if (checkShaft(axisZ)) {
      _activeGizmoMode = _TransformOperation.translate;
      return _GizmoHandle.translateZ;
    }

    // 5. Check Scale Cubes (Axis Tips at 2.0) - Checked LAST
    // Uses scaleGizmoScale
    final scaleAxisLen = scaleGizmoScale * 2.0;
    final cubeSize = scaleGizmoScale * 0.45;

    // X Axis Cube
    if (_isPointInCubeProjection(
      mousePos,
      toScreen,
      currentPos + axisX * scaleAxisLen,
      cubeSize,
    )) {
      _activeGizmoMode = _TransformOperation.scale;
      return _GizmoHandle.scaleAxisX;
    }

    // Y Axis Cube
    if (_isPointInCubeProjection(
      mousePos,
      toScreen,
      currentPos + axisY * scaleAxisLen,
      cubeSize,
    )) {
      _activeGizmoMode = _TransformOperation.scale;
      return _GizmoHandle.scaleAxisY;
    }

    // Z Axis Cube
    if (_isPointInCubeProjection(
      mousePos,
      toScreen,
      currentPos + axisZ * scaleAxisLen,
      cubeSize,
    )) {
      _activeGizmoMode = _TransformOperation.scale;
      return _GizmoHandle.scaleAxisZ;
    }

    // 3. Check Rotate Rings (Outermost)
    // Uses rotateGizmoScale
    final rotateRadius = rotateGizmoScale;
    final rotateHandle = _hitTestRotate(
      mousePos,
      toScreen,
      currentPos,
      rotateRadius,
      currentRot,
    );
    if (rotateHandle != _GizmoHandle.none) {
      _activeGizmoMode = _TransformOperation.rotate;
      return rotateHandle;
    }
    return _GizmoHandle.none;
  }

  // Helper to check if mouse is inside the 2D footprint of the 3D cube
  // Helper to check if mouse is inside the 2D footprint of the 3D cube
  // Updated to use Exact Quad Checks logic matching _drawCube3D
  bool _isPointInCubeProjection(
    Offset mouse,
    Offset? Function(Vector3) toScreen,
    Vector3 center,
    double size,
  ) {
    // STRICT MATCH: No padding. exact size.
    final half = size * 0.5;
    // Use World Axis (Standard Basis) because visuals are axis-aligned!
    final corners = <Vector3>[
      center + Vector3(-half, -half, -half), // 0
      center + Vector3(half, -half, -half), // 1
      center + Vector3(half, half, -half), // 2
      center + Vector3(-half, half, -half), // 3
      center + Vector3(-half, -half, half), // 4
      center + Vector3(half, -half, half), // 5
      center + Vector3(half, half, half), // 6
      center + Vector3(-half, half, half), // 7
    ];

    final sp = <Offset?>[];
    for (final c in corners) {
      sp.add(toScreen(c));
    }

    if (sp.any((p) => p == null)) return false; // Clipping

    bool checkQuad(int i0, int i1, int i2, int i3) {
      final path = Path()
        ..moveTo(sp[i0]!.dx, sp[i0]!.dy)
        ..lineTo(sp[i1]!.dx, sp[i1]!.dy)
        ..lineTo(sp[i2]!.dx, sp[i2]!.dy)
        ..lineTo(sp[i3]!.dx, sp[i3]!.dy)
        ..close();
      return path.contains(mouse);
    }

    // Check ALL 6 Faces (Indices match _drawCube3D)
    // Front: 4-5-6-7
    if (checkQuad(4, 5, 6, 7)) {
      return true;
    }
    // Back: 3-2-1-0
    if (checkQuad(3, 2, 1, 0)) {
      return true;
    }
    // Top: 7-6-2-3
    if (checkQuad(7, 6, 2, 3)) {
      return true;
    }
    // Bottom: 0-1-5-4
    if (checkQuad(0, 1, 5, 4)) {
      return true;
    }
    // Right: 5-6-2-1
    if (checkQuad(5, 6, 2, 1)) {
      return true;
    }
    // Left: 4-7-3-0
    if (checkQuad(4, 7, 3, 0)) {
      return true;
    }

    return false;
  }

  _GizmoHandle _hitTestRotate(
    Offset mouse,
    Offset? Function(Vector3) toScreen,
    Vector3 center,
    double scale,
    Quaternion rotation,
  ) {
    final radius = scale; // 3D radius matches drawing
    const threshold = 12.0;

    // Check rings using segments (same logic as drawing)

    // X axis ring (YZ plane)
    if (_distToRing(mouse, toScreen, center, Vector3(1, 0, 0), radius) <
        threshold) {
      return _GizmoHandle.rotateX;
    }

    // Y axis ring (XZ plane)
    if (_distToRing(mouse, toScreen, center, Vector3(0, 1, 0), radius) <
        threshold) {
      return _GizmoHandle.rotateY;
    }

    // Z axis ring (XY plane)
    if (_distToRing(mouse, toScreen, center, Vector3(0, 0, 1), radius) <
        threshold) {
      return _GizmoHandle.rotateZ;
    }

    return _GizmoHandle.none;
  }

  double _distToRing(
    Offset mouse,
    Offset? Function(Vector3) toScreen,
    Vector3 center,
    Vector3 normal,
    double radius,
  ) {
    // Discretize ring and find min distance to segments
    final segments = 32; // Lower res for hit test is fine
    Vector3 tangent;
    if (normal.y.abs() < 0.99) {
      tangent = normal.cross(Vector3(0, 1, 0)).normalized();
    } else {
      tangent = normal.cross(Vector3(1, 0, 0)).normalized();
    }
    final biTangent = normal.cross(tangent).normalized();

    var minDist = double.infinity;

    Offset? prevPoint;
    // Generate first point
    {
      final p =
          center + (tangent * 1.0 + biTangent * 0.0) * radius; // cos(0), sin(0)
      prevPoint = toScreen(p);
    }

    for (int i = 1; i <= segments; i++) {
      final theta = (i / segments) * 2 * pi;
      final x = cos(theta);
      final y = sin(theta);
      final p = center + (tangent * x + biTangent * y) * radius;
      final currPoint = toScreen(p);

      if (prevPoint != null && currPoint != null) {
        final d = _distToSegment(mouse, prevPoint, currPoint);
        if (d < minDist) minDist = d;
      }
      prevPoint = currPoint;
    }

    return minDist;
  }

  bool _checkPlaneHit(
    Offset mouse,
    Offset? Function(Vector3) toScreen,
    Vector3 origin,
    Vector3 axisA,
    Vector3 axisB,
    double size,
  ) {
    final p0 = toScreen(origin);
    final p1 = toScreen(origin + axisA * size);
    final p2 = toScreen(origin + axisA * size + axisB * size);
    final p3 = toScreen(origin + axisB * size);

    if (p0 == null || p1 == null || p2 == null || p3 == null) return false;

    return _isPointInTriangle(mouse, p0, p1, p2) ||
        _isPointInTriangle(mouse, p0, p2, p3);
  }

  double _distToSegment(Offset p, Offset a, Offset b) {
    final pa = p - a;
    final ba = b - a;
    final dom = ba.dx * ba.dx + ba.dy * ba.dy;
    if (dom == 0) return pa.distance;
    final h = (pa.dx * ba.dx + pa.dy * ba.dy) / dom;
    final t = h.clamp(0.0, 1.0);
    return (pa - ba * t).distance;
  }

  bool _isPointInTriangle(Offset p, Offset p0, Offset p1, Offset p2) {
    final s =
        p0.dy * p2.dx -
        p0.dx * p2.dy +
        (p2.dy - p0.dy) * p.dx +
        (p0.dx - p2.dx) * p.dy;
    final t =
        p0.dx * p1.dy -
        p0.dy * p1.dx +
        (p0.dy - p1.dy) * p.dx +
        (p1.dx - p0.dx) * p.dy;

    if ((s < 0) != (t < 0)) return false;

    final A =
        -p1.dy * p2.dx +
        p0.dy * (p2.dx - p1.dx) +
        p0.dx * (p1.dy - p2.dy) +
        p1.dx * p2.dy;

    return A < 0 ? (s <= 0 && s + t >= A) : (s >= 0 && s + t <= A);
  }

  void _handlePointerHover(PointerHoverEvent event) {
    _lastMousePos = event.localPosition;

    // Hit Test Gizmo
    final hit = _hitTestGizmo(event.localPosition);
    if (hit != _hoveredHandle) {
      if (mounted) {
        setState(() {
          _hoveredHandle = hit;
          _isGizmoHovered = hit != _GizmoHandle.none;
        });
      }
    }

    // If we are in a modal transform (G/R/S), hover events should drive it too!
    if (_currentOperation != _TransformOperation.none) {
      setState(() {
        _currentMousePos = event.localPosition;
        _reapplyTransform();
      });
    }

    // Update World Mouse Position
    _updateWorldMousePos(event.localPosition);
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    // Trackpad two-finger scroll -> Orbit
    if (event is PointerScrollEvent) {
      setState(() {
        // Two-finger scroll orbits the camera (like trackpad gesture)
        const scrollSensitivity = 0.01;
        _orbitPhi -= event.scrollDelta.dx * scrollSensitivity;
        _orbitTheta -= event.scrollDelta.dy * scrollSensitivity;
        _orbitTheta = _orbitTheta.clamp(0.01, pi - 0.01);
        _updateCamera();
      });
    }
    // Trackpad pinch -> Zoom (PointerScaleEvent on some platforms)
    if (event is PointerScaleEvent) {
      setState(() {
        _orbitRadius /= event.scale;
        _orbitRadius = _orbitRadius.clamp(0.1, 100.0);
        _updateCamera();
      });
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.touch) return;
    _viewportFocus.requestFocus();
    _lastMousePos = event.localPosition;

    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    final isAltPressed =
        keys.contains(LogicalKeyboardKey.altLeft) ||
        keys.contains(LogicalKeyboardKey.altRight);
    final isShiftPressed =
        keys.contains(LogicalKeyboardKey.shiftLeft) ||
        keys.contains(LogicalKeyboardKey.shiftRight);
    final isCtrlPressed =
        keys.contains(LogicalKeyboardKey.controlLeft) ||
        keys.contains(LogicalKeyboardKey.controlRight);

    // Reset all modes
    _isOrbiting = false;
    _isPanning = false;
    _isZooming = false;

    // RMB: Selection
    if (event.buttons == kSecondaryMouseButton) {
      final sel = context.read<SelectionManager>();
      if (sel.interactionMode == InteractionMode.object) {
        _handleObjectClick(event.localPosition);
      } else {
        _handleElementClick(
          event.localPosition,
          isShiftPressed: isShiftPressed,
        );
      }
      return;
    }

    // 0. Navigation Priority: Shift+LMB = Pan
    if (isShiftPressed) {
      _isPanning = true;
      return;
    }

    // 1. Gizmo Interaction
    if (event.buttons == kPrimaryMouseButton) {
      // Check Gizmo drag FIRST
      if (_hoveredHandle != _GizmoHandle.none) {
        // Start Transform based on active mode (set by _hitTestGizmo)
        _isGizmoDragging = true;
        _startTransform(_activeGizmoMode);

        setState(() {
          switch (_hoveredHandle) {
            case _GizmoHandle.translateX:
            case _GizmoHandle.scaleAxisX:
            case _GizmoHandle.rotateX:
              _lockedAxis = _TransformAxis.x;
              _constraintAxis = Vector3(1, 0, 0); // Explicit constraint
              break;
            case _GizmoHandle.translateY:
            case _GizmoHandle.scaleAxisY:
            case _GizmoHandle.rotateY:
              _lockedAxis = _TransformAxis.y;
              _constraintAxis = Vector3(0, 1, 0);
              break;
            case _GizmoHandle.translateZ:
            case _GizmoHandle.scaleAxisZ:
            case _GizmoHandle.rotateZ:
              _lockedAxis = _TransformAxis.z;
              _constraintAxis = Vector3(0, 0, 1);
              break;
            case _GizmoHandle.translatePlaneXY:
            case _GizmoHandle.scalePlaneXY:
              _lockedAxis = _TransformAxis.z; // Perpendicular axis
              _constraintPlaneNormal = Vector3(0, 0, 1);
              break;
            case _GizmoHandle.translatePlaneXZ:
            case _GizmoHandle.scalePlaneXZ:
              _lockedAxis = _TransformAxis.y;
              _constraintPlaneNormal = Vector3(0, 1, 0);
              break;
            case _GizmoHandle.translatePlaneYZ:
            case _GizmoHandle.scalePlaneYZ:
              _lockedAxis = _TransformAxis.x;
              _constraintPlaneNormal = Vector3(1, 0, 0);
              break;
            default:
              break;
          }
        });
        return;
      }

      // LMB confirms active transform (like Blender)
      if (_currentOperation != _TransformOperation.none) {
        _confirmTransform();
        return;
      }

      if (isShiftPressed) {
        _isPanning = true;
      } else if (isCtrlPressed) {
        _isBoxSelecting = true;
        _boxSelectStart = event.localPosition;
        _selectionBox = Rect.fromPoints(
          event.localPosition,
          event.localPosition,
        );
      } else if (isAltPressed) {
        _isOrbiting = true; // Alt+LMB orbits (like Maya/other 3D apps)
      } else {
        _isOrbiting = true; // Default drag rotates
      }
    }
  }

  /// Handle click for object selection using ray-AABB intersection.
  void _handleObjectClick(Offset screenPos) {
    if (_viewportSize == null) return;

    if (_viewportSize == null || _meshes.isEmpty) return;
    final _mesh = _meshes.first;
    final size = _viewportSize!;

    // Create view and projection matrices
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);

    final Matrix4 projMatrix;
    if (_isOrthographic) {
      final distance = (_cameraPosition - _cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    // Convert screen position to world ray
    final (rayOrigin, rayDirection) = RayUtils.screenToWorldRay(
      screenX: screenPos.dx,
      screenY: screenPos.dy,
      screenWidth: size.width,
      screenHeight: size.height,
      viewMatrix: viewMatrix,
      projMatrix: projMatrix,
    );

    // Get Transform Node for Model Matrix
    TransformNode? transformNode;
    try {
      transformNode =
          widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
              as TransformNode?;
    } catch (_) {}

    Vector3 t = Vector3.zero();
    Quaternion r = Quaternion.identity();
    Vector3 s = Vector3(1, 1, 1);

    if (transformNode != null) {
      t =
          (transformNode.inputs
                  .firstWhere((s) => s.id == 'in_translation')
                  .value
              as Vector3);
      r =
          (transformNode.inputs.firstWhere((s) => s.id == 'in_rotation').value
              as Quaternion);
      s =
          (transformNode.inputs.firstWhere((s) => s.id == 'in_scale').value
              as Vector3);
    }

    // Compute Model Matrix
    Matrix4 modelMatrix = Matrix4.identity();
    if (transformNode != null &&
        transformNode.runtimeWorldMatrix != Matrix4.identity()) {
      modelMatrix = transformNode.runtimeWorldMatrix;
    } else {
      // Fallback to local inputs if runtime matrix not set (e.g. initial load)
      final T = Matrix4.translation(t);
      final R = Matrix4.identity()..setRotation(r.asRotationMatrix());
      final S = Matrix4.diagonal3(s);
      modelMatrix = T * R * S;
    }

    final invModelMatrix = Matrix4.copy(modelMatrix)..invert();

    // Transform Ray to Model Space
    final rayOriginModel = invModelMatrix.transform3(rayOrigin);
    // Direction vector needs transform without translation
    // (Mat3 of Inverse) * Dir
    final rayDirModel = invModelMatrix
        .getRotation()
        .transformed(rayDirection)
        .normalized();

    // Compute mesh bounding box (Local Space)
    // Cube is roughly 2x2x2 centered at origin typically, or 1x1x1?
    // Let's assume typical unit cube is -1 to 1 (size 2) or -0.5 to 0.5 (size 1)
    // Code below used 1.5, implies -1.5 to 1.5? cube is likely size 2 (-1 to 1).
    const meshSize = 2.0;
    final boxMin = Vector3(-meshSize / 2, -meshSize / 2, -meshSize / 2);
    final boxMax = Vector3(meshSize / 2, meshSize / 2, meshSize / 2);

    // Test ray-AABB intersection in Model Space
    final hit = RayUtils.rayAABBIntersection(
      rayOrigin: rayOriginModel,
      rayDirection: rayDirModel,
      boxMin: boxMin,
      boxMax: boxMax,
    );

    setState(() {
      if (hit) {
        // Clicked on object - toggle selection
        _isObjectSelected = !_isObjectSelected;
      } else {
        // Clicked on empty space - deselect
        _isObjectSelected = false;
      }
    });
  }

  void _updateWorldMousePos(Offset screenPos) {
    if (_viewportSize == null) return;
    final size = _viewportSize!;

    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);

    final Matrix4 projMatrix;
    if (_isOrthographic) {
      final distance = (_cameraPosition - _cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    final (rayOrigin, rayDirection) = RayUtils.screenToWorldRay(
      screenX: screenPos.dx,
      screenY: screenPos.dy,
      screenWidth: size.width,
      screenHeight: size.height,
      viewMatrix: viewMatrix,
      projMatrix: projMatrix,
    );

    final intersection = RayUtils.rayXZPlaneIntersection(
      rayOrigin: rayOrigin,
      rayDirection: rayDirection,
      planeY: 0.0,
    );

    if (intersection != null) {
      setState(() {
        _currentWorldMousePos = intersection;
      });
    }
  }

  /// Handle click for element selection (Vertex, Edge, Face)
  void _handleElementClick(Offset screenPos, {bool isShiftPressed = false}) {
    if (_viewportSize == null || _meshes.isEmpty) return;
    final _mesh = _meshes.first;
    final size = _viewportSize!;

    // 1. Ray Casting Setup
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);

    final Matrix4 projMatrix;
    if (_isOrthographic) {
      final distance = (_cameraPosition - _cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    final (rayOrigin, rayDirection) = RayUtils.screenToWorldRay(
      screenX: screenPos.dx,
      screenY: screenPos.dy,
      screenWidth: size.width,
      screenHeight: size.height,
      viewMatrix: viewMatrix,
      projMatrix: projMatrix,
    );

    // 2. Transform Ray to Model Space
    TransformNode? transformNode;
    try {
      transformNode =
          widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
              as TransformNode?;
    } catch (_) {}

    Matrix4 modelMatrix = Matrix4.identity();
    if (transformNode != null &&
        transformNode.runtimeWorldMatrix != Matrix4.identity()) {
      modelMatrix = transformNode.runtimeWorldMatrix;
    } else if (transformNode != null) {
      final t =
          (transformNode.inputs
                  .firstWhere((s) => s.id == 'in_translation')
                  .value
              as Vector3);
      final r =
          (transformNode.inputs.firstWhere((s) => s.id == 'in_rotation').value
              as Quaternion);
      final s =
          (transformNode.inputs.firstWhere((s) => s.id == 'in_scale').value
              as Vector3);

      final T = Matrix4.translation(t);
      final R = Matrix4.identity()..setRotation(r.asRotationMatrix());
      final S = Matrix4.diagonal3(s);
      modelMatrix = T * R * S;
    }

    final invModelMatrix = Matrix4.copy(modelMatrix)..invert();
    final rayOriginModel = invModelMatrix.transform3(rayOrigin);
    final rayDirModel = invModelMatrix
        .getRotation()
        .transformed(rayDirection)
        .normalized();

    // 3. Selection Logic
    final sel = context.read<SelectionManager>();
    int? hitIndex;
    double minDesc = double.infinity;

    if (sel.elementMode == ElementSelectionMode.vertex) {
      const radius = 0.25;
      for (int i = 0; i < _mesh!.vertexCount; i++) {
        final v = _mesh!.getVertex(i);
        final t = RayUtils.raySphereIntersection(
          rayOrigin: rayOriginModel,
          rayDirection: rayDirModel,
          sphereCenter: v,
          sphereRadius: radius,
        );
        if (t != null && t > 0 && t < minDesc) {
          minDesc = t;
          hitIndex = i;
        }
      }
    } else if (sel.elementMode == ElementSelectionMode.edge) {
      const threshold = 0.2;
      for (int i = 0; i < _mesh!.edges.length; i++) {
        final edge = _mesh!.edges[i];
        final v0 = _mesh!.getVertex(edge.$1);
        final v1 = _mesh!.getVertex(edge.$2);

        final (dist, t) = RayUtils.distRaySegment(
          rayOrigin: rayOriginModel,
          rayDirection: rayDirModel,
          p0: v0,
          p1: v1,
        );

        if (dist < threshold && t < minDesc && t > 0) {
          minDesc = t;
          hitIndex = i;
        }
      }
    } else if (sel.elementMode == ElementSelectionMode.face) {
      final indices = _mesh!.indices;
      for (int i = 0; i < indices.length; i += 3) {
        final i0 = indices[i];
        final i1 = indices[i + 1];
        final i2 = indices[i + 2];
        final v0 = _mesh!.getVertex(i0);
        final v1 = _mesh!.getVertex(i1);
        final v2 = _mesh!.getVertex(i2);

        final t = RayUtils.rayTriangleIntersection(
          rayOrigin: rayOriginModel,
          rayDirection: rayDirModel,
          v0: v0,
          v1: v1,
          v2: v2,
          culling: false,
        );

        if (t != null && t < minDesc) {
          minDesc = t;
          hitIndex = i ~/ 3; // Face index
        }
      }
    }

    // Apply Selection
    if (hitIndex != null) {
      // We don't need setState here because SelectionManager notifies listeners
      // and we have context.watch in build.
      if (!isShiftPressed) {
        sel.clearElements();
        sel.selectElement(hitIndex);
      } else {
        if (sel.selectedElementIndices.contains(hitIndex)) {
          sel.deselectElement(hitIndex);
        } else {
          sel.selectElement(hitIndex);
        }
      }
    } else if (!isShiftPressed) {
      sel.clearElements();
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_isGizmoDragging) {
      _confirmTransform();
      setState(() {
        _isGizmoDragging = false;
      });
      return;
    }

    if (_isBoxSelecting && _selectionBox != null) {
      _commitBoxSelection();
      setState(() {
        _isBoxSelecting = false;
        _selectionBox = null;
        _boxSelectStart = null;
      });
      return;
    }

    _isOrbiting = false;
    _isPanning = false;
    _isZooming = false;
    _lastMousePos = null;
  }

  void _commitBoxSelection() {
    if (_selectionBox == null || _viewportSize == null) return;
    final size = _viewportSize!;

    // Iterate all ObjectNodes, project center to screen, check containment
    final objectNodes = widget.tree.nodes.values.whereType<ObjectNode>();
    final Set<String> toSelect = {};

    // View/Proj setup
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(_cameraPosition, _cameraTarget, up);
    final Matrix4 projMatrix;
    if (_isOrthographic) {
      final dist = (_cameraPosition - _cameraTarget).length;
      final orthoSize = dist * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(60.0),
        size.width / size.height,
        0.1,
        100.0,
      );
    }
    final viewProj = projMatrix * viewMatrix;
    final w2 = size.width / 2;
    final h2 = size.height / 2;

    for (final node in objectNodes) {
      final pos = node.runtimeWorldMatrix.getTranslation();
      final v4 = Vector4(pos.x, pos.y, pos.z, 1.0);
      viewProj.transform(v4);
      if (v4.w > 0) {
        // In front of camera
        final invW = 1.0 / v4.w;
        final sx = (v4.x * invW * w2) + w2;
        final sy = (1.0 - (v4.y * invW)) * h2;
        if (_selectionBox?.contains(Offset(sx, sy)) ?? false) {
          toSelect.add(node.id);
        }
      }
    }

    // Apply Selection
    bool additive = HardwareKeyboard.instance.isShiftPressed;
    if (!additive) {
      _objectModeManager.clearSelection();
    }
    for (final id in toSelect) {
      _objectModeManager.select(id, additive: true);
    }
    if (toSelect.isNotEmpty) {
      _isObjectSelected = true; // Flag for UI
    }
  }

  void _handleGizmoTap(Offset localPos) {
    // Re-calculate projection to find hit
    final center = const Offset(30, 30); // 60/2
    final radius = 25.0; // 60/2 - 5

    final viewDir = (_cameraTarget - _cameraPosition).normalized();
    final up = Vector3(0, 1, 0);
    final right = up.cross(viewDir).normalized();
    final camUp = viewDir.cross(right).normalized();

    final axes = [
      Vector3(1, 0, 0), // +X
      Vector3(0, 1, 0), // +Y
      Vector3(0, 0, 1), // +Z
      Vector3(-1, 0, 0), // -X
      Vector3(0, -1, 0), // -Y
      Vector3(0, 0, -1), // -Z
    ];

    // Find closest axis end point to tap
    // Only consider positive axes? No, gizmos usually show negatives as small knobs (optional),
    // or we simplify to just +X, +Y, +Z for now as drawn.
    // But user wants "Click to orbit", usually means snapping to Front/Right/Top views.

    // Let's implement full check for closest.
    double minDist = 20.0; // Hit radius
    Vector3? hitAxis;

    for (final vec in axes) {
      final x = vec.dot(right);
      final y = vec.dot(camUp);
      // Check depth? if Z > 0, it's facing away, maybe harder to click?
      // Usually we allow clicking back axes too to flip view.

      final endPoint = center + Offset(x * radius, -y * radius);
      final dist = (endPoint - localPos).distance;

      if (dist < minDist) {
        minDist = dist;
        hitAxis = vec;
      }
    }

    if (hitAxis != null) {
      // Snap View to look FROM this axis at target.
      // e.g. clicking +X means we want to be at +X looking at 0. (Right View)
      _snapViewToAxis(hitAxis);
    }
  }

  void _snapViewToAxis(Vector3 axis) {
    setState(() {
      // Standard distance
      // final dist = _orbitRadius;
      // Set position: Target + Axis * dist
      // We align camera to this axis.

      // Re-calculate sphericals from this new position
      // x = r sin(th) sin(ph)
      // y = r cos(th)
      // z = r sin(th) cos(ph)

      // For simple axes:
      // +Y (0,1,0): th=0
      // -Y (0,-1,0): th=pi
      // +Z (0,0,1): th=pi/2, ph=0
      // -Z (0,0,-1): th=pi/2, ph=pi
      // +X (1,0,0): th=pi/2, ph=pi/2
      // -X (-1,0,0): th=pi/2, ph=-pi/2

      if (axis.y > 0.9) {
        // +Y Top
        _orbitTheta = 0.001; // Avoid singularity
        _orbitPhi = 0;
      } else if (axis.y < -0.9) {
        // -Y Bottom
        _orbitTheta = pi - 0.001;
        _orbitPhi = 0;
      } else if (axis.z > 0.9) {
        // +Z Front
        _orbitTheta = pi / 2;
        _orbitPhi = 0;
      } else if (axis.z < -0.9) {
        // -Z Back
        _orbitTheta = pi / 2;
        _orbitPhi = pi;
      } else if (axis.x > 0.9) {
        // +X Right
        _orbitTheta = pi / 2;
        _orbitPhi = pi / 2;
      } else if (axis.x < -0.9) {
        // -X Left
        _orbitTheta = pi / 2;
        _orbitPhi = -pi / 2;
      }

      _updateCamera();
    });
  }

  @override
  Widget build(BuildContext context) {
    // USE THE EXPLICITLY PASSED TREE (from widget configuration)
    // NOT the provided one (which might be the global app state)
    final tree = widget.tree;
    final selectionManager = context.watch<SelectionManager>();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Column(
        children: [
          // Viewport Toolbar (Blender-style)
          Container(
            height: 32, // Standard Blender header height
            width: double
                .infinity, // Fixes flex layout issues by ensuring finite width
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: const BoxDecoration(
              color: Color(0xFF2B2B2B), // Blender Header Color
              border: Border(bottom: BorderSide(color: Colors.black, width: 1)),
            ),
            child: Row(
              children: [
                // --- LEFT & CENTER REGION (Scrollable) ---
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _HeaderRegion(
                          children: [
                            PopupMenuButton<InteractionMode>(
                              tooltip: 'Interaction Mode',
                              color: const Color(0xFF2B2B2B),
                              offset: const Offset(0, 30),
                              onSelected: (val) =>
                                  context
                                          .read<SelectionManager>()
                                          .interactionMode =
                                      val,
                              itemBuilder: (context) => [
                                _buildModeMenuItem(
                                  InteractionMode.object,
                                  'Object Mode',
                                  Icons.check_box_outline_blank,
                                  const Color(0xFFE8BB00),
                                ),
                                _buildModeMenuItem(
                                  InteractionMode.edit,
                                  'Edit Mode',
                                  Icons.edit_road,
                                  const Color(0xFF2BC54D),
                                ),
                              ],
                              child: _HeaderButton(
                                label: _getModeLabel(_interactionMode),
                                icon: _getModeIcon(_interactionMode),
                                iconColor: _getModeColor(_interactionMode),
                                onTap: null,
                              ),
                            ),
                            const SizedBox(width: 4),
                            _HeaderTextButton(label: 'View', onTap: () {}),
                            _HeaderTextButton(label: 'Select', onTap: () {}),
                            _HeaderTextButton(label: 'Add', onTap: () {}),
                            _HeaderTextButton(label: 'Object', onTap: () {}),
                          ],
                        ),
                        const SizedBox(width: 20),
                        _HeaderRegion(
                          children: [
                            PopupMenuButton<_TransformOrientation>(
                              tooltip: 'Transform Orientation',
                              color: const Color(0xFF2B2B2B),
                              offset: const Offset(0, 30),
                              onSelected: (val) =>
                                  setState(() => _orientation = val),
                              itemBuilder: (context) => [
                                _buildOrientationItem(
                                  _TransformOrientation.global,
                                  'Global',
                                ),
                                _buildOrientationItem(
                                  _TransformOrientation.local,
                                  'Local',
                                ),
                                _buildOrientationItem(
                                  _TransformOrientation.normal,
                                  'Normal',
                                ),
                                _buildOrientationItem(
                                  _TransformOrientation.gimbal,
                                  'Gimbal',
                                ),
                                _buildOrientationItem(
                                  _TransformOrientation.view,
                                  'View',
                                ),
                                _buildOrientationItem(
                                  _TransformOrientation.cursor,
                                  'Cursor',
                                ),
                              ],
                              child: _HeaderButton(
                                label: _getOrientationLabel(_orientation),
                                icon: Icons.public,
                                onTap: null,
                              ),
                            ),
                            const SizedBox(width: 2),
                            PopupMenuButton<_TransformPivot>(
                              tooltip: 'Transform Pivot Point',
                              color: const Color(0xFF2B2B2B),
                              offset: const Offset(0, 30),
                              onSelected: (val) => setState(() => _pivot = val),
                              itemBuilder: (context) => [
                                _buildPivotItem(
                                  _TransformPivot.boundingBox,
                                  'Bounding Box Center',
                                  Icons.check_box_outline_blank,
                                ),
                                _buildPivotItem(
                                  _TransformPivot.cursor,
                                  '3D Cursor',
                                  Icons.radar,
                                ),
                                _buildPivotItem(
                                  _TransformPivot.individualOrigins,
                                  'Individual Origins',
                                  Icons.all_out,
                                ),
                                _buildPivotItem(
                                  _TransformPivot.medianPoint,
                                  'Median Point',
                                  Icons.adjust,
                                ),
                                _buildPivotItem(
                                  _TransformPivot.activeElement,
                                  'Active Element',
                                  Icons.select_all,
                                ),
                              ],
                              child: _HeaderIconButton(
                                icon: _getPivotIcon(_pivot),
                                tooltip: 'Transform Pivot Point',
                                onTap: () {},
                              ),
                            ),
                            const SizedBox(width: 20),
                            // GIZMO MODE CONTROLS
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.all(2),
                              child: Row(
                                children: [
                                  _HeaderIconButton(
                                    icon: Icons.open_with,
                                    tooltip: 'Move',
                                    isActive:
                                        _activeGizmoMode ==
                                        _TransformOperation.translate,
                                    onTap: () => setState(
                                      () => _activeGizmoMode =
                                          _TransformOperation.translate,
                                    ),
                                  ),
                                  _HeaderIconButton(
                                    icon: Icons.refresh,
                                    tooltip: 'Rotate',
                                    isActive:
                                        _activeGizmoMode ==
                                        _TransformOperation.rotate,
                                    onTap: () => setState(
                                      () => _activeGizmoMode =
                                          _TransformOperation.rotate,
                                    ),
                                  ),
                                  _HeaderIconButton(
                                    icon: Icons.aspect_ratio, // or open_in_full
                                    tooltip: 'Scale',
                                    isActive:
                                        _activeGizmoMode ==
                                        _TransformOperation.scale,
                                    onTap: () => setState(
                                      () => _activeGizmoMode =
                                          _TransformOperation.scale,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            // SNAP CONTROLS
                            _HeaderIconButton(
                              icon: Icons
                                  .link, // Link/Chain icon for snap (magnet often missing)
                              isActive: _isSnapEnabled,
                              onTap: () => setState(
                                () => _isSnapEnabled = !_isSnapEnabled,
                              ),
                              tooltip: 'Snap (Toggle)',
                            ),
                            const SizedBox(width: 2),
                            PopupMenuButton<_SnapMode>(
                              tooltip: 'Snap Mode',
                              color: const Color(0xFF2B2B2B),
                              offset: const Offset(0, 30),
                              onSelected: (val) =>
                                  setState(() => _snapMode = val),
                              itemBuilder: (context) => [
                                _buildSnapItem(
                                  _SnapMode.increment,
                                  'Increment',
                                  Icons.grid_4x4,
                                ),
                                _buildSnapItem(
                                  _SnapMode.vertex,
                                  'Vertex',
                                  Icons.circle_outlined,
                                ),
                                _buildSnapItem(
                                  _SnapMode.edge,
                                  'Edge',
                                  Icons.show_chart,
                                ),
                                _buildSnapItem(
                                  _SnapMode.face,
                                  'Face',
                                  Icons.crop_square,
                                ),
                              ],
                              child: _HeaderIconButton(
                                icon: _getSnapIcon(_snapMode),
                                tooltip: 'Snap Mode',
                                onTap: () {},
                              ),
                            ),
                            const SizedBox(width: 8),
                            _HeaderIconButton(
                              icon: Icons.join_inner,
                              tooltip: 'Snap (Shift-Tab)',
                              isActive: _snapEnabled,
                              onTap: () =>
                                  setState(() => _snapEnabled = !_snapEnabled),
                              showDropdownArrow: true,
                            ),
                            const SizedBox(width: 2),
                            _HeaderIconButton(
                              icon: Icons.donut_large,
                              tooltip: 'Proportional Editing (O)',
                              isActive: _proportionalEditing,
                              onTap: () => setState(
                                () => _proportionalEditing =
                                    !_proportionalEditing,
                              ),
                              showDropdownArrow: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // --- RIGHT REGION: Display & Shading ---
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: _HeaderRegion(
                      children: [
                        _HeaderIconButton(
                          icon: Icons.explore, // Compass/Gizmo
                          tooltip: 'Viewport Gizmos',
                          isActive: _showGizmos,
                          onTap: () =>
                              setState(() => _showGizmos = !_showGizmos),
                          showDropdownArrow: true,
                        ),
                        // Viewport Overlays (Layers) - POPUP MENU
                        Theme(
                          data: Theme.of(context).copyWith(
                            popupMenuTheme: const PopupMenuThemeData(
                              color: Color(0xFF2B2B2B),
                              textStyle: TextStyle(color: Colors.white),
                            ),
                          ),
                          child: PopupMenuButton<String>(
                            tooltip: 'Viewport Overlays',
                            offset: const Offset(0, 24),
                            padding: EdgeInsets.zero,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: (_showGrid || _showAxes)
                                    ? Colors.blue.withValues(alpha: 0.3)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(4),
                                border: (_showGrid || _showAxes)
                                    ? Border.all(
                                        color: Colors.blue.withValues(
                                          alpha: 0.5,
                                        ),
                                        width: 1,
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.layers_outlined,
                                    size: 16,
                                    color: (_showGrid || _showAxes)
                                        ? Colors.blue[200]
                                        : Colors.grey[400],
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 10,
                                    color: Colors.grey[400],
                                  ),
                                ],
                              ),
                            ),
                            itemBuilder: (context) => [
                              CheckedPopupMenuItem(
                                value: 'grid',
                                checked: _showGrid,
                                child: const Text('Show Grid'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem(
                                enabled: false,
                                height: 24,
                                child: Text(
                                  'Axes',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              CheckedPopupMenuItem(
                                value: 'axisX',
                                checked: _showAxisX,
                                child: const Text('X Axis'),
                              ),
                              CheckedPopupMenuItem(
                                value: 'axisY',
                                checked: _showAxisY,
                                child: const Text('Y Axis'),
                              ),
                              CheckedPopupMenuItem(
                                value: 'axisZ',
                                checked: _showAxisZ,
                                child: const Text('Z Axis'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem(
                                enabled: false,
                                height: 24,
                                child: Text(
                                  'Grid Planes',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              CheckedPopupMenuItem(
                                value: 'gridXY',
                                checked: _showAxesXY,
                                child: const Text('X-Y Plane'),
                              ),
                              CheckedPopupMenuItem(
                                value: 'gridXZ',
                                checked: _showAxesXZ,
                                child: const Text('X-Z Plane'),
                              ),
                              CheckedPopupMenuItem(
                                value: 'gridYZ',
                                checked: _showAxesYZ,
                                child: const Text('Y-Z Plane'),
                              ),
                            ],
                            onSelected: (value) {
                              setState(() {
                                if (value == 'grid') _showGrid = !_showGrid;
                                if (value == 'axisX') {
                                  _showAxisX = !_showAxisX;
                                }
                                if (value == 'axisY') {
                                  _showAxisY = !_showAxisY;
                                }
                                if (value == 'axisZ') {
                                  _showAxisZ = !_showAxisZ;
                                }
                                if (value == 'gridXY') {
                                  _showAxesXY = !_showAxesXY;
                                }
                                if (value == 'gridXZ') {
                                  _showAxesXZ = !_showAxesXZ;
                                }
                                if (value == 'gridYZ') {
                                  _showAxesYZ = !_showAxesYZ;
                                }
                                // Update master toggle for icon state
                                _showAxes =
                                    _showAxisX || _showAxisY || _showAxisZ;
                              });
                              // Re-render to update meshes
                              if (_viewportSize != null) {
                                _runRender(_viewportSize!, tree);
                              }
                            },
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Shading Modes (Grouped Toggle)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(
                              16,
                            ), // Pill shape
                          ),
                          padding: const EdgeInsets.all(2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ShadingToggle(
                                icon: Icons.grid_4x4,
                                tooltip: 'Wireframe',
                                isSelected: _renderMode == RenderMode.wireframe,
                                onTap: () => setState(
                                  () => _renderMode = RenderMode.wireframe,
                                ),
                              ),
                              _ShadingToggle(
                                icon: Icons.circle,
                                tooltip: 'Solid',
                                isSelected: _renderMode == RenderMode.solid,
                                solidColor: Colors.grey, // Visual cues
                                onTap: () => setState(
                                  () => _renderMode = RenderMode.solid,
                                ),
                              ),
                              _ShadingToggle(
                                icon: Icons.circle,
                                tooltip: 'Cyber', // "Material Preview" slot
                                isSelected: _renderMode == RenderMode.cyber,
                                solidColor: Colors.white, // Cyber Cue
                                // Use icon for Cyber to differentiate if needed, or color
                                onTap: () => setState(
                                  () => _renderMode = RenderMode.cyber,
                                ),
                              ),
                              _ShadingToggle(
                                icon: Icons.circle,
                                tooltip: 'Rendered',
                                isSelected: _renderMode == RenderMode.rendered,
                                solidColor: Colors.purple, // Rendered Cue
                                onTap: () => setState(
                                  () => _renderMode = RenderMode.rendered,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        _HeaderIconButton(
                          icon: Icons
                              .keyboard_arrow_down, // Shading Options dropdown
                          tooltip: 'Shading Options',
                          onTap: () {},
                          iconSize: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Focus(
              focusNode: _viewportFocus,
              autofocus: true,
              onKeyEvent: _handleKeyEvent,
              child: Builder(
                builder: (context) {
                  Widget child = GestureDetector(
                    // Trackpad pinch-to-zoom and two-finger pan
                    onScaleStart: (details) {
                      if (_isGizmoDragging ||
                          _currentOperation != _TransformOperation.none) {
                        return;
                      }
                      _scaleStartRadius = _orbitRadius;
                    },
                    onScaleUpdate: (details) {
                      if (_isGizmoDragging ||
                          _currentOperation != _TransformOperation.none) {
                        return;
                      }
                      setState(() {
                        // Pinch to zoom
                        if (details.scale != 1.0) {
                          _orbitRadius = _scaleStartRadius / details.scale;
                          _orbitRadius = _orbitRadius.clamp(0.1, 100.0);
                        }
                        // Two-finger pan to orbit
                        final delta = details.focalPointDelta;
                        _orbitPhi -= delta.dx * 0.01;
                        _orbitTheta -= delta.dy * 0.01;
                        _orbitTheta = _orbitTheta.clamp(0.01, pi - 0.01);
                        _updateCamera();
                      });
                    },
                    child: Listener(
                      onPointerDown: _handlePointerDown,
                      onPointerMove: _handlePointerMove,
                      onPointerHover: _handlePointerHover,
                      onPointerUp: _handlePointerUp,
                      onPointerSignal: _handlePointerSignal,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );

                          if (_viewportSize != size) {
                            _viewportSize = size;
                            // Only auto-render if we haven't rendered yet (first load)
                            if (_meshes.isEmpty) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _runRender(size, tree);
                              });
                            }
                          }

                          return Stack(
                            children: [
                              // Infinite Grid (XZ Plane)
                              if (_showGrid && _showAxesXZ)
                                SizedBox.expand(
                                  child: CustomPaint(
                                    painter: GridPainter(
                                      cameraPosition: _cameraPosition,
                                      cameraTarget: _cameraTarget,
                                      fov: 60.0,
                                      viewportSize: _viewportSize ?? Size.zero,
                                      isOrthographic: _isOrthographic,
                                    ),
                                  ),
                                ),

                              // The 3D Paint
                              SizedBox.expand(
                                child: CustomPaint(
                                  painter: GeometryPainter(
                                    mesh: _mesh,
                                    points: _points,
                                    cameraPosition: _cameraPosition,
                                    cameraTarget: _cameraTarget,
                                    fov: 60.0,
                                    showGridXY: _showAxesXY,
                                    showGridXZ:
                                        false, // Now handled by infinite grid

                                    showGridYZ: _showAxesYZ,
                                    showAxes: _showAxes,
                                    mode: _renderMode,
                                    isOrthographic: _isOrthographic,
                                    cursor3DPosition: _showCursor3D
                                        ? _cursor3DPosition
                                        : null,
                                    isSelected: _isObjectSelected,
                                    constraintAxis: _constraintAxis,
                                    constraintPlaneNormal:
                                        _constraintPlaneNormal,
                                    constraintOrigin:
                                        _transformStartTranslation,
                                    interactionMode:
                                        selectionManager.interactionMode,
                                    elementMode: selectionManager.elementMode,
                                    selectedElements:
                                        selectionManager.selectedElementIndices,
                                  ),
                                ),
                              ),
                              // Transform Gizmo Overlay
                              if (_isObjectSelected)
                                Builder(
                                  builder: (context) {
                                    // Get current object position from TransformNode
                                    Vector3 objectPosition = Vector3.zero();
                                    Quaternion objectRotation =
                                        Quaternion.identity();
                                    try {
                                      final transformNode =
                                          tree.nodes.values.firstWhere(
                                                (n) => n is TransformNode,
                                              )
                                              as TransformNode;
                                      final translationSocket = transformNode
                                          .inputs
                                          .firstWhere(
                                            (s) => s.id == 'in_translation',
                                          );
                                      objectPosition =
                                          (translationSocket.value as Vector3)
                                              .clone();

                                      final rotationSocket = transformNode
                                          .inputs
                                          .firstWhere(
                                            (s) => s.id == 'in_rotation',
                                          );
                                      objectRotation =
                                          (rotationSocket.value as Quaternion)
                                              .clone();
                                    } catch (_) {}

                                    return SizedBox.expand(
                                      child: CustomPaint(
                                        painter: _TransformGizmoPainter(
                                          activeOperation: _activeGizmoMode,
                                          cameraPosition: _cameraPosition,
                                          cameraTarget: _cameraTarget,
                                          position: objectPosition,
                                          rotation: objectRotation,
                                          hoveredHandle: _hoveredHandle,
                                          isDragging: _isGizmoDragging,
                                          lockedAxis: _lockedAxis,
                                          orientation: _orientation,
                                          fov: 60.0,
                                          isOrthographic: _isOrthographic,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              // Modal Overlay for Transform Operations
                              if (_currentOperation != _TransformOperation.none)
                                Positioned(
                                  top: 100,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.2),
                                        ),
                                      ),
                                      child: Text(
                                        _getTransformStatusText(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Text Info Overlay (Top Left)
                              // "The top left corner... various bits of information"
                              if (_showAxes) // Linked to Overlays toggle roughly
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isOrthographic
                                            ? 'User Orthographic'
                                            : 'User Perspective',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                          fontSize: 12,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(1, 1),
                                              blurRadius: 2,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '(1) Collection | Cube',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          fontSize: 11,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(1, 1),
                                              blurRadius: 2,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      // Transform Orientation
                                      Text(
                                        'Orientation: ${_getOrientationLabel(_orientation)}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          fontSize: 10,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(1, 1),
                                              blurRadius: 2,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      // Transform Pivot
                                      Text(
                                        'Pivot: ${_getPivotLabel(_pivot)}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          fontSize: 10,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(1, 1),
                                              blurRadius: 2,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (_isSnapEnabled) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          'Snap: ${_getSnapLabel(_snapMode)}',
                                          style: TextStyle(
                                            color: Colors.white.withValues(
                                              alpha: 0.6,
                                            ),
                                            fontSize: 10,
                                            shadows: [
                                              Shadow(
                                                offset: Offset(1, 1),
                                                blurRadius: 2,
                                                color: Colors.black,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      // Local View indicator
                                      if (_isLocalView) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(
                                              alpha: 0.3,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: Colors.orange,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            'LOCAL VIEW',
                                            style: TextStyle(
                                              color: Colors.orange,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              shadows: [
                                                Shadow(
                                                  offset: Offset(1, 1),
                                                  blurRadius: 2,
                                                  color: Colors.black,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                      // Grid Planes indicator
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (_showAxesXY)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.withValues(
                                                  alpha: 0.3,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                              child: const Text(
                                                'X-Y',
                                                style: TextStyle(
                                                  color: Colors.blue,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          if (_showAxesXZ)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.green.withValues(
                                                  alpha: 0.3,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                              child: const Text(
                                                'X-Z',
                                                style: TextStyle(
                                                  color: Colors.green,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          if (_showAxesYZ)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.red.withValues(
                                                  alpha: 0.3,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                              child: const Text(
                                                'Y-Z',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                              // Top-Right View Gizmo (Fixed Position)
                              if (_showGizmos)
                                Positioned(
                                  top: 10,
                                  right: _showSidebar
                                      ? 290
                                      : 42, // 32px sidebar buttons + 10px padding
                                  child: Column(
                                    children: [
                                      MouseRegion(
                                        onEnter: (_) => setState(
                                          () => _isGizmoHovered = true,
                                        ),
                                        onExit: (_) => setState(
                                          () => _isGizmoHovered = false,
                                        ),
                                        child: GestureDetector(
                                          onTapUp: (details) => _handleGizmoTap(
                                            details.localPosition,
                                          ),
                                          onPanStart: (_) => setState(
                                            () => _isGizmoDragging = true,
                                          ),
                                          onPanUpdate: (details) =>
                                              setState(() {
                                                // Drag on gizmo sphere to orbit
                                                _orbitPhi -=
                                                    details.delta.dx * 0.01;
                                                _orbitTheta -=
                                                    details.delta.dy * 0.01;
                                                _updateCamera();
                                              }),
                                          onPanEnd: (_) => setState(
                                            () => _isGizmoDragging = false,
                                          ),
                                          child: Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors
                                                .transparent, // Capture taps
                                            child: CustomPaint(
                                              painter: _ViewGizmoPainter(
                                                cameraPosition: _cameraPosition,
                                                cameraTarget: _cameraTarget,
                                                orientation: _orientation,
                                                isHovered:
                                                    _isGizmoHovered ||
                                                    _isGizmoDragging ||
                                                    _isOrbiting,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      // Navigation Buttons (Blender-style) - DRAG to use
                                      _GizmoDragButton(
                                        icon: Icons.zoom_in,
                                        tooltip: 'Zoom (Drag Up/Down)',
                                        onDragStart: () => setState(
                                          () => _isGizmoDragging = true,
                                        ),
                                        onDragEnd: () => setState(
                                          () => _isGizmoDragging = false,
                                        ),
                                        onDragUpdate: (dy) => setState(() {
                                          // Only vertical drag affects zoom
                                          _orbitRadius += dy * 0.02;
                                          _orbitRadius = _orbitRadius.clamp(
                                            0.1,
                                            100.0,
                                          );
                                          _updateCamera();
                                        }),
                                      ),
                                      const SizedBox(height: 8),
                                      _GizmoDragButton(
                                        icon: Icons.open_with,
                                        tooltip: 'Pan (Drag across screen)',
                                        onDragStart: () => setState(
                                          () => _isGizmoDragging = true,
                                        ),
                                        onDragEnd: () => setState(
                                          () => _isGizmoDragging = false,
                                        ),
                                        onDragUpdateXY: (dx, dy) => setState(() {
                                          // Pan using camera Right/Up vectors (screen-relative)
                                          final camDir =
                                              (_cameraTarget - _cameraPosition)
                                                  .normalized();
                                          final worldUp = Vector3(0, 1, 0);
                                          final camRight = worldUp
                                              .cross(camDir)
                                              .normalized();
                                          final camUp = camDir
                                              .cross(camRight)
                                              .normalized();

                                          final sensitivity =
                                              _orbitRadius * 0.002;
                                          _panOffset -=
                                              camRight * dx * sensitivity;
                                          _panOffset +=
                                              camUp * dy * sensitivity;
                                          _updateCamera();
                                        }),
                                      ),
                                      const SizedBox(height: 8),
                                      _GizmoButton(
                                        icon: Icons.videocam,
                                        tooltip: 'Camera View',
                                        onTap: () {
                                          // Reset to default camera view
                                          setState(() {
                                            _orbitRadius = 10.0;
                                            _orbitTheta = 45.0 * (pi / 180.0);
                                            _orbitPhi = 45.0 * (pi / 180.0);
                                            _panOffset = Vector3.zero();
                                            _updateCamera();
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      _GizmoButton(
                                        icon: _isOrthographic
                                            ? Icons.grid_off
                                            : Icons.grid_on,
                                        tooltip: _isOrthographic
                                            ? 'Switch to Perspective'
                                            : 'Switch to Orthographic',
                                        onTap: () {
                                          setState(() {
                                            _isOrthographic = !_isOrthographic;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                              // Loading Overlay
                              if (_isLoading)
                                const Center(
                                  child: CircularProgressIndicator(),
                                ),

                              // Sidebar Panel (N)
                              Positioned(
                                top: 0,
                                right: 0,
                                bottom: 0,
                                width: _showSidebar ? 280 : 32,
                                child: GestureDetector(
                                  onPanStart: (_) {}, // Absorb drags
                                  onPanUpdate: (_) {},
                                  behavior: HitTestBehavior.opaque,
                                  child: _TransformPropertiesPanel(
                                    tree: tree,
                                    isCollapsed: !_showSidebar,
                                    showAxesXY: _showAxesXY,
                                    showAxesXZ: _showAxesXZ,
                                    showAxesYZ: _showAxesYZ,
                                    onShowAxesXYChanged: (v) =>
                                        setState(() => _showAxesXY = v),
                                    onShowAxesXZChanged: (v) =>
                                        setState(() => _showAxesXZ = v),
                                    onShowAxesYZChanged: (v) =>
                                        setState(() => _showAxesYZ = v),
                                    onExpandRequested: () =>
                                        setState(() => _showSidebar = true),
                                    onCollapseRequested: () =>
                                        setState(() => _showSidebar = false),
                                    onUpdate: () {
                                      // Debounce re-render to allow smooth dragging
                                      if (_updateDebounce?.isActive ?? false) {
                                        _updateDebounce!.cancel();
                                      }
                                      _updateDebounce = Timer(
                                        const Duration(milliseconds: 16),
                                        () {
                                          if (mounted) {
                                            setState(() {
                                              _runRender(size, tree);
                                            });
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),

                              // Status Bar (Footer)
                              Positioned(
                                left: 0,
                                right: _showSidebar ? 280 : 30,
                                bottom: 0,
                                height: 24,
                                child: Container(
                                  color: const Color(0xFF1E1E1E),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      // Mouse Coordinates
                                      if (_currentWorldMousePos != null) ...[
                                        Flexible(
                                          child: Text(
                                            'Global: ${_currentWorldMousePos!.x.toStringAsFixed(2)}, ${_currentWorldMousePos!.z.toStringAsFixed(2)}, ${_currentWorldMousePos!.y.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                      const Spacer(),
                                      // Keymap Info
                                      if (_activeKeymapName.isNotEmpty) ...[
                                        Text(
                                          _activeKeymapName,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      // Pressed Keys
                                      ..._activeKeymapKeys.map(
                                        (k) => Container(
                                          margin: const EdgeInsets.only(
                                            left: 4,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white24,
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                          child: Text(
                                            k,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Performance Overlay
                              if (_metrics != null)
                                PerformanceOverlayWidget(metrics: _metrics!),
                            ],
                          );
                        },
                      ),
                    ), // End Listener
                  ); // End GestureDetector - child assignment

                  if (Platform.isAndroid || Platform.isIOS) {
                    return GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onScaleStart: (details) {
                        if (_isGizmoDragging) return;
                        _startOrbitRadius = _orbitRadius;
                      },
                      onScaleUpdate: (details) {
                        if (_isGizmoDragging) return;

                        setState(() {
                          const orbitSensitivity = 0.005;
                          const panSensitivity = 0.005;

                          if (details.pointerCount == 1) {
                            _orbitPhi -=
                                details.focalPointDelta.dx * orbitSensitivity;
                            _orbitTheta -=
                                details.focalPointDelta.dy * orbitSensitivity;
                            _updateCamera();
                          } else if (details.pointerCount == 2) {
                            final dx = details.focalPointDelta.dx;
                            final dy = details.focalPointDelta.dy;
                            final camDir = (_cameraTarget - _cameraPosition)
                                .normalized();
                            final worldUp = Vector3(0, 1, 0);
                            final camRight = worldUp.cross(camDir).normalized();
                            final camUp = camDir.cross(camRight).normalized();

                            _panOffset +=
                                camRight * dx * panSensitivity * _orbitRadius;
                            _panOffset +=
                                camUp * dy * panSensitivity * _orbitRadius;

                            if (details.scale != 1.0) {
                              _orbitRadius = (_startOrbitRadius / details.scale)
                                  .clamp(0.1, 100.0);
                            }
                            _updateCamera();
                          }
                        });
                      },
                      child: child,
                    );
                  }
                  return child;
                },
              ),
            ),
          ),
        ],
      ),
      // Keep FAB for manual Refresh/Run
      // floatingActionButton: FloatingActionButton.small(
      //   onPressed: () {
      //     if (_viewportSize != null) {
      //       _runRender(_viewportSize!, widget.tree);
      //     }
      //   },
      //   child: const Icon(Icons.play_arrow),
      // ),
    );
  }
}

// --- Header UI Helper Widgets ---

class _HeaderRegion extends StatelessWidget {
  final List<Widget> children;
  const _HeaderRegion({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;

  const _HeaderButton({
    required this.label,
    this.icon,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? Colors.white),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE0E0E0),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 14, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}

class _HeaderTextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HeaderTextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback onTap;
  final bool showDropdownArrow;
  final double iconSize;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.isActive = false,
    required this.onTap,
    this.showDropdownArrow = false,
    this.iconSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.blue.withValues(alpha: 0.3)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: isActive
                ? Border.all(
                    color: Colors.blue.withValues(alpha: 0.5),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: isActive ? Colors.blue[200] : Colors.grey[400],
              ),
              if (showDropdownArrow) ...[
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 10,
                  color: Colors.grey[400],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ShadingToggle extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isSelected;
  final Color? solidColor;
  final VoidCallback onTap;

  const _ShadingToggle({
    required this.icon,
    required this.tooltip,
    required this.isSelected,
    this.solidColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF444444) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              size: 14,
              color: isSelected
                  ? (solidColor ?? Colors.white)
                  : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewGizmoPainter extends CustomPainter {
  final Vector3 cameraPosition;
  final Vector3 cameraTarget;
  final _TransformOrientation orientation;
  final bool isHovered;

  _ViewGizmoPainter({
    required this.cameraPosition,
    required this.cameraTarget,
    this.orientation = _TransformOrientation.global,
    this.isHovered = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    // Draw hover sphere when hovered/dragging/orbiting
    if (isHovered) {
      final spherePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, spherePaint);

      final outlinePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, radius, outlinePaint);
    }

    final viewDir = (cameraTarget - cameraPosition).normalized();
    final up = Vector3(0, 1, 0);
    final right = viewDir.cross(up).normalized();
    final camUp = right.cross(viewDir).normalized();

    final axes = [
      _GizmoAxisDef(Vector3(1, 0, 0), Colors.red, "X", "3", true),
      _GizmoAxisDef(Vector3(0, 1, 0), Colors.green, "Y", "7", true),
      _GizmoAxisDef(Vector3(0, 0, 1), Colors.blue, "Z", "1", true),
      _GizmoAxisDef(
        Vector3(-1, 0, 0),
        Colors.red.withValues(alpha: 0.5),
        "",
        "",
        false,
      ),
      _GizmoAxisDef(
        Vector3(0, -1, 0),
        Colors.green.withValues(alpha: 0.5),
        "",
        "",
        false,
      ),
      _GizmoAxisDef(
        Vector3(0, 0, -1),
        Colors.blue.withValues(alpha: 0.5),
        "",
        "",
        false,
      ),
    ];

    final projected = axes.map((vec) {
      final x = vec.vec.dot(right);
      final y = vec.vec.dot(camUp);
      final z = vec.vec.dot(viewDir);

      return _GizmoAxis(
        vec: vec.vec,
        color: vec.color,
        label: vec.label,
        shortcut: vec.shortcut,
        endPoint: center + Offset(x * radius, -y * radius),
        depth: z,
        isPositive: vec.isPositive,
      );
    }).toList();

    projected.sort((a, b) => b.depth.compareTo(a.depth));

    for (final axis in projected) {
      _drawAxis(canvas, center, axis);
    }
  }

  void _drawAxis(Canvas canvas, Offset center, _GizmoAxis axis) {
    paintLine(
      canvas,
      center,
      axis,
    ); // Draw line logic (simplified in helper for clarity, but keeping here)
  }

  void paintLine(Canvas canvas, Offset center, _GizmoAxis axis) {
    final paint = Paint()
      ..color = axis.color
      ..strokeWidth = axis.isPositive ? 3.0 : 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(center, axis.endPoint, paint);

    // Draw End Circle
    final circleRadius = axis.isPositive ? 6.0 : 3.0;

    final circlePaint = Paint()
      ..color = axis.color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(axis.endPoint, circleRadius, circlePaint);

    // Label for positive axes
    if (axis.isPositive) {
      final textSpan = TextSpan(
        text: axis.label,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      );
      final tp = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      tp.layout();
      tp.paint(canvas, axis.endPoint - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _ViewGizmoPainter oldDelegate) {
    return oldDelegate.cameraPosition != cameraPosition ||
        oldDelegate.cameraTarget != cameraTarget ||
        oldDelegate.isHovered != isHovered;
  }
}

class _GizmoAxis {
  final Vector3 vec;
  final Color color;
  final String label;
  final String shortcut;
  final Offset endPoint;
  final double depth;
  final bool isPositive;

  _GizmoAxis({
    required this.vec,
    required this.color,
    required this.label,
    required this.shortcut,
    required this.endPoint,
    required this.depth,
    required this.isPositive,
  });
}

class _GizmoAxisDef {
  final Vector3 vec;
  final Color color;
  final String label;
  final String shortcut;
  final bool isPositive;
  _GizmoAxisDef(
    this.vec,
    this.color,
    this.label,
    this.shortcut,
    this.isPositive,
  );
}

PopupMenuItem<InteractionMode> _buildModeMenuItem(
  InteractionMode mode,
  String label,
  IconData icon,
  Color color,
) {
  return PopupMenuItem<InteractionMode>(
    value: mode,
    height: 32,
    child: Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontFamily: 'Inter',
          ),
        ),
      ],
    ),
  );
}

enum _TransformOperation { none, translate, rotate, scale }

String _getModeLabel(InteractionMode mode) {
  switch (mode) {
    case InteractionMode.object:
      return 'Object Mode';
    case InteractionMode.edit:
      return 'Edit Mode';
  }
}

IconData _getModeIcon(InteractionMode mode) {
  switch (mode) {
    case InteractionMode.object:
      return Icons.check_box_outline_blank;
    case InteractionMode.edit:
      return Icons.edit_road;
  }
}

Color _getModeColor(InteractionMode mode) {
  switch (mode) {
    case InteractionMode.object:
      return const Color(0xFFE8BB00);
    case InteractionMode.edit:
      return const Color(0xFF2BC54D);
  }
}

// --- Helper Enums & Methods for Transform Controls ---

enum _TransformOrientation { global, local, normal, gimbal, view, cursor }

enum _TransformPivot {
  boundingBox,
  cursor,
  individualOrigins,
  medianPoint,
  activeElement,
}

enum _SnapMode { none, increment, grid, vertex, edge, face }

PopupMenuItem<_TransformOrientation> _buildOrientationItem(
  _TransformOrientation value,
  String label,
) {
  return PopupMenuItem<_TransformOrientation>(
    value: value,
    height: 32,
    child: Text(
      label,
      style: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  );
}

PopupMenuItem<_TransformPivot> _buildPivotItem(
  _TransformPivot value,
  String label,
  IconData icon,
) {
  return PopupMenuItem<_TransformPivot>(
    value: value,
    height: 32,
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );
}

String _getOrientationLabel(_TransformOrientation so) {
  // Simple capitalization valid for these standard strings
  return so.toString().split('.').last.capitalize();
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

IconData _getPivotIcon(_TransformPivot pivot) {
  switch (pivot) {
    case _TransformPivot.boundingBox:
      return Icons.check_box_outline_blank;
    case _TransformPivot.cursor:
      return Icons.radar;
    case _TransformPivot.individualOrigins:
      return Icons.all_out;
    case _TransformPivot.medianPoint:
      return Icons.adjust;
    case _TransformPivot.activeElement:
      return Icons.select_all;
  }
}

// SNAP HELPER FUNCTIONS

PopupMenuItem<_SnapMode> _buildSnapItem(
  _SnapMode value,
  String label,
  IconData icon,
) {
  return PopupMenuItem<_SnapMode>(
    value: value,
    height: 32,
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );
}

String _getSnapLabel(_SnapMode mode) {
  switch (mode) {
    case _SnapMode.none:
      return 'None';
    case _SnapMode.increment:
      return 'Increment';
    case _SnapMode.grid:
      return 'Grid';
    case _SnapMode.vertex:
      return 'Vertex';
    case _SnapMode.edge:
      return 'Edge';
    case _SnapMode.face:
      return 'Face';
  }
}

IconData _getSnapIcon(_SnapMode mode) {
  switch (mode) {
    case _SnapMode.none:
      return Icons.not_interested;
    case _SnapMode.increment:
      return Icons.grid_4x4;
    case _SnapMode.grid:
      return Icons.grid_on;
    case _SnapMode.vertex:
      return Icons.circle_outlined;
    case _SnapMode.edge:
      return Icons.show_chart;
    case _SnapMode.face:
      return Icons.crop_square;
  }
}

String _getPivotLabel(_TransformPivot pivot) {
  switch (pivot) {
    case _TransformPivot.boundingBox:
      return 'Bounding Box';
    case _TransformPivot.cursor:
      return '3D Cursor';
    case _TransformPivot.individualOrigins:
      return 'Individual Origins';
    case _TransformPivot.medianPoint:
      return 'Median Point';
    case _TransformPivot.activeElement:
      return 'Active Element';
  }
}

/// Small icon button for navigation gizmo panel
class _GizmoButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _GizmoButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            size: 24,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}

/// Drag-enabled button for navigation gizmo (Zoom/Pan)
/// Supports cursor warping on Linux when cursor leaves screen bounds.
class _GizmoDragButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final void Function(double dy)? onDragUpdate;
  final void Function(double dx, double dy)? onDragUpdateXY;
  final VoidCallback? onDragStart;
  final VoidCallback? onDragEnd;

  const _GizmoDragButton({
    required this.icon,
    required this.tooltip,
    this.onDragUpdate,
    this.onDragUpdateXY,
    this.onDragStart,
    this.onDragEnd,
  });

  @override
  State<_GizmoDragButton> createState() => _GizmoDragButtonState();
}

class _GizmoDragButtonState extends State<_GizmoDragButton> {
  bool _isDragging = false;

  void _onPanStart(DragStartDetails details) {
    _isDragging = true;
    widget.onDragStart?.call();
  }

  void _onPanUpdate(DragUpdateDetails details) async {
    if (!_isDragging) return;

    // Get screen size
    final screenSize = MediaQuery.of(context).size;
    final pos = details.globalPosition;

    // Check if cursor is near screen edge and warp if needed
    const margin = 5.0;
    double newX = pos.dx;
    double newY = pos.dy;
    bool shouldWarp = false;

    if (pos.dx < margin) {
      newX = screenSize.width - margin - 1;
      shouldWarp = true;
    } else if (pos.dx > screenSize.width - margin) {
      newX = margin + 1;
      shouldWarp = true;
    }

    if (pos.dy < margin) {
      newY = screenSize.height - margin - 1;
      shouldWarp = true;
    } else if (pos.dy > screenSize.height - margin) {
      newY = margin + 1;
      shouldWarp = true;
    }

    if (shouldWarp) {
      // Call native cursor warp
      CursorWarpService.warpCursor(newX, newY);
    }

    // Call the drag callbacks
    if (widget.onDragUpdateXY != null) {
      widget.onDragUpdateXY!(details.delta.dx, details.delta.dy);
    } else if (widget.onDragUpdate != null) {
      widget.onDragUpdate!(details.delta.dy);
    }
  }

  void _onPanEnd(DragEndDetails details) {
    _isDragging = false;
    widget.onDragEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            widget.icon,
            size: 24,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}

class _TransformPropertiesPanel extends StatefulWidget {
  final NodeTree tree;
  final VoidCallback onUpdate;
  final bool isCollapsed;
  final bool showAxesXY;
  final bool showAxesXZ;
  final bool showAxesYZ;
  final ValueChanged<bool> onShowAxesXYChanged;
  final ValueChanged<bool> onShowAxesXZChanged;
  final ValueChanged<bool> onShowAxesYZChanged;
  final VoidCallback onExpandRequested;
  final VoidCallback onCollapseRequested;

  const _TransformPropertiesPanel({
    required this.tree,
    required this.onUpdate,
    this.isCollapsed = false,
    required this.showAxesXY,
    required this.showAxesXZ,
    required this.showAxesYZ,
    required this.onShowAxesXYChanged,
    required this.onShowAxesXZChanged,
    required this.onShowAxesYZChanged,
    required this.onExpandRequested,
    required this.onCollapseRequested,
  });

  @override
  State<_TransformPropertiesPanel> createState() =>
      _TransformPropertiesPanelState();
}

class _TransformPropertiesPanelState extends State<_TransformPropertiesPanel> {
  int _selectedTab = 0; // 0: Item, 1: Tool, 2: View

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF252525), // Blender Panel Grey
        border: Border(left: BorderSide(color: Colors.black26)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Content Area (Hide if collapsed)
          if (!widget.isCollapsed)
            Expanded(
              child: _selectedTab == 0
                  ? _buildItemTab()
                  : _selectedTab == 1
                  ? const Center(
                      child: Text(
                        "Tool",
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : _buildViewTab(),
            ),
          // Vertical Tab Bar (Always Visible)
          // Vertical Tab Bar
          Container(
            width: 30,
            color: const Color(0xFF2E2E2E),
            child: Column(
              children: [
                const SizedBox(height: 8),
                _VerticalTab(
                  label: "Item",
                  isSelected: _selectedTab == 0,
                  onTap: () {
                    if (_selectedTab == 0 && !widget.isCollapsed) {
                      widget.onCollapseRequested();
                    } else {
                      setState(() => _selectedTab = 0);
                      widget.onExpandRequested();
                    }
                  },
                ),
                const SizedBox(height: 1),
                _VerticalTab(
                  label: "Tool",
                  isSelected: _selectedTab == 1,
                  onTap: () {
                    if (_selectedTab == 1 && !widget.isCollapsed) {
                      widget.onCollapseRequested();
                    } else {
                      setState(() => _selectedTab = 1);
                      widget.onExpandRequested();
                    }
                  },
                ),
                const SizedBox(height: 1),
                _VerticalTab(
                  label: "View",
                  isSelected: _selectedTab == 2,
                  onTap: () {
                    if (_selectedTab == 2 && !widget.isCollapsed) {
                      widget.onCollapseRequested();
                    } else {
                      setState(() => _selectedTab = 2);
                      widget.onExpandRequested();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTab() {
    // Find Transform Node
    TransformNode? transformNode;
    try {
      transformNode =
          widget.tree.nodes.values.firstWhere((n) => n is TransformNode)
              as TransformNode;
    } catch (_) {}

    if (transformNode == null) {
      return const Center(
        child: Text("No Selection", style: TextStyle(color: Colors.white54)),
      );
    }

    final tSocket = transformNode.inputs.firstWhere(
      (s) => s.id == 'in_translation',
    );
    final rSocket = transformNode.inputs.firstWhere(
      (s) => s.id == 'in_rotation',
    );
    final sSocket = transformNode.inputs.firstWhere((s) => s.id == 'in_scale');

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _PanelHeader(label: "Transform", expanded: true),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVector3Group("Location:", tSocket),
              const SizedBox(height: 8),
              _buildVector3Group("Rotation:", rSocket, isRotation: true),
              const SizedBox(height: 6),
              const Text(
                "XYZ Euler",
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ), // Rotation Mode
              const SizedBox(height: 8),
              _buildVector3Group("Scale:", sSocket),
              const SizedBox(height: 8),
              // Dimensions Placeholder
              const Text(
                "Dimensions:",
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFB0B0B0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              _DimensionsRow(
                label: "X",
                value: 2.0,
                color: const Color(0xFFE55C5C),
              ),
              const SizedBox(height: 2),
              _DimensionsRow(
                label: "Y",
                value: 2.0,
                color: const Color(0xFF8BBF57),
              ),
              const SizedBox(height: 2),
              _DimensionsRow(
                label: "Z",
                value: 2.0,
                color: const Color(0xFF5C8BE5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVector3Group(
    String label,
    NodeSocket socket, {
    bool isRotation = false,
  }) {
    final v = socket.value as Vector3;
    final conversion = isRotation ? (180.0 / pi) : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFFB0B0B0),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        _BlenderInputRow(
          axis: "X",
          color: const Color(0xFFE55C5C),
          value: v.x * conversion,
          onChanged: (val) {
            v.x = val / conversion;
            widget.onUpdate();
          },
        ),
        const SizedBox(height: 2),
        _BlenderInputRow(
          axis: "Y",
          color: const Color(0xFF8BBF57),
          value: v.y * conversion,
          onChanged: (val) {
            v.y = val / conversion;
            widget.onUpdate();
          },
        ),
        const SizedBox(height: 2),
        _BlenderInputRow(
          axis: "Z",
          color: const Color(0xFF5C8BE5),
          value: v.z * conversion,
          onChanged: (val) {
            v.z = val / conversion;
            widget.onUpdate();
          },
        ),
      ],
    );
  }

  Widget _buildViewTab() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const _PanelHeader(label: "Viewport Overlays", expanded: true),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCheckbox(
                "Grid X-Y",
                widget.showAxesXY,
                widget.onShowAxesXYChanged,
              ),
              const SizedBox(height: 6),
              _buildCheckbox(
                "Grid X-Z",
                widget.showAxesXZ,
                widget.onShowAxesXZChanged,
              ),
              const SizedBox(height: 6),
              _buildCheckbox(
                "Grid Y-Z",
                widget.showAxesYZ,
                widget.onShowAxesYZChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckbox(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          height: 18,
          width: 18,
          child: Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: Colors.blue,
            checkColor: Colors.white,
            side: const BorderSide(color: Colors.white54, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _PanelHeader extends StatelessWidget {
  final String label;
  final bool expanded;

  const _PanelHeader({required this.label, this.expanded = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      color: Colors.white10,
      child: Row(
        children: [
          Icon(
            expanded ? Icons.arrow_drop_down : Icons.arrow_right,
            size: 16,
            color: Colors.white70,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _VerticalTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF444444) : Colors.transparent,
          border: isSelected
              ? const Border(right: BorderSide(color: Colors.blue, width: 2))
              : null,
        ),
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? Colors.white : Colors.white38,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _BlenderInputRow extends StatelessWidget {
  final String axis;
  final Color color;
  final double value;
  final ValueChanged<double> onChanged;

  const _BlenderInputRow({
    required this.axis,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      decoration: BoxDecoration(
        color: const Color(0xFF1D1D1D), // Darker input bg for contrast
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          // Axis Label
          Container(
            width: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color, // Full color background
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(2),
                bottomLeft: Radius.circular(2),
              ),
            ),
            child: Text(
              axis,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white, // White text
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Value
          Expanded(
            child: _DraggableNumberInput(value: value, onChanged: onChanged),
          ),
          // Lock Icon (Visual)
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(Icons.lock_open, size: 10, color: Colors.white24),
          ),
        ],
      ),
    );
  }
}

class _DimensionsRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _DimensionsRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.7,
      child: Container(
        height: 22,
        decoration: BoxDecoration(
          color: const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              alignment: Alignment.center,
              child: Text(label, style: TextStyle(fontSize: 11, color: color)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  "${value.toStringAsFixed(3)}m",
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple draggable number input
class _DraggableNumberInput extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _DraggableNumberInput({required this.value, required this.onChanged});

  @override
  State<_DraggableNumberInput> createState() => _DraggableNumberInputState();
}

class _DraggableNumberInputState extends State<_DraggableNumberInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Drag state
  bool _isDragging = false;
  double _dragStartValue = 0;
  Offset? _dragStartPos;

  @override
  void initState() {
    super.initState();
    _controller.text = _formatValue(widget.value);

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _submit();
      }
    });
  }

  @override
  void didUpdateWidget(covariant _DraggableNumberInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value - oldWidget.value).abs() > 0.001 &&
        !_focusNode.hasFocus) {
      _controller.text = _formatValue(widget.value);
    }
  }

  String _formatValue(double v) {
    // Remove trailing decimal zeros if needed, but Blender usually keeps precision
    return v.toStringAsFixed(3);
  }

  void _submit() {
    final d = double.tryParse(_controller.text);
    if (d != null) {
      widget.onChanged(d);
    } else {
      _controller.text = _formatValue(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (details) {
        _isDragging = true;
        _dragStartValue = widget.value;
        _dragStartPos = details.globalPosition;
        _focusNode.unfocus(); // Ensure we aren't editing text
      },
      onHorizontalDragUpdate: (details) {
        if (!_isDragging) return;
        final startPos = _dragStartPos;
        if (startPos == null) return;
        final delta = details.globalPosition.dx - startPos.dx;
        // Sensitivity
        widget.onChanged(_dragStartValue + delta * 0.1);
      },
      onHorizontalDragEnd: (_) {
        _isDragging = false;
        _controller.text = _formatValue(widget.value);
      },
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        style: const TextStyle(fontSize: 12, color: Colors.white),
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.only(left: 8, bottom: 4, top: 4),
        ),
        onSubmitted: (_) => _submit(),
      ),
    );
  }
}

abstract class _UndoCommand {
  void undo();
  void redo();
}

class _TransformCommand implements _UndoCommand {
  final TransformNode node;
  final Vector3 oldTranslation;
  final Quaternion oldRotation;
  final Vector3 oldScale;
  final Vector3 newTranslation;
  final Quaternion newRotation;
  final Vector3 newScale;

  _TransformCommand({
    required this.node,
    required this.oldTranslation,
    required this.oldRotation,
    required this.oldScale,
    required this.newTranslation,
    required this.newRotation,
    required this.newScale,
  });

  @override
  void undo() {
    node.inputs.firstWhere((s) => s.id == 'in_translation').value =
        oldTranslation.clone();
    node.inputs.firstWhere((s) => s.id == 'in_rotation').value = oldRotation
        .clone();
    node.inputs.firstWhere((s) => s.id == 'in_scale').value = oldScale.clone();
  }

  @override
  void redo() {
    node.inputs.firstWhere((s) => s.id == 'in_translation').value =
        newTranslation.clone();
    node.inputs.firstWhere((s) => s.id == 'in_rotation').value = newRotation
        .clone();
    node.inputs.firstWhere((s) => s.id == 'in_scale').value = newScale.clone();
  }
}

/// Draws the 3D transform gizmo handles (arrows/rings/cubes) for the selected object
class _TransformGizmoPainter extends CustomPainter {
  final _TransformOperation activeOperation;
  final Vector3 cameraPosition;
  final Vector3 cameraTarget;
  final Vector3 position;
  final Quaternion rotation;
  final double fov;
  final bool isOrthographic;
  final _GizmoHandle hoveredHandle;
  final bool isDragging;
  final _TransformAxis lockedAxis;
  final _TransformOrientation orientation;

  _TransformGizmoPainter({
    required this.activeOperation,
    required this.cameraPosition,
    required this.cameraTarget,
    required this.position,
    required this.rotation,
    this.fov = 60.0,
    this.isOrthographic = false,
    this.hoveredHandle = _GizmoHandle.none,
    this.isDragging = false,
    this.lockedAxis = _TransformAxis.none,
    this.orientation = _TransformOrientation.global,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Build view/projection matrices
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(cameraPosition, cameraTarget, up);

    final Matrix4 projMatrix;
    if (isOrthographic) {
      final distance = (cameraPosition - cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(fov),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    final mvp = projMatrix * viewMatrix;

    // Project world to screen helper
    Offset? toScreen(double x, double y, double z) {
      final p = mvp * Vector4(x, y, z, 1.0);
      if (p.w == 0.0) return null;
      final ndcX = p.x / p.w;
      final ndcY = p.y / p.w;
      return Offset(
        (ndcX + 1) * 0.5 * size.width,
        (1 - ndcY) * 0.5 * size.height,
      );
    }

    // Calculate gizmo scale - balanced for visibility and clarity
    final distToCamera = (position - cameraPosition).length;
    // Adjusted to 0.12 for better visibility while not cluttering
    final gizmoScale = distToCamera * 0.12;

    final center = toScreen(position.x, position.y, position.z);
    if (center == null) return;

    // Draw based on active operation
    // Calculate axes based on orientation
    Vector3 axisX = Vector3(1, 0, 0);
    Vector3 axisY = Vector3(0, 1, 0);
    Vector3 axisZ = Vector3(0, 0, 1);

    if (orientation == _TransformOrientation.local) {
      axisX = rotation.rotate(Vector3(1, 0, 0));
      axisY = rotation.rotate(Vector3(0, 1, 0));
      axisZ = rotation.rotate(Vector3(0, 0, 1));
    }
    // UNIFIED GIZMO: Draw all three gizmo types simultaneously
    // Order: Scale (inner) -> Translate (middle) -> Rotate (outer)

    // Scale gizmo: small cubes at scale * 0.6 distance
    final scaleLen = gizmoScale * 0.6;
    _drawScaleGizmo(canvas, size, toScreen, scaleLen, axisX, axisY, axisZ);

    // Translate gizmo: arrows at scale * 1.0 distance
    _drawTranslateGizmo(
      canvas,
      size,
      toScreen,
      gizmoScale,
      axisX,
      axisY,
      axisZ,
    );

    // Rotate gizmo: rings at scale * 1.2 distance
    final rotateRadius = gizmoScale * 1.2;
    _drawRotateGizmo(
      canvas,
      size,
      toScreen,
      center,
      rotateRadius,
      axisX,
      axisY,
      axisZ,
      gizmoScale, // Pass gizmoScale for axis lines
    );
  }

  void _drawTranslateGizmo(
    Canvas canvas,
    Size size,
    Offset? Function(double, double, double) toScreen,
    double scale,
    Vector3 axisX,
    Vector3 axisY,
    Vector3 axisZ,
  ) {
    // Helper for visibility
    double getOpacity(bool isActive) {
      if (isDragging) {
        // Dragging: Show active, hide others completely
        return isActive ? 1.0 : 0.0;
      } else {
        // Hovering: Show active/none, dim others
        if (hoveredHandle == _GizmoHandle.none) return 1.0;
        return isActive ? 1.0 : 0.2; // Dim down to 0.2
      }
    }

    // Draw line slightly shorter to avoid hitting scale cube (0.2 cube size)
    final axisLength = scale * 2.5;
    final arrowSize = scale * 0.3;

    // Border Color
    final borderColor = const Color(0xFF201015).withValues(alpha: 0.8);

    // Draw X axis (Red)
    if (xColor(hoveredHandle == _GizmoHandle.translateX).a > 0.01) {
      if (hoveredHandle == _GizmoHandle.translateX) {
        _drawArrow(
          canvas,
          toScreen,
          position,
          position + axisX * axisLength,
          borderColor,
          arrowSize,
          isBorder: true,
        );
      }
      _drawArrow(
        canvas,
        toScreen,
        position,
        position + axisX * axisLength,
        xColor(hoveredHandle == _GizmoHandle.translateX).withValues(
          alpha: getOpacity(hoveredHandle == _GizmoHandle.translateX),
        ),
        arrowSize,
      );
    }

    // Draw Y axis (Green)
    if (yColor(hoveredHandle == _GizmoHandle.translateY).a > 0.01) {
      if (hoveredHandle == _GizmoHandle.translateY) {
        _drawArrow(
          canvas,
          toScreen,
          position,
          position + axisY * axisLength,
          borderColor,
          arrowSize,
          isBorder: true,
        );
      }
      _drawArrow(
        canvas,
        toScreen,
        position,
        position + axisY * axisLength,
        yColor(hoveredHandle == _GizmoHandle.translateY).withValues(
          alpha: getOpacity(hoveredHandle == _GizmoHandle.translateY),
        ),
        arrowSize,
      );
    }

    // Draw Z axis (Blue)
    if (zColor(hoveredHandle == _GizmoHandle.translateZ).a > 0.01) {
      if (hoveredHandle == _GizmoHandle.translateZ) {
        _drawArrow(
          canvas,
          toScreen,
          position,
          position + axisZ * axisLength,
          borderColor,
          arrowSize,
          isBorder: true,
        );
      }
      _drawArrow(
        canvas,
        toScreen,
        position,
        position + axisZ * axisLength,
        zColor(hoveredHandle == _GizmoHandle.translateZ).withValues(
          alpha: getOpacity(hoveredHandle == _GizmoHandle.translateZ),
        ),
        arrowSize,
      );
    }

    // Draw plane handles
    // Offset 0.8 (Clearance for Scale), Size 0.4 (Double)
    final handleOffset = scale * 0.8;
    final handleSize = scale * 0.4;

    // XY Plane (Red/Green)
    final opacityXY = getOpacity(
      hoveredHandle == _GizmoHandle.translatePlaneXY,
    );
    if (opacityXY > 0.01) {
      final originXY = position + axisX * handleOffset + axisY * handleOffset;
      if (hoveredHandle == _GizmoHandle.translatePlaneXY) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originXY,
          axisX,
          axisY,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originXY,
        axisX,
        axisY,
        handleSize,
        (hoveredHandle == _GizmoHandle.translatePlaneXY
                ? Colors.white
                : Colors.red)
            .withValues(alpha: opacityXY),
        (hoveredHandle == _GizmoHandle.translatePlaneXY
                ? Colors.white
                : Colors.green)
            .withValues(alpha: opacityXY),
      );
    }

    // XZ Plane (Red/Blue)
    final opacityXZ = getOpacity(
      hoveredHandle == _GizmoHandle.translatePlaneXZ,
    );
    if (opacityXZ > 0.01) {
      final originXZ = position + axisX * handleOffset + axisZ * handleOffset;
      if (hoveredHandle == _GizmoHandle.translatePlaneXZ) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originXZ,
          axisX,
          axisZ,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originXZ,
        axisX,
        axisZ,
        handleSize,
        (hoveredHandle == _GizmoHandle.translatePlaneXZ
                ? Colors.white
                : Colors.red)
            .withValues(alpha: opacityXZ),
        (hoveredHandle == _GizmoHandle.translatePlaneXZ
                ? Colors.white
                : Colors.blue)
            .withValues(alpha: opacityXZ),
      );
    }

    // YZ Plane (Green/Blue)
    final opacityYZ = getOpacity(
      hoveredHandle == _GizmoHandle.translatePlaneYZ,
    );
    if (opacityYZ > 0.01) {
      final originYZ = position + axisY * handleOffset + axisZ * handleOffset;
      if (hoveredHandle == _GizmoHandle.translatePlaneYZ) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originYZ,
          axisY,
          axisZ,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originYZ,
        axisY,
        axisZ,
        handleSize,
        (hoveredHandle == _GizmoHandle.translatePlaneYZ
                ? Colors.white
                : Colors.green)
            .withValues(alpha: opacityYZ),
        (hoveredHandle == _GizmoHandle.translatePlaneYZ
                ? Colors.white
                : Colors.blue)
            .withValues(alpha: opacityYZ),
      );
    }
  }

  // Don't turn white on active. Keep color.
  // User request: "highlighted and selected gizmo shouldnt loose its color"
  Color xColor(bool active) => Colors.red;
  Color yColor(bool active) => Colors.green;
  Color zColor(bool active) => Colors.blue;

  void _drawArrow(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 start,
    Vector3 end,
    Color color,
    double arrowSize, {
    bool isBorder = false,
  }) {
    final startScreen = toScreen(start.x, start.y, start.z);
    final endScreen = toScreen(end.x, end.y, end.z);
    if (startScreen == null || endScreen == null) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = isBorder
          ? 6.0
          : 4.0 // Thicker shaft (4.0 base)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw line
    canvas.drawLine(startScreen, endScreen, paint);

    // Draw 3D Cone Head
    final direction = (end - start).normalized();
    final coneHeight = arrowSize;
    final coneBase = end - direction * coneHeight; // Base of cone

    // Slimmer cone radius (0.3 instead of 0.5)
    _drawCone(
      canvas,
      toScreen,
      coneBase,
      end,
      arrowSize * 0.3,
      color,
      isBorder: isBorder,
    );
  }

  void _drawPlaneHandle(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 origin,
    Vector3 axisA,
    Vector3 axisB,
    double size,
    Color colorA,
    Color colorB, {
    bool isBorder = false,
  }) {
    final p1 = origin + axisA * size;
    final p2 = p1 + axisB * size;
    final p3 = origin + axisB * size;

    final sO = toScreen(origin.x, origin.y, origin.z);
    final s1 = toScreen(p1.x, p1.y, p1.z);
    final s2 = toScreen(p2.x, p2.y, p2.z);
    final s3 = toScreen(p3.x, p3.y, p3.z);

    if (sO == null || s1 == null || s2 == null || s3 == null) return;

    // Triangle 1: Origin -> P1 -> P2
    final path1 = Path()
      ..moveTo(sO.dx, sO.dy)
      ..lineTo(s1.dx, s1.dy)
      ..lineTo(s2.dx, s2.dy)
      ..close();

    canvas.drawPath(
      path1,
      Paint()
        ..color = colorA.withValues(alpha: 0.9)
        ..style = isBorder ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = isBorder ? 3.0 : 0.0,
    );

    // Triangle 2: Origin -> P3 -> P2
    final path2 = Path()
      ..moveTo(sO.dx, sO.dy)
      ..lineTo(s3.dx, s3.dy)
      ..lineTo(s2.dx, s2.dy)
      ..close();

    canvas.drawPath(
      path2,
      Paint()
        ..color = colorB.withValues(alpha: 0.9)
        ..style = isBorder ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = isBorder ? 3.0 : 0.0,
    );
  }

  void _drawRotateGizmo(
    Canvas canvas,
    Size size,
    Offset? Function(double, double, double) toScreen,
    Offset center,
    double scale,
    Vector3 axisX,
    Vector3 axisY,
    Vector3 axisZ,
    double gizmoScale,
  ) {
    final radius = scale; // 3D radius

    // Helper for visibility
    double getOpacity(bool isActive) {
      if (isDragging) {
        // Dragging: Show active, hide others completely
        return isActive ? 1.0 : 0.0;
      } else {
        // Hovering: Show active/none, dim others
        if (hoveredHandle == _GizmoHandle.none) return 1.0;
        return isActive ? 1.0 : 0.2; // Dim down to 0.2
      }
    }

    // Border Color: Black with a little pink (Dark Warm Grey)
    final borderColor = const Color(0xFF201015).withValues(alpha: 0.8);

    // X axis ring (Red) - Plane YZ (Normal X)
    final opacityX = getOpacity(hoveredHandle == _GizmoHandle.rotateX);
    if (opacityX > 0.01) {
      if (hoveredHandle == _GizmoHandle.rotateX) {
        _drawRing3D(
          canvas,
          toScreen,
          position,
          axisX,
          radius,
          borderColor,
          width: 5.0,
        );
      }
      _drawRing3D(
        canvas,
        toScreen,
        position,
        axisX,
        radius,
        xColor(
          hoveredHandle == _GizmoHandle.rotateX,
        ).withValues(alpha: opacityX),
      );
      if (hoveredHandle == _GizmoHandle.rotateX) {
        _drawAxisLine(
          canvas,
          toScreen,
          position,
          axisX,
          gizmoScale * 5.0,
          xColor(true),
        );
      }
    }

    // Y axis ring (Green) - Plane XZ (Normal Y)
    final opacityY = getOpacity(hoveredHandle == _GizmoHandle.rotateY);
    if (opacityY > 0.01) {
      if (hoveredHandle == _GizmoHandle.rotateY) {
        _drawRing3D(
          canvas,
          toScreen,
          position,
          axisY,
          radius,
          borderColor,
          width: 5.0,
        );
      }
      _drawRing3D(
        canvas,
        toScreen,
        position,
        axisY,
        radius,
        yColor(
          hoveredHandle == _GizmoHandle.rotateY,
        ).withValues(alpha: opacityY),
      );
      if (hoveredHandle == _GizmoHandle.rotateY) {
        _drawAxisLine(
          canvas,
          toScreen,
          position,
          axisY,
          gizmoScale * 5.0,
          yColor(true),
        );
      }
    }

    // Z axis ring (Blue) - Plane XY (Normal Z)
    final opacityZ = getOpacity(hoveredHandle == _GizmoHandle.rotateZ);
    if (opacityZ > 0.01) {
      if (hoveredHandle == _GizmoHandle.rotateZ) {
        _drawRing3D(
          canvas,
          toScreen,
          position,
          axisZ,
          radius,
          borderColor,
          width: 5.0,
        );
      }
      _drawRing3D(
        canvas,
        toScreen,
        position,
        axisZ,
        radius,
        zColor(
          hoveredHandle == _GizmoHandle.rotateZ,
        ).withValues(alpha: opacityZ),
      );
      if (hoveredHandle == _GizmoHandle.rotateZ) {
        _drawAxisLine(
          canvas,
          toScreen,
          position,
          axisZ,
          gizmoScale * 5.0,
          zColor(true),
        );
      }
    }

    // Outer trackball ring removed for cleaner unified gizmo
  }

  void _drawRing3D(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 center,
    Vector3 normal,
    double radius,
    Color color, {
    double width = 3.0,
  }) {
    final segments = 64;
    final points = <Offset>[];

    // Build the ring
    // Tangent/Binormal for ring plane perpendicular to 'normal'
    Vector3 tangent;
    if (normal.x.abs() < 0.9) {
      tangent = Vector3(1, 0, 0);
    } else {
      tangent = Vector3(0, 1, 0);
    }

    tangent = normal.cross(tangent).normalized(); // Wait, proper basis needed?
    // Actually simpler:
    // Create random perp vector, cross, cross back.
    Vector3 t = Vector3(0, 1, 0);
    if (normal.y.abs() > 0.9) t = Vector3(1, 0, 0);
    Vector3 binormal = normal.cross(t).normalized();
    tangent = binormal.cross(normal).normalized();

    for (int i = 0; i <= segments; i++) {
      final theta = i / segments * 2 * pi;
      final p =
          center + (tangent * cos(theta) + binormal * sin(theta)) * radius;
      final s = toScreen(p.x, p.y, p.z);
      if (s != null) points.add(s);
    }

    if (points.length > 1) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width;
      canvas.drawPoints(ui.PointMode.polygon, points, paint);
    }
  }

  void _drawAxisLine(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 center,
    Vector3 axis,
    double length,
    Color color,
  ) {
    final start = center - axis * length;
    final end = center + axis * length;

    final s = toScreen(start.x, start.y, start.z);
    final e = toScreen(end.x, end.y, end.z);

    if (s != null && e != null) {
      final paint = Paint()
        ..color = color.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      // Dotted?
      // Just a thin line for reference
      canvas.drawLine(s, e, paint);
    }
  }

  void _drawScaleGizmo(
    Canvas canvas,
    Size size,
    Offset? Function(double, double, double) toScreen,
    double scale,
    Vector3 axisX,
    Vector3 axisY,
    Vector3 axisZ,
  ) {
    // Draw axis lines with cubes at end
    // Scale at 2.0 (Further), Translate at 2.5
    final axisLength = scale * 2.0;
    final cubeSize = scale * 0.45;

    // Helper for visibility
    double getOpacity(bool isActive) {
      if (isDragging) {
        // Dragging: Show active, hide others completely
        return isActive ? 1.0 : 0.0;
      } else {
        // Hovering: Show active/none, dim others
        if (hoveredHandle == _GizmoHandle.none) return 1.0;
        return isActive ? 1.0 : 0.2; // Dim down to 0.2
      }
    }

    // Border Color
    final borderColor = const Color(0xFF201015).withValues(alpha: 0.8);

    // Axis colors
    final xColor =
        (hoveredHandle == _GizmoHandle.scaleAxisX ? Colors.white : Colors.red)
            .withValues(
              alpha: getOpacity(hoveredHandle == _GizmoHandle.scaleAxisX),
            );
    final yColor =
        (hoveredHandle == _GizmoHandle.scaleAxisY ? Colors.white : Colors.green)
            .withValues(
              alpha: getOpacity(hoveredHandle == _GizmoHandle.scaleAxisY),
            );
    final zColor =
        (hoveredHandle == _GizmoHandle.scaleAxisZ ? Colors.white : Colors.blue)
            .withValues(
              alpha: getOpacity(hoveredHandle == _GizmoHandle.scaleAxisZ),
            );

    // Draw axis lines with cubes at end
    if (xColor.a > 0.01) {
      if (hoveredHandle == _GizmoHandle.scaleAxisX) {
        _drawScaleAxis(
          canvas,
          toScreen,
          position,
          axisX * axisLength,
          borderColor,
          cubeSize,
          isBorder: true,
        );
      }
      _drawScaleAxis(
        canvas,
        toScreen,
        position,
        axisX * axisLength,
        xColor,
        cubeSize,
      );
    }

    if (yColor.a > 0.01) {
      if (hoveredHandle == _GizmoHandle.scaleAxisY) {
        _drawScaleAxis(
          canvas,
          toScreen,
          position,
          axisY * axisLength,
          borderColor,
          cubeSize,
          isBorder: true,
        );
      }
      _drawScaleAxis(
        canvas,
        toScreen,
        position,
        axisY * axisLength,
        yColor,
        cubeSize,
      );
    }

    if (zColor.a > 0.01) {
      if (hoveredHandle == _GizmoHandle.scaleAxisZ) {
        _drawScaleAxis(
          canvas,
          toScreen,
          position,
          axisZ * axisLength,
          borderColor,
          cubeSize,
          isBorder: true,
        );
      }
      _drawScaleAxis(
        canvas,
        toScreen,
        position,
        axisZ * axisLength,
        zColor,
        cubeSize,
      );
    }

    // Draw Scale Plane Handles (SQUARES) - INNER
    // Offset 0.0 (At Origin), Size 0.7 (Double)
    final handleOffset = 0.0;
    final handleSize = scale * 0.7;

    // XY Plane (Z-axis normal)
    final opacityXY = getOpacity(hoveredHandle == _GizmoHandle.scalePlaneXY);
    if (opacityXY > 0.01) {
      final originXY = position + axisX * handleOffset + axisY * handleOffset;
      final color =
          (hoveredHandle == _GizmoHandle.scalePlaneXY
                  ? Colors.white
                  : Colors.blue)
              .withValues(alpha: opacityXY);

      if (hoveredHandle == _GizmoHandle.scalePlaneXY) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originXY,
          axisX,
          axisY,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originXY,
        axisX,
        axisY,
        handleSize,
        color,
        color,
      );
    }

    // XZ Plane (Y-axis normal)
    final opacityXZ = getOpacity(hoveredHandle == _GizmoHandle.scalePlaneXZ);
    if (opacityXZ > 0.01) {
      final originXZ = position + axisX * handleOffset + axisZ * handleOffset;
      final color =
          (hoveredHandle == _GizmoHandle.scalePlaneXZ
                  ? Colors.white
                  : Colors.green)
              .withValues(alpha: opacityXZ);

      if (hoveredHandle == _GizmoHandle.scalePlaneXZ) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originXZ,
          axisX,
          axisZ,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originXZ,
        axisX,
        axisZ,
        handleSize,
        color,
        color,
      );
    }

    // YZ Plane (X-axis normal)
    final opacityYZ = getOpacity(hoveredHandle == _GizmoHandle.scalePlaneYZ);
    if (opacityYZ > 0.01) {
      final originYZ = position + axisY * handleOffset + axisZ * handleOffset;
      final color =
          (hoveredHandle == _GizmoHandle.scalePlaneYZ
                  ? Colors.white
                  : Colors.red)
              .withValues(alpha: opacityYZ);

      if (hoveredHandle == _GizmoHandle.scalePlaneYZ) {
        _drawPlaneHandle(
          canvas,
          toScreen,
          originYZ,
          axisY,
          axisZ,
          handleSize,
          borderColor,
          borderColor,
          isBorder: true,
        );
      }
      _drawPlaneHandle(
        canvas,
        toScreen,
        originYZ,
        axisY,
        axisZ,
        handleSize,
        color,
        color,
      );
    }
  }

  void _drawScaleAxis(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 start,
    Vector3 offset,
    Color color,
    double cubeSize, {
    bool isBorder = false,
  }) {
    final end = start + offset;
    final startScreen = toScreen(start.x, start.y, start.z);
    final endScreen = toScreen(end.x, end.y, end.z);

    if (startScreen == null || endScreen == null) return;

    // Draw line
    canvas.drawLine(
      startScreen,
      endScreen,
      Paint()
        ..color = color
        ..strokeWidth = isBorder ? 6.0 : 4.0, // Thicker Axis (4.0 base)
    );

    // Draw cube at end
    _drawCube3D(canvas, toScreen, end, cubeSize, color, isBorder: isBorder);
  }

  void _drawCone(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 baseCenter,
    Vector3 tip,
    double radius,
    Color color, {
    bool isBorder = false,
  }) {
    // Generate base circle points (3D)
    final axis = (tip - baseCenter).normalized();
    Vector3 tangent = axis.cross(Vector3(0, 1, 0));
    if (tangent.length < 0.1) tangent = axis.cross(Vector3(1, 0, 0));
    tangent.normalize();
    final bitangent = axis.cross(tangent).normalized();

    const segments = 16; // Smoother
    List<Vector3> basePoints3D = [];
    for (int i = 0; i <= segments; i++) {
      final angle = (i / segments) * 2 * pi;
      final rv = (tangent * cos(angle) + bitangent * sin(angle)) * radius;
      basePoints3D.add(baseCenter + rv);
    }

    final tipScreen = toScreen(tip.x, tip.y, tip.z);
    if (tipScreen == null) return;

    final lightDir = Vector3(0.5, 1.0, 0.8).normalized(); // Fixed light source

    // Draw triangles with shading
    for (int i = 0; i < segments; i++) {
      final p1 = basePoints3D[i];
      final p2 = basePoints3D[i + 1];

      // Calculate Face Normal
      final v1 = p1 - tip;
      final v2 = p2 - tip;
      final normal = v1.cross(v2).normalized();

      // Shading
      final alignment = normal.dot(lightDir).abs();
      // Remap 0..1 to 0.4..1.0 so it's not too dark
      final intensity = 0.4 + 0.6 * alignment;

      final shadedColor = isBorder
          ? color
          : Color.lerp(Colors.black, color, intensity * 0.8)!;

      final s1 = toScreen(p1.x, p1.y, p1.z);
      final s2 = toScreen(p2.x, p2.y, p2.z);

      if (s1 == null || s2 == null) continue;

      final path = Path()
        ..moveTo(tipScreen.dx, tipScreen.dy)
        ..lineTo(s1.dx, s1.dy)
        ..lineTo(s2.dx, s2.dy)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = shadedColor
          ..style = isBorder ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = isBorder ? 2.0 : 0.0,
      );
    }

    // Draw base cap (simple flat)
    final capPath = Path();
    final sFirst = toScreen(
      basePoints3D[0].x,
      basePoints3D[0].y,
      basePoints3D[0].z,
    );
    if (sFirst != null) {
      capPath.moveTo(sFirst.dx, sFirst.dy);
      for (int i = 1; i < segments; i++) {
        final s = toScreen(
          basePoints3D[i].x,
          basePoints3D[i].y,
          basePoints3D[i].z,
        );
        if (s != null) capPath.lineTo(s.dx, s.dy);
      }
      capPath.close();
      canvas.drawPath(capPath, Paint()..color = color.withValues(alpha: 0.6));
    }
  }

  void _drawCube3D(
    Canvas canvas,
    Offset? Function(double, double, double) toScreen,
    Vector3 center,
    double size,
    Color color, {
    bool isBorder = false,
  }) {
    final half = size * 0.5;
    // 8 points
    final p0 = center + Vector3(-half, -half, -half);
    final p1 = center + Vector3(half, -half, -half);
    final p2 = center + Vector3(half, half, -half);
    final p3 = center + Vector3(-half, half, -half);
    final p4 = center + Vector3(-half, -half, half);
    final p5 = center + Vector3(half, -half, half);
    final p6 = center + Vector3(half, half, half);
    final p7 = center + Vector3(-half, half, half);

    final points = [p0, p1, p2, p3, p4, p5, p6, p7];
    final screenPoints = points.map((v) => toScreen(v.x, v.y, v.z)).toList();

    if (screenPoints.any((p) => p == null)) return;

    final sp = screenPoints.cast<Offset>();
    final paint = Paint()
      ..color = color
      ..style = isBorder ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = isBorder ? 2.0 : 0.0;

    // Draw 6 faces (quads)
    // Front: 4-5-6-7
    _drawQuad(canvas, sp[4], sp[5], sp[6], sp[7], paint);
    // Back: 0-1-2-3 (Reverse winding?)
    _drawQuad(canvas, sp[3], sp[2], sp[1], sp[0], paint);
    // Top: 3-2-6-7
    _drawQuad(canvas, sp[7], sp[6], sp[2], sp[3], paint);
    // Bottom: 4-5-1-0
    _drawQuad(canvas, sp[0], sp[1], sp[5], sp[4], paint);
    // Right: 1-2-6-5
    _drawQuad(canvas, sp[5], sp[6], sp[2], sp[1], paint);
    // Left: 0-3-7-4
    _drawQuad(canvas, sp[4], sp[7], sp[3], sp[0], paint);

    // Draw edges for definition
    final stroke = Paint()
      ..color = Colors.black26
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    _drawQuad(canvas, sp[4], sp[5], sp[6], sp[7], stroke);
    _drawQuad(canvas, sp[3], sp[2], sp[1], sp[0], stroke);
    _drawQuad(canvas, sp[7], sp[6], sp[2], sp[3], stroke);
    _drawQuad(canvas, sp[0], sp[1], sp[5], sp[4], stroke);
    _drawQuad(canvas, sp[5], sp[6], sp[2], sp[1], stroke);
    _drawQuad(canvas, sp[4], sp[7], sp[3], sp[0], stroke);
  }

  void _drawQuad(
    Canvas c,
    Offset p1,
    Offset p2,
    Offset p3,
    Offset p4,
    Paint p,
  ) {
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..close();
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _TransformGizmoPainter oldDelegate) {
    return oldDelegate.activeOperation != activeOperation ||
        oldDelegate.cameraPosition != cameraPosition ||
        oldDelegate.cameraTarget != cameraTarget ||
        oldDelegate.position != position ||
        oldDelegate.fov != fov ||
        oldDelegate.isOrthographic != isOrthographic ||
        oldDelegate.hoveredHandle != hoveredHandle ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.lockedAxis != lockedAxis;
  }
}
