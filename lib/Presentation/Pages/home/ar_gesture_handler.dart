import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Tracks the current state of an AR model's transform (position, scale, rotation).
class ARModelTransform {
  /// Position as [x, y, z]
  List<double> position;

  /// Scale as [x, y, z]
  List<double> scale;

  /// Rotation (Euler angles) as [pitch, yaw, roll] in degrees
  List<double> rotation;

  ARModelTransform({
    required this.position,
    required this.scale,
    required this.rotation,
  });

  /// Copy with optional overrides.
  ARModelTransform copyWith({
    List<double>? position,
    List<double>? scale,
    List<double>? rotation,
  }) => ARModelTransform(
    position: position ?? this.position,
    scale: scale ?? this.scale,
    rotation: rotation ?? this.rotation,
  );

  /// Convert to a map suitable for AR node updates.
  Map<String, dynamic> toNodeSpec() => {
    'position': position,
    'scale': scale,
    'rotation': rotation,
  };
}

/// Gesture state for handling multi-touch interactions.
class ARGestureState {
  /// Scale factor from initial pinch.
  double pinchScale = 1.0;

  /// Drag offset from initial touch.
  Offset dragOffset = Offset.zero;

  /// Initial distance between two fingers (for pinch detection).
  double initialPinchDistance = 0.0;

  /// Rotation angle in degrees from two-finger rotation.
  double rotationAngle = 0.0;

  void reset() {
    pinchScale = 1.0;
    dragOffset = Offset.zero;
    initialPinchDistance = 0.0;
    rotationAngle = 0.0;
  }
}

/// Provides utilities for handling multi-touch AR interactions.
class ARGestureHandler {
  /// Calculate distance between two points.
  static double distance(Offset a, Offset b) {
    final dx = a.dx - b.dx;
    final dy = a.dy - b.dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Calculate angle between two points in degrees.
  static double angle(Offset a, Offset b) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    return (math.atan2(dy, dx) * 180) / math.pi;
  }

  /// Update scale from pinch gesture.
  static void updatePinchScale(
    PointerEvent event,
    ARGestureState state,
    List<PointerEvent> activePointers,
  ) {
    if (activePointers.length == 2) {
      final p1 = activePointers[0].position;
      final p2 = activePointers[1].position;
      final currentDistance = distance(p1, p2);

      if (state.initialPinchDistance == 0.0) {
        state.initialPinchDistance = currentDistance;
      } else if (state.initialPinchDistance > 0) {
        state.pinchScale = currentDistance / state.initialPinchDistance;
      }
    }
  }

  /// Update rotation from two-finger rotation gesture.
  static void updateRotation(
    ARGestureState state,
    List<PointerEvent> activePointers,
  ) {
    if (activePointers.length == 2) {
      final p1 = activePointers[0].position;
      final p2 = activePointers[1].position;
      state.rotationAngle = angle(p1, p2);
    }
  }

  /// Map screen-space drag to world-space movement (simplified).
  /// Assumes drag is projected onto the XZ plane at a fixed distance from camera.
  static Offset screenToWorldDrag(Offset screenDelta) {
    // Scale screen movement to world space (adjust sensitivity as needed)
    const dragSensitivity = 0.001;
    return Offset(
      screenDelta.dx * dragSensitivity,
      -screenDelta.dy * dragSensitivity, // invert Y since screen Y is down
    );
  }
}

/// Widget that wraps the ARView and provides gesture handling overlay.
class ARGestureOverlay extends StatefulWidget {
  /// Called when a tap is detected on the AR view.
  final void Function(TapUpDetails) onARViewTap;

  /// Called when dragging is detected with the current offset.
  final void Function(DragUpdateDetails) onARViewDrag;

  /// Called when a pinch is detected with the scale factor.
  final void Function(double scale) onARViewPinch;

  /// Called when two-finger rotation is detected.
  final void Function(double angle) onARViewRotate;

  /// Child widget (typically the ARView or stacked content).
  final Widget child;

  const ARGestureOverlay({
    required this.child,
    required this.onARViewTap,
    required this.onARViewDrag,
    required this.onARViewPinch,
    required this.onARViewRotate,
  });

  @override
  State<ARGestureOverlay> createState() => _ARGestureOverlayState();
}

class _ARGestureOverlayState extends State<ARGestureOverlay> {
  final ARGestureState _state = ARGestureState();
  final List<PointerEvent> _activePointers = [];
  late Offset _lastDragPosition;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (PointerDownEvent event) {
        _activePointers.add(event);
        _lastDragPosition = event.position;
      },
      onPointerMove: (PointerMoveEvent event) {
        // Update or add pointer
        final index = _activePointers.indexWhere(
          (p) => p.pointer == event.pointer,
        );
        if (index >= 0) {
          _activePointers[index] = event;
        } else {
          _activePointers.add(event);
        }

        // Handle multi-touch gestures
        if (_activePointers.length == 1) {
          // Single drag
          final delta = event.position - _lastDragPosition;
          widget.onARViewDrag(
            DragUpdateDetails(
              globalPosition: event.position,
              delta: delta,
              primaryDelta: delta.distance,
            ),
          );
        } else if (_activePointers.length == 2) {
          // Pinch scale
          ARGestureHandler.updatePinchScale(event, _state, _activePointers);
          widget.onARViewPinch(_state.pinchScale);

          // Two-finger rotation
          ARGestureHandler.updateRotation(_state, _activePointers);
          widget.onARViewRotate(_state.rotationAngle);
        }

        _lastDragPosition = event.position;
      },
      onPointerUp: (PointerUpEvent event) {
        _activePointers.removeWhere((p) => p.pointer == event.pointer);

        // Reset gesture state when all pointers are up
        if (_activePointers.isEmpty) {
          _state.reset();
        }
      },
      child: GestureDetector(onTapUp: widget.onARViewTap, child: widget.child),
    );
  }
}
