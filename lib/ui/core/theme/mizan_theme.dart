import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';

/// High-contrast adaptive Dark & Light color tokens for Mizan.
///
/// Tuned for clear visual separation between:
/// 1. Page canvas background ([canvas])
/// 2. Card containers ([surface] / [surfaceRaised]) with crisp [borderSubtle]
/// 3. Nested inset controls & stat tiles ([surfaceInset])
/// 4. High-legibility typography & saturated icons in both Dark & Light modes.
class MizanColors {
  const MizanColors._();

  static bool isDark = true;

  // Surfaces (strong multi-layer separation)
  static Color get canvas =>
      isDark ? const Color(0xFF060A0F) : const Color(0xFFE2E8F0);
  static Color get surface =>
      isDark ? const Color(0xFF131E29) : const Color(0xFFFFFFFF);
  static Color get surfaceRaised =>
      isDark ? const Color(0xFF1B2A38) : const Color(0xFFF8FAFC);
  static Color get surfaceInset =>
      isDark ? const Color(0xFF0B121A) : const Color(0xFFE8EFF6);
  static Color get borderSubtle =>
      isDark ? const Color(0xFF2B3E52) : const Color(0xFFB6C6D8);
  static Color get borderMuted =>
      isDark ? const Color(0xFF3E556E) : const Color(0xFF94A3B8);

  // Brand Accents: Vibrant Green & Gold (WCAG AA+ contrast on both themes)
  static Color get emerald =>
      isDark ? const Color(0xFF22C55E) : const Color(0xFF15803D);
  static Color get emeraldLight =>
      isDark ? const Color(0xFF4ADE80) : const Color(0xFF166534);
  static Color get emeraldSoft =>
      isDark ? const Color(0x2B22C55E) : const Color(0x2415803D);

  static Color get gold =>
      isDark ? const Color(0xFFF59E0B) : const Color(0xFFB45309);
  static Color get goldLight =>
      isDark ? const Color(0xFFFDE047) : const Color(0xFF92400E);
  static Color get goldSoft =>
      isDark ? const Color(0x2BF59E0B) : const Color(0x24D97706);

  // Semantic Accents (vivid in dark, deep saturated in light)
  static Color get rose =>
      isDark ? const Color(0xFFFB7185) : const Color(0xFFBE123C);
  static Color get roseSoft =>
      isDark ? const Color(0x29F43F5E) : const Color(0x1FBE123C);
  static Color get teal =>
      isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
  static Color get sky =>
      isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1);
  static Color get amber =>
      isDark ? const Color(0xFFFB923C) : const Color(0xFFC2410C);
  static Color get championPurple =>
      isDark ? const Color(0xFFD8B4FE) : const Color(0xFF6B21A8);
  static Color get bronze =>
      isDark ? const Color(0xFFF0A678) : const Color(0xFF7C2D12);
  static Color get silver =>
      isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155);

  // Text (crisp high-contrast hierarchy — zero washed-out grays)
  static Color get textPrimary =>
      isDark ? const Color(0xFFFFFFFF) : const Color(0xFF020617);
  static Color get textSecondary =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  static Color get textMuted =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

  // High-contrast foreground on solid emerald / gold / sky buttons
  static Color get onAccent =>
      isDark ? const Color(0xFF060A0F) : Colors.white;

  // Adaptive Hero Card Gradients (clear visual pop over canvas)
  static List<Color> get leaderHeroGradient => isDark
      ? const [Color(0xFF28210E), Color(0xFF141F2B)]
      : const [Color(0xFFFDE68A), Color(0xFFFFFBEB)];

  static List<Color> get caloriesHeroGradient => isDark
      ? const [Color(0xFF0E2B20), Color(0xFF131E29)]
      : const [Color(0xFFBBF7D0), Color(0xFFF0FDF4)];

  static List<Color> get walletHeroGradient => isDark
      ? const [Color(0xFF28193D), Color(0xFF141F2B)]
      : const [Color(0xFFE9D5FF), Color(0xFFFAF5FF)];
}

class TierPalette {
  const TierPalette({
    required this.foreground,
    required this.border,
    required this.background,
    required this.bar,
  });

  final Color foreground;
  final Color border;
  final Color background;
  final Color bar;

