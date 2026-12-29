# Contributing

Issues and pull requests are welcome after public release. Please keep changes small and reusable. New components should use the Flutter SDK only, document the public API, include accessibility and reduced-motion behavior, and have widget tests for interaction and state changes. Do not add unrelated dependencies, external image assets, confidential data, or platform-specific APIs without discussion.

Run `dart format lib test example/lib example/test`, `flutter analyze --no-fatal-infos lib test`, and `flutter test` from the root. From `example/`, run `flutter analyze --no-fatal-infos lib test`, `flutter test`, and `flutter build web --release --no-web-resources-cdn` before submitting a change. The current SDK retains native `package:flutter/material.dart`; the analyzer emits informational migration notices in Flutter 3.50, which are documented rather than adding another package. Tests should remain green.
