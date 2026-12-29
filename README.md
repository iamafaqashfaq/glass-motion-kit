# Glass Motion Kit / Motion Lab

**Motion as a material.** A reusable, zero-added-dependency Flutter animation toolkit and interactive showcase, inspired by modern glass interfaces but entirely original. The components use Flutter/Dart's own rendering, framework, physics and animation APIs. No third-party widget, animation or shader packages are required.

![Motion Lab — actual Flutter-rendered gallery](docs/images/lab-hero.jpg)

## Watch it move

![Motion Lab animation reel — captured from the running Flutter widget tree](docs/images/motion-reel.gif)

[Download the full motion reel (MP4)](docs/images/motion-reel.mp4) · [Architecture and validation](docs/architecture.md) · [Contributing](CONTRIBUTING.md)

## What is inside?

The example is a real package consumer, organized into four categories: signature motion, inputs, feedback and everyday utility controls. Each component is independently reusable.

| Category | Components |
|---|---|
| **Signature motion** | `LiquidGlassOrb` — drag deformation, spring recoil, ripple; `ChromaticLens` — procedural optical distortion via native GLSL runtime effect; `PrismCard` — touch/hover perspective and specular light; `LiquidRadialMenu` — liquid shape union, staged satellites; `MagneticButton` — press/hover attraction and spring rebound; `MorphingFab` — expanding icon-to-label shape |
| **Text & form inputs** | `GlassTextInput` — native text, search, password, multiline; `GlassSelect<T>` — expandable menu; `MotionPinInput` — numeric entry with animated progress; `MotionDateField`, `MotionTimeField` — localized pickers; `MotionStepper` — animated number input |
| **Selection & precision** | `MotionCheckbox` — drawn tick; `MotionRadio<T>` — spring selection ring; `LiquidToggle` — stretching thumb; `MotionChoiceChip` — animated selection; `MotionSlider`, `MotionRangeSlider` — continuous and range values; `MotionRating` — elastic stars |
| **Feedback & transitions** | `LiquidProgress` — animated flowing fill; `OrbitLoader` — controlled orbital loading; `MotionToast` — enter/exit notification; `MotionStagger` — staggered list entry; `MotionSwipeTile` — swipe-to-reveal; `IrisPageRoute` — circular reveal route; `showGlassMotionSheet` — glass modal with spring entrance |
| **Foundations** | `GlassSurface`, `MotionGlassButton`, `ExpandableGlassCard`, `GlassSegmentedControl<T>`, `MotionReveal`, `GlassSwitch`, `MotionCounter`, `GlassDock`; `MotionSpring` tunable physics presets |

<details>
<summary>Gallery screenshots (inputs, feedback, mobile, light theme)</summary>

![Input controls](docs/images/lab-inputs.jpg)
![Feedback and transitions](docs/images/lab-feedback.jpg)
<img src="docs/images/lab-mobile.jpg" alt="Mobile layout" width="320">
![Light theme](docs/images/lab-light.jpg)

</details>

## Quick start

Clone this repository and add the package by path during development:

```yaml
dependencies:
  flutter:
    sdk: flutter
  glass_motion_kit:
    path: ../glass_motion_kit
```

```dart
import 'package:flutter/material.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

class MotionExample extends StatefulWidget {
  const MotionExample({super.key});
  @override
  State<MotionExample> createState() => _MotionExampleState();
}

class _MotionExampleState extends State<MotionExample> {
  bool enabled = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const LiquidGlassOrb(size: 240),
      LiquidToggle(value: enabled,
        onChanged: (next) => setState(() => enabled = next)),
      PrismCard(child: const Center(child: Text('Drag to tilt')),
        accent: const Color(0xffa599ff)),
    ],
  );
}
```

**Controlled state:** host applications own values, selections and navigation; the widget handles the animation and emits a callback. `MotionSpring` provides tunable mass, stiffness and damping. The library respects `MediaQuery.disableAnimations` for accessible reduced-motion behavior.

### Run the gallery

```bash
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter run -d chrome
flutter build web --release --no-web-resources-cdn
```

### GPU lens

`ChromaticLens` uses an original Flutter runtime fragment program (`shaders/chromatic_lens.frag`) with a procedural pattern, warped sampling, chromatic edge color, Fresnel-like rim and spring input. There are no external images. This is a stylized optical simulation, not physically accurate refraction of the widgets behind it. A path-painted orb is the fallback if the shader cannot load on a platform.

### Engineering notes

- No added third-party Dart dependencies. The Flutter SDK resolves its normal transitive packages.
- Native `TextField`, `InkWell`, sliders, `Dismissible`, and calendar/time pickers preserve familiar framework semantics while surrounding them with custom animation. This library is not a formal accessibility audit; check real assistive technology, contrast and platform behavior for production.
- Blur is a bounded backdrop effect, not magic. Use `blur: 0` in dense lists and profile on your target device.
- No always-running animation unless intentionally enabled (e.g., `OrbitLoader(active: true)`). Controllers and shader instances are disposed.
- This is an **AI-assisted, independent portfolio** library, not an employer deliverable and not an official Apple product. No employer data, copied UI kits or external design assets.

MIT license. Issues and improvements welcome after publication.
