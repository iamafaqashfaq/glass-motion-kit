# Architecture and verification

## Rendering and motion

- `kinetic_physics.dart`: `SpringSimulation` helpers, normalizing drag velocity and allowing reduced-motion snaps.
- `liquid_orb.dart`: per-frame parametric paths, gradient shading, optical contours and expanding ripple rings. Drag alters shape and center; independent spring controllers return its axes.
- `chromatic_lens.dart` and `shaders/chromatic_lens.frag`: native fragment shader with procedural field, warped coordinates, chromatic edge sampling and optical highlight. Asynchronous asset loading with path-rendered fallback, resource disposal, spring release. No physically accurate background refraction claim.
- `liquid_menu.dart`: custom painter constructs the union of core, satellite circles and cubic bridge paths, with staged spring positions and discrete accessible actions.
- `prism_card.dart`: pointer coordinates control a perspective `Matrix4` and specular shaders; release/exit springs back to rest.
- `kinetic_controls.dart`, `motion_inputs.dart`, `motion_extras.dart`: original motion wrappers for tactile controls, selection, native input, PIN, range, dates, time, swipe and action affordances.
- `motion_feedback.dart`, `motion_transitions.dart`: flowing progress, orbital loader, toast, stagger, iris clipping and bottom-sheet motion.
- The original eight foundational primitives remain in separate files. The public `lib/glass_motion_kit.dart` exports each independently.

The gallery (`example/lib/lab.dart`) demonstrates the package only through its public APIs; it is not required by the library. A static code-drawn background, no remote decorative assets, and responsive tabbed sections keep the visual experience focused on interaction.

## Validation

Local test environment: Flutter 3.50.4 stable / Dart 3.14.4 on Linux. Component tests exercise callbacks, controlled state, drag springs, radial actions, focus/keyboard, input filtering, toggle, rating, overlay and navigation. Example tests exercise the old utility gallery, new desktop/mobile-size motion lab, and native fragment shader loading and gestures. All public screenshots and animation frames are actual Flutter-engine captures from widget-test execution with SDK fonts, not invented UI mockups.

The release web build is tested independently. A dependency-free Node/Chrome DevTools smoke runner (`tool/browser_smoke.mjs`) is provided for GitHub CI. The local environment restricts headless Chrome's process socket, so actual standalone browser validation must be confirmed by a successful CI run rather than inferred from widget tests. Native Android/iOS runtime, performance profiling and formal accessibility audit remain out of scope until separately verified.

The SDK's native `package:flutter/material.dart` reports migration notices under Flutter 3.50; using it maintains the no-added-package requirement. Flutter's own dependencies resolve transitively. No extra package is installed just to silence informational migration notices.

## Reproduce captures

The optional `MOTION_LAB_CAPTURE_DIR` environment variable enables export of genuine frames while running `example/test/lab_test.dart` and `example/test/shader_test.dart`. Set `FLUTTER_ROOT` to the official SDK directory so the test engine uses SDK fonts rather than the default Ahem font. Captures are excluded from tests when that variable is not set. The README reel is assembled from these actual frames with labels and cropping.
