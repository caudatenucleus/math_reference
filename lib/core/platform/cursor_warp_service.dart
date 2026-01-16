import 'package:flutter/services.dart';
import 'dart:io' show Platform;

/// Service for warping the mouse cursor to a specific position.
/// Currently only supported on Linux (X11).
class CursorWarpService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.cursor_warp',
  );

  /// Whether cursor warping is supported on this platform.
  static bool get isSupported => Platform.isLinux;

  /// Warp the cursor to the specified screen coordinates.
  /// Only works on Linux with X11.
  static Future<bool> warpCursor(double x, double y) async {
    if (!isSupported) return false;

    try {
      final result = await _channel.invokeMethod('warpCursor', {
        'x': x.toInt(),
        'y': y.toInt(),
      });
      return result == true;
    } catch (e) {
      // Platform channel not available or call failed
      return false;
    }
  }

  /// Warp cursor if it's outside the given bounds, wrapping to opposite edge.
  /// Returns the new cursor position if warped, null otherwise.
  static Future<Offset?> warpIfOutOfBounds({
    required Offset cursorPos,
    required Offset viewportOrigin, // Global offset of viewport
    required Size viewportSize,
  }) async {
    if (!isSupported) return null;

    final left = viewportOrigin.dx;
    final right = viewportOrigin.dx + viewportSize.width;
    final top = viewportOrigin.dy;
    final bottom = viewportOrigin.dy + viewportSize.height;

    double newX = cursorPos.dx;
    double newY = cursorPos.dy;
    bool needsWarp = false;

    // Horizontal wrapping
    if (cursorPos.dx < left) {
      newX = right - 10;
      needsWarp = true;
    } else if (cursorPos.dx > right) {
      newX = left + 10;
      needsWarp = true;
    }

    // Vertical wrapping
    if (cursorPos.dy < top) {
      newY = bottom - 10;
      needsWarp = true;
    } else if (cursorPos.dy > bottom) {
      newY = top + 10;
      needsWarp = true;
    }

    if (needsWarp) {
      final success = await warpCursor(newX, newY);
      if (success) {
        return Offset(newX, newY);
      }
    }

    return null;
  }
}
