import 'package:flutter/material.dart';

/// Design tokens. Widgets read colors from [ColorScheme] / [ForgeColors]
/// instead of these constants so a light theme can be added later.
abstract final class ForgeTokens {
  static const background = Color(0xFF101817);
  static const surface = Color(0xFF1B2723);
  static const surfaceHigh = Color(0xFF243330);
  static const outline = Color(0xFF34453F);
  static const accent = Color(0xFFA3E635);
  static const onAccent = Color(0xFF14200A);
  static const textPrimary = Color(0xFFF4F7F5);
  static const textSecondary = Color(0xFF9AA8A0);
  static const warning = Color(0xFFE9B44C);
  static const error = Color(0xFFE56D6D);

  static const space1 = 4.0;
  static const space2 = 8.0;
  static const space3 = 12.0;
  static const space4 = 16.0;
  static const space5 = 24.0;
  static const space6 = 32.0;

  static const radiusCard = 14.0;
  static const radiusChip = 8.0;

  /// Minimum touch target recommended by Android accessibility guidelines.
  static const minTouchTarget = 48.0;
}

/// Semantic colors not covered by [ColorScheme].
@immutable
class ForgeColors extends ThemeExtension<ForgeColors> {
  const ForgeColors({
    required this.warning,
    required this.textSecondary,
    required this.surfaceHigh,
  });

  final Color warning;
  final Color textSecondary;
  final Color surfaceHigh;

  static ForgeColors of(BuildContext context) =>
      Theme.of(context).extension<ForgeColors>()!;

  @override
  ForgeColors copyWith({
    Color? warning,
    Color? textSecondary,
    Color? surfaceHigh,
  }) =>
      ForgeColors(
        warning: warning ?? this.warning,
        textSecondary: textSecondary ?? this.textSecondary,
        surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      );

  @override
  ForgeColors lerp(ForgeColors? other, double t) {
    if (other == null) return this;
    return ForgeColors(
      warning: Color.lerp(warning, other.warning, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
    );
  }
}
