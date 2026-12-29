import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'kinetic_physics.dart';
import 'liquid_orb.dart';

/// An SDK fragment-shader lens. It warps a procedural background and computes
/// spectral highlights and edge glow; no images or third-party shader package.
/// This is stylized optical simulation, not a capture of the scene behind it.
class ChromaticLens extends StatefulWidget {
  const ChromaticLens({super.key, this.size = 280, this.onShaderReady});
  final double size;
  final ValueChanged<bool>? onShaderReady;
  @override
  State<ChromaticLens> createState() => _ChromaticLensState();
}

class _ChromaticLensState extends State<ChromaticLens>
    with TickerProviderStateMixin {
  ui.FragmentShader? shader;
  bool failed = false;
  late final x = AnimationController.unbounded(vsync: this);
  late final y = AnimationController.unbounded(vsync: this);
  late final phase = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000), value: 1);
  bool reduced = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      ui.FragmentProgram program;
      try {
        program = await ui.FragmentProgram.fromAsset(
            'packages/glass_motion_kit/shaders/chromatic_lens.frag');
      } catch (_) {
        program =
            await ui.FragmentProgram.fromAsset('shaders/chromatic_lens.frag');
      }
      if (!mounted) return;
      setState(() => shader = program.fragmentShader());
      widget.onShaderReady?.call(true);
    } catch (_) {
      if (mounted) {
        setState(() => failed = true);
        widget.onShaderReady?.call(false);
      }
    }
  }

  void release([Velocity v = Velocity.zero]) {
    MotionSpring.playful.drive(x, 0,
        velocity: v.pixelsPerSecond.dx / widget.size, reduced: reduced);
    MotionSpring.playful.drive(y, 0,
        velocity: v.pixelsPerSecond.dy / widget.size, reduced: reduced);
  }

  @override
  void dispose() {
    shader?.dispose();
    x.dispose();
    y.dispose();
    phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (shader == null)
      return SizedBox.square(
          dimension: widget.size,
          child: LiquidGlassOrb(
              size: widget.size,
              label: failed
                  ? 'Shader unavailable; drag the painted fallback'
                  : 'Loading shader; drag the lens'));
    return Semantics(
        button: true,
        label: 'Drag or tap chromatic shader lens',
        onTap: () {
          if (!reduced) phase.forward(from: 0);
        },
        child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (!reduced) phase.forward(from: 0);
            },
            onPanStart: (_) {
              x.stop();
              y.stop();
            },
            onPanUpdate: (e) {
              x.value = MotionSpring.clamp(
                  x.value + e.delta.dx / widget.size, -.18, .18);
              y.value = MotionSpring.clamp(
                  y.value + e.delta.dy / widget.size, -.18, .18);
            },
            onPanEnd: (v) => release(v.velocity),
            onPanCancel: release,
            child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: SizedBox.square(
                    dimension: widget.size,
                    child: AnimatedBuilder(
                        animation: Listenable.merge([x, y, phase]),
                        builder: (c, _) => CustomPaint(
                            painter: _LensPainter(shader!,
                                Offset(x.value, y.value), phase.value)))))));
  }
}

class _LensPainter extends CustomPainter {
  const _LensPainter(this.shader, this.offset, this.phase);
  final ui.FragmentShader shader;
  final Offset offset;
  final double phase;
  @override
  void paint(Canvas c, Size s) {
    shader
      ..setFloat(0, s.width)
      ..setFloat(1, s.height)
      ..setFloat(2, offset.dx)
      ..setFloat(3, offset.dy)
      ..setFloat(4, phase);
    c.drawRect(Offset.zero & s, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_LensPainter o) =>
      offset != o.offset || phase != o.phase || shader != o.shader;
}