  static TierPalette forTier(BadgeTier tier) {
    if (MizanColors.isDark) {
      return switch (tier) {
        BadgeTier.bronze => const TierPalette(
            foreground: Color(0xFFF0A678),
            border: Color(0xB3CD7F4F),
            background: Color(0xFF261A13),
            bar: Color(0xFFDF8D5B),
          ),
        BadgeTier.silver => const TierPalette(
            foreground: Color(0xFFE2E8F0),
            border: Color(0xB394A3B8),
            background: Color(0xFF1B242E),
            bar: Color(0xFFE2E8F0),
          ),
        BadgeTier.gold => const TierPalette(
            foreground: Color(0xFFFDE047),
            border: Color(0xB3F59E0B),
            background: Color(0xFF241E0F),
            bar: Color(0xFFF59E0B),
          ),
        BadgeTier.champion => const TierPalette(
            foreground: Color(0xFFF3E8FF),
            border: Color(0xCC9333EA),
            background: Color(0xFF281A38),
            bar: Color(0xFFC084FC),
          ),
      };
    }

    // Light Mode Tier Palettes (bold contrast & crisp borders)
    return switch (tier) {
      BadgeTier.bronze => const TierPalette(
          foreground: Color(0xFF7C2D12),
          border: Color(0xFFB45309),
          background: Color(0xFFFFEDD5),
          bar: Color(0xFF9A3412),
        ),
      BadgeTier.silver => const TierPalette(
          foreground: Color(0xFF1E293B),
          border: Color(0xFF64748B),
          background: Color(0xFFE2E8F0),
          bar: Color(0xFF475569),
        ),
      BadgeTier.gold => const TierPalette(
          foreground: Color(0xFF92400E),
          border: Color(0xFFD97706),
          background: Color(0xFFFEF3C7),
          bar: Color(0xFFB45309),
        ),
      BadgeTier.champion => const TierPalette(
          foreground: Color(0xFF581C87),
          border: Color(0xFF7E22CE),
          background: Color(0xFFF3E8FF),
          bar: Color(0xFF6B21A8),
        ),
    };
  }
}

class MizanTheme {
  const MizanTheme._();

  static const List<FontFeature> tabularNumbers = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData buildTheme({required bool isDark}) {
    MizanColors.isDark = isDark;

    final colorScheme = isDark
        ? const ColorScheme.dark(
            primary: Color(0xFF22C55E),
            onPrimary: Color(0xFF060A0F),
            secondary: Color(0xFFF59E0B),
            onSecondary: Color(0xFF060A0F),
            surface: Color(0xFF131E29),
            onSurface: Color(0xFFFFFFFF),
            error: Color(0xFFFB7185),
            onError: Color(0xFF060A0F),
            outline: Color(0xFF2B3E52),
          )
        : const ColorScheme.light(
            primary: Color(0xFF15803D),
            onPrimary: Colors.white,
            secondary: Color(0xFFB45309),
            onSecondary: Colors.white,
            surface: Color(0xFFFFFFFF),
            onSurface: Color(0xFF020617),
            error: Color(0xFFBE123C),
            onError: Colors.white,
            outline: Color(0xFFB6C6D8),
          );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MizanColors.canvas,
      canvasColor: MizanColors.canvas,
      cardColor: MizanColors.surface,
      dividerColor: MizanColors.borderSubtle,
      iconTheme: IconThemeData(color: MizanColors.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: MizanColors.surface,
        foregroundColor: MizanColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: MizanColors.borderSubtle, width: 1.2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: MizanColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: MizanColors.emeraldSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected
                ? MizanColors.emeraldLight
                : MizanColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? MizanColors.emeraldLight
                : MizanColors.textSecondary,
            size: 23,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MizanColors.surfaceInset,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: MizanColors.borderSubtle, width: 1.3),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: MizanColors.borderSubtle, width: 1.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: MizanColors.emerald, width: 1.8),
        ),
        hintStyle: TextStyle(color: MizanColors.textMuted, fontSize: 13),
        labelStyle: TextStyle(
          color: MizanColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MizanColors.emerald,
          foregroundColor: isDark ? const Color(0xFF060A0F) : Colors.white,
          elevation: isDark ? 0 : 1,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MizanColors.textPrimary,
          side: BorderSide(color: MizanColors.borderMuted, width: 1.3),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MizanColors.surfaceInset,
        selectedColor: MizanColors.emeraldSoft,
        side: BorderSide(color: MizanColors.borderSubtle, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          color: MizanColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: MizanColors.surfaceInset,
          selectedBackgroundColor: MizanColors.emeraldSoft,
          selectedForegroundColor: MizanColors.emeraldLight,
          foregroundColor: MizanColors.textSecondary,
          side: BorderSide(color: MizanColors.borderSubtle, width: 1.2),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: MizanColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: MizanColors.borderSubtle, width: 1.2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MizanColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: MizanColors.borderSubtle, width: 1.3),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF1B2A38)
            : const Color(0xFF0F172A),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: MizanColors.emerald, width: 1.1),
        ),
      ),
    );
  }

  static ThemeData buildDarkTheme() => buildTheme(isDark: true);
  static ThemeData buildLightTheme() => buildTheme(isDark: false);
}
