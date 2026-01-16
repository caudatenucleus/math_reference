import 'package:flutter/physics.dart';
import 'package:flutter/animation.dart';
import 'dart:math' as math;

/// Spring simulation for smooth animations in visualizers.
/// Provides natural-feeling motion with momentum and bounce.
class SpringAnimationHelper {
  final TickerProvider vsync;
  late AnimationController _controller;

  double _currentValue = 0;
  double _targetValue = 0;
  VoidCallback? _onUpdate;

  SpringAnimationHelper({required this.vsync}) {
    _controller = AnimationController(vsync: vsync);
    _controller.addListener(_handleUpdate);
  }

  double get value => _currentValue;

  void dispose() {
    _controller.dispose();
  }

  /// Animate to a target value with spring physics
  void animateTo(
    double target, {
    double stiffness = 200,
    double damping = 20,
    double mass = 1,
    VoidCallback? onUpdate,
  }) {
    _targetValue = target;
    _onUpdate = onUpdate;

    final spring = SpringDescription(
      mass: mass,
      stiffness: stiffness,
      damping: damping,
    );

    final simulation = SpringSimulation(
      spring,
      _currentValue,
      target,
      0, // velocity
    );

    _controller.animateWith(simulation);
  }

  /// Animate with initial velocity (for momentum)
  void fling({
    required double velocity,
    double stiffness = 200,
    double damping = 20,
    double mass = 1,
    double? lowerBound,
    double? upperBound,
    VoidCallback? onUpdate,
  }) {
    _onUpdate = onUpdate;

    final spring = SpringDescription(
      mass: mass,
      stiffness: stiffness,
      damping: damping,
    );

    // Calculate target based on velocity
    _targetValue = _currentValue + velocity * 0.1;

    // Clamp to bounds
    if (lowerBound != null) {
      _targetValue = math.max(_targetValue, lowerBound);
    }
    if (upperBound != null) {
      _targetValue = math.min(_targetValue, upperBound);
    }

    final simulation = SpringSimulation(
      spring,
      _currentValue,
      _targetValue,
      velocity,
    );

    _controller.animateWith(simulation);
  }

  void _handleUpdate() {
    _currentValue = _controller.value;
    _onUpdate?.call();
  }

  void stop() {
    _controller.stop();
  }

  void reset(double value) {
    _controller.stop();
    _currentValue = value;
    _targetValue = value;
  }
}

/// 2D spring animation for pan/offset animations
class Spring2DAnimation {
  final TickerProvider vsync;
  late SpringAnimationHelper _xSpring;
  late SpringAnimationHelper _ySpring;

  Offset _currentOffset = Offset.zero;
  VoidCallback? _onUpdate;

  Spring2DAnimation({required this.vsync}) {
    _xSpring = SpringAnimationHelper(vsync: vsync);
    _ySpring = SpringAnimationHelper(vsync: vsync);
  }

  Offset get offset => _currentOffset;

  void dispose() {
    _xSpring.dispose();
    _ySpring.dispose();
  }

  /// Animate to a target offset with spring physics
  void animateTo(
    Offset target, {
    double stiffness = 200,
    double damping = 20,
    VoidCallback? onUpdate,
  }) {
    _onUpdate = onUpdate;

    _xSpring.animateTo(
      target.dx,
      stiffness: stiffness,
      damping: damping,
      onUpdate: _updateOffset,
    );

    _ySpring.animateTo(
      target.dy,
      stiffness: stiffness,
      damping: damping,
      onUpdate: _updateOffset,
    );
  }

  /// Fling with initial velocity
  void fling({
    required Offset velocity,
    Offset? lowerBound,
    Offset? upperBound,
    VoidCallback? onUpdate,
  }) {
    _onUpdate = onUpdate;

    _xSpring.fling(
      velocity: velocity.dx,
      lowerBound: lowerBound?.dx,
      upperBound: upperBound?.dx,
      onUpdate: _updateOffset,
    );

    _ySpring.fling(
      velocity: velocity.dy,
      lowerBound: lowerBound?.dy,
      upperBound: upperBound?.dy,
      onUpdate: _updateOffset,
    );
  }

  void _updateOffset() {
    _currentOffset = Offset(_xSpring.value, _ySpring.value);
    _onUpdate?.call();
  }

  void stop() {
    _xSpring.stop();
    _ySpring.stop();
  }

  void reset(Offset offset) {
    _xSpring.reset(offset.dx);
    _ySpring.reset(offset.dy);
    _currentOffset = offset;
  }
}

/// Inertia-based scroll simulation for natural feeling scrolling
class InertiaScrollSimulation extends Simulation {
  final double initialPosition;
  final double velocity;
  final double friction;

  late final double _duration;

  InertiaScrollSimulation({
    required this.initialPosition,
    required this.velocity,
    this.friction = 0.015,
  }) {
    _duration = velocity.abs() / friction;
  }

  @override
  double x(double time) {
    if (time >= _duration) {
      return initialPosition + (velocity.sign * velocity.abs() * _duration / 2);
    }
    final t = time / _duration;
    final easedT = 1 - math.pow(1 - t, 3); // Ease out cubic
    return initialPosition + velocity * time * (1 - easedT / 2);
  }

  @override
  double dx(double time) {
    if (time >= _duration) return 0;
    final t = time / _duration;
    return velocity * (1 - t);
  }

  @override
  bool isDone(double time) => time >= _duration;
}

/// Extension for smooth clamping with spring effect
extension SmoothClampExtension on double {
  /// Clamp with rubber-band effect when exceeding bounds
  double rubberClamp(double min, double max, {double rubberFactor = 0.3}) {
    if (this < min) {
      final overscroll = min - this;
      return min - overscroll * rubberFactor;
    }
    if (this > max) {
      final overscroll = this - max;
      return max + overscroll * rubberFactor;
    }
    return this;
  }
}
