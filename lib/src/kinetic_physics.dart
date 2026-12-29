import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

/// Tunable spring presets measured in logical animation units.
class MotionSpring {
  const MotionSpring({this.mass = 1, this.stiffness = 230, this.damping = 17});
  final double mass, stiffness, damping;
  static const playful = MotionSpring(stiffness: 190, damping: 12);
  static const snappy = MotionSpring(stiffness: 360, damping: 23);
  SpringDescription get description =>
      SpringDescription(mass: mass, stiffness: stiffness, damping: damping);
  void drive(AnimationController controller, double target,
      {double velocity = 0, bool reduced = false}) {
    if (reduced) {
      controller.stop();
      controller.value = target;
      return;
    }
    controller.animateWith(SpringSimulation(description, controller.value,
        target, velocity.clamp(-20, 20).toDouble()));
  }

  static double clamp(double v, double min, double max) =>
      math.max(min, math.min(max, v));
}
