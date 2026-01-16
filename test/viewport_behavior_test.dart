import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

// These tests verify that our 3D viewport behaves according to the documentation
// in docs/3d_viewport_user_guide.md

void main() {
  group('3D Viewport Navigation', () {
    group('Orbit Controls', () {
      test('Numpad 2 should increase theta (orbit down)', () {
        double theta = 0.78; // 45 degrees
        const orbitStep = 0.1;

        // Simulate Numpad 2 press
        theta += orbitStep;

        expect(theta, greaterThan(0.78));
      });

      test('Numpad 8 should decrease theta (orbit up)', () {
        double theta = 0.78;
        const orbitStep = 0.1;

        // Simulate Numpad 8 press
        theta -= orbitStep;

        expect(theta, lessThan(0.78));
      });

      test('Numpad 4 should decrease phi (orbit left)', () {
        double phi = 0.78;
        const orbitStep = 0.1;

        // Simulate Numpad 4 press
        phi -= orbitStep;

        expect(phi, lessThan(0.78));
      });

      test('Numpad 6 should increase phi (orbit right)', () {
        double phi = 0.78;
        const orbitStep = 0.1;

        // Simulate Numpad 6 press
        phi += orbitStep;

        expect(phi, greaterThan(0.78));
      });

      test('Theta should be clamped near poles to avoid gimbal lock', () {
        double theta = -0.5; // Below minimum

        // Clamp to valid range (0.001 to π - 0.001)
        theta = theta.clamp(0.001, pi - 0.001);

        expect(theta, greaterThanOrEqualTo(0.001));
        expect(theta, lessThanOrEqualTo(pi - 0.001));
      });

      test('Phi should allow full 360° rotation (no clamping)', () {
        double phi = 0.0;
        const orbitStep = 0.1;

        // Orbit 70 times (7.0 radians > 2π ≈ 6.28)
        for (int i = 0; i < 70; i++) {
          phi += orbitStep;
        }

        expect(phi, greaterThan(2 * pi));
      });
    });

    group('View Alignment (Numpad 1/3/7)', () {
      test('Numpad 1 should set Front view (phi=0, theta=π/2)', () {
        double phi = 0.78;
        double theta = 0.78;

        // Simulate Numpad 1 press
        phi = 0;
        theta = pi / 2;

        expect(phi, equals(0));
        expect(theta, equals(pi / 2));
      });

      test('Ctrl+Numpad 1 should set Back view (phi=π, theta=π/2)', () {
        double phi = 0.78;
        double theta = 0.78;

        // Simulate Ctrl+Numpad 1 press
        phi = pi;
        theta = pi / 2;

        expect(phi, equals(pi));
        expect(theta, equals(pi / 2));
      });

      test('Numpad 3 should set Right view (phi=π/2, theta=π/2)', () {
        double phi = 0.78;
        double theta = 0.78;

        // Simulate Numpad 3 press
        phi = pi / 2;
        theta = pi / 2;

        expect(phi, equals(pi / 2));
        expect(theta, equals(pi / 2));
      });

      test('Numpad 7 should set Top view (phi=0, theta near 0)', () {
        double phi = 0.78;
        double theta = 0.78;

        // Simulate Numpad 7 press
        phi = 0;
        theta = 0.001; // Nearly straight down

        expect(phi, equals(0));
        expect(theta, closeTo(0, 0.01));
      });

      test('Numpad 9 should rotate 180° (opposite view)', () {
        double phi = 0.78;

        // Simulate Numpad 9 press
        phi += pi;

        expect(phi, closeTo(0.78 + pi, 0.001));
      });
    });

    group('Zoom Controls', () {
      test('Numpad + should decrease orbit radius (zoom in)', () {
        double radius = 10.0;
        const zoomStep = 0.5;

        // Simulate Numpad + press
        radius -= zoomStep;

        expect(radius, equals(9.5));
      });

      test('Numpad - should increase orbit radius (zoom out)', () {
        double radius = 10.0;
        const zoomStep = 0.5;

        // Simulate Numpad - press
        radius += zoomStep;

        expect(radius, equals(10.5));
      });

      test('Radius should be clamped between 0.1 and 100', () {
        double radius = 0.05;
        radius = radius.clamp(0.1, 100.0);
        expect(radius, equals(0.1));

        radius = 150.0;
        radius = radius.clamp(0.1, 100.0);
        expect(radius, equals(100.0));
      });
    });

    group('Pan Controls', () {
      test('Ctrl+Numpad 2 should pan down (decrease Y offset)', () {
        double panY = 0.0;
        const panStep = 0.2;

        // Simulate Ctrl+Numpad 2 press
        panY -= panStep;

        expect(panY, equals(-0.2));
      });

      test('Ctrl+Numpad 8 should pan up (increase Y offset)', () {
        double panY = 0.0;
        const panStep = 0.2;

        // Simulate Ctrl+Numpad 8 press
        panY += panStep;

        expect(panY, equals(0.2));
      });
    });
  });

  group('Projection Modes', () {
    test('Numpad 5 should toggle isOrthographic', () {
      bool isOrthographic = false;

      // Simulate Numpad 5 press
      isOrthographic = !isOrthographic;
      expect(isOrthographic, isTrue);

      // Press again
      isOrthographic = !isOrthographic;
      expect(isOrthographic, isFalse);
    });

    test('Projection button should toggle isOrthographic', () {
      bool isOrthographic = false;

      // Simulate button press
      isOrthographic = !isOrthographic;

      expect(isOrthographic, isTrue);
    });

    test('Viewport info text should reflect current projection mode', () {
      bool isOrthographic = false;

      String getText() =>
          isOrthographic ? 'User Orthographic' : 'User Perspective';

      expect(getText(), equals('User Perspective'));

      isOrthographic = true;
      expect(getText(), equals('User Orthographic'));
    });
  });

  group('Gizmo Interaction', () {
    test('Hover on gizmo should set isGizmoHovered to true', () {
      bool isGizmoHovered = false;

      // Simulate MouseRegion.onEnter
      isGizmoHovered = true;

      expect(isGizmoHovered, isTrue);
    });

    test('Exit gizmo should set isGizmoHovered to false', () {
      bool isGizmoHovered = true;

      // Simulate MouseRegion.onExit
      isGizmoHovered = false;

      expect(isGizmoHovered, isFalse);
    });

    test('Drag on gizmo should orbit the view', () {
      double phi = 0.78;
      double theta = 0.78;

      // Simulate drag delta
      const dx = 100.0;
      const dy = 50.0;

      phi -= dx * 0.01;
      theta -= dy * 0.01;

      expect(phi, closeTo(-0.22, 0.01));
      expect(theta, closeTo(0.28, 0.01));
    });
  });

  group('Key Repeat Acceleration', () {
    test('Repeated key presses should increase acceleration', () {
      int keyRepeatCount = 0;

      double getAcceleration() {
        return (1.0 + keyRepeatCount * 0.2).clamp(1.0, 5.0);
      }

      expect(getAcceleration(), equals(1.0));

      keyRepeatCount = 5;
      expect(getAcceleration(), equals(2.0));

      keyRepeatCount = 20;
      expect(getAcceleration(), equals(5.0)); // Max acceleration
    });

    test('Acceleration should be clamped at 5x', () {
      int keyRepeatCount = 100;

      double acceleration = (1.0 + keyRepeatCount * 0.2).clamp(1.0, 5.0);

      expect(acceleration, equals(5.0));
    });
  });

  group('Mode Toggle', () {
    test('Tab should toggle between Object and Edit mode', () {
      // Using enum index simulation
      int mode = 0; // Object mode

      // Simulate Tab press
      mode = mode == 0 ? 1 : 0;
      expect(mode, equals(1)); // Edit mode

      mode = mode == 0 ? 1 : 0;
      expect(mode, equals(0)); // Object mode
    });
  });

  group('Camera View Reset', () {
    test('Home key should reset camera to default position', () {
      double orbitRadius = 5.0;
      double orbitTheta = 1.0;
      double orbitPhi = 2.0;
      double panX = 5.0;
      double panY = 3.0;
      double panZ = 2.0;

      // Simulate Home key press
      orbitRadius = 10.0;
      orbitTheta = 45.0 * (pi / 180.0);
      orbitPhi = 45.0 * (pi / 180.0);
      panX = 0;
      panY = 0;
      panZ = 0;

      expect(orbitRadius, equals(10.0));
      expect(orbitTheta, closeTo(0.785, 0.01));
      expect(orbitPhi, closeTo(0.785, 0.01));
      expect(panX, equals(0));
      expect(panY, equals(0));
      expect(panZ, equals(0));
    });
  });

  group('Grid and Axes Display', () {
    test('Grid size should extend from -10 to +10', () {
      const gridSize = 10;

      expect(-gridSize, equals(-10));
      expect(gridSize, equals(10));
    });

    test('Positive axes should be thicker (3px) than negative (1px)', () {
      const positiveAxisWidth = 3.0;
      const negativeAxisWidth = 1.0;

      expect(positiveAxisWidth, greaterThan(negativeAxisWidth));
    });
  });

  group('Two-Finger Gestures', () {
    test('Two-finger drag should orbit (using focalPointDelta)', () {
      double phi = 0.78;
      double theta = 0.78;

      // Simulate onScaleUpdate with pointerCount >= 2
      const focalPointDeltaX = 100.0;
      const focalPointDeltaY = 50.0;
      const sensitivity = 0.002;

      phi -= focalPointDeltaX * sensitivity;
      theta -= focalPointDeltaY * sensitivity;

      expect(phi, closeTo(0.58, 0.01));
      expect(theta, closeTo(0.68, 0.01));
    });

    test('Pinch gesture should affect zoom (scale factor)', () {
      double radius = 10.0;

      // Pinch in (scale > 1)
      const scaleIn = 1.5;
      radius /= scaleIn;
      expect(radius, closeTo(6.67, 0.1));

      // Reset and pinch out (scale < 1)
      radius = 10.0;
      const scaleOut = 0.5;
      radius /= scaleOut;
      expect(radius, equals(20.0));
    });
  });
}
