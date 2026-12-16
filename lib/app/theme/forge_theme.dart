import 'package:flutter/material.dart';

import 'forge_tokens.dart';

abstract final class ForgeTheme {
  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: ForgeTokens.accent,
      onPrimary: ForgeTokens.onAccent,
      secondary: ForgeTokens.accent,
      onSecondary: ForgeTokens.onAccent,
      error: ForgeTokens.error,
      onError: ForgeTokens.background,
      surface: ForgeTokens.background,
      onSurface: ForgeTokens.textPrimary,
      onSurfaceVariant: ForgeTokens.textSecondary,
      surfaceContainerLowest: ForgeTokens.background,
      surfaceContainerLow: ForgeTokens.surface,
      surfaceContainer: ForgeTokens.surface,
      surfaceContainerHigh: ForgeTokens.surfaceHigh,
      surfaceContainerHighest: ForgeTokens.surfaceHigh,
      outline: ForgeTokens.outline,
      outlineVariant: ForgeTokens.outline,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ForgeTokens.background,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );

    final text = base.textTheme.apply(
      bodyColor: ForgeTokens.textPrimary,
      displayColor: ForgeTokens.textPrimary,
    );

    return base.copyWith(
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelSmall: text.labelSmall?.copyWith(
          color: ForgeTokens.textSecondary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
      extensions: const [
        ForgeColors(
          warning: ForgeTokens.warning,
          textSecondary: ForgeTokens.textSecondary,
          surfaceHigh: ForgeTokens.surfaceHigh,
        ),
      ],
      appBarTheme: const AppBarTheme(
        backgroundColor: ForgeTokens.background,
        foregroundColor: ForgeTokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: ForgeTokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ForgeTokens.radiusCard),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ForgeTokens.surface,
        indicatorColor: ForgeTokens.accent.withValues(alpha: 0.18),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? ForgeTokens.accent
                : ForgeTokens.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? ForgeTokens.textPrimary
                : ForgeTokens.textSecondary,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ForgeTokens.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
          borderSide: const BorderSide(color: ForgeTokens.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
          borderSide: const BorderSide(color: ForgeTokens.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
          borderSide: const BorderSide(color: ForgeTokens.accent, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, ForgeTokens.minTouchTarget + 4),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, ForgeTokens.minTouchTarget),
          foregroundColor: ForgeTokens.textPrimary,
          side: const BorderSide(color: ForgeTokens.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: ForgeTokens.surface,
        selectedColor: ForgeTokens.accent.withValues(alpha: 0.2),
        side: const BorderSide(color: ForgeTokens.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ForgeTokens.radiusChip),
        ),
      ),
      dividerTheme: const DividerThemeData(color: ForgeTokens.outline),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: ForgeTokens.accent,
        linearTrackColor: ForgeTokens.surfaceHigh,
      ),
    );
  }
}
