import 'package:flutter/painting.dart';

/// Approved GAARSI brand colours (see docs/02-brand-identity-design-system.md).
abstract final class GaarsiColors {
  /// Deep Navy Blue: structure (navigation, headers, selected states).
  static const navy = Color(0xFF172554);

  /// Vibrant Orange: action and motion. Fills only; text on orange must be navy.
  static const orange = Color(0xFFFF8A24);

  static const white = Color(0xFFFFFFFF);

  /// Orange-toned text on white (5.53:1). Never use [orange] for text on white.
  static const orangeText = Color(0xFF9E5616);

  static const slate50 = Color(0xFFF8FAFC);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate600 = Color(0xFF475569);
  static const slate900 = Color(0xFF0F172A);

  static const success = Color(0xFF15803D);
  static const error = Color(0xFFB91C1C);
}
