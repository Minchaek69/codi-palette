// 화면 스타일 2가지의 색 · 모양을 정하는 곳. 옷 색이 주인공이 되도록 화면은 채도를 낮췄다.
//   색 띠(band)  — 회녹색 바탕, 옷 색을 넓은 띠로
//   옷장(closet) — 회청색 바탕, 옷 모양을 그 옷 색으로
import 'package:flutter/material.dart';

import '../viewmodels/settings_view_model.dart';

const _ink = Color(0xFF2D3133);

ThemeData buildAppTheme(AppStyle style) {
  final (bg, card, muted, accent) = switch (style) {
    AppStyle.band => (
      const Color(0xFFE6E9E5),
      const Color(0xFFF4F6F3),
      const Color(0xFFD5DAD4),
      const Color(0xFF535F57),
    ),
    AppStyle.closet => (
      const Color(0xFFE4E7EA),
      const Color(0xFFF4F6F7),
      const Color(0xFFD3D8DD),
      const Color(0xFF55616C),
    ),
  };

  final scheme = ColorScheme.fromSeed(seedColor: accent).copyWith(
    primary: accent,
    onPrimary: Colors.white,
    primaryContainer: accent,
    onPrimaryContainer: Colors.white,
    secondaryContainer: muted,
    onSecondaryContainer: _ink,
    surface: bg,
    onSurface: _ink,
    onSurfaceVariant: const Color(0xFF565D61),
    surfaceContainerLow: card,
    surfaceContainerHighest: muted,
    outline: const Color(0xFF858C90),
    outlineVariant: muted,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;
  const pill = StadiumBorder();
  const buttonSize = Size(64, 52);

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: _ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        color: _ink,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: bg),
    dividerTheme: DividerThemeData(color: muted),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      side: BorderSide.none,
      shape: pill,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      highlightElevation: 0,
      shape: pill,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, shape: pill),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: pill),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: muted,
        selectedBackgroundColor: card,
        foregroundColor: _ink,
        selectedForegroundColor: _ink,
        side: BorderSide(color: muted, width: 3),
        shape: pill,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      // 밑줄형 테두리를 쓰면 위로 올라간 라벨이 칸 안에 들어온다
      border: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
