// 화면의 색 · 글자 · 모양을 정하는 곳. 바탕은 거의 흰색, 글자와 버튼은 먹색 하나로 두고
// 색은 옷과 사진에만 남긴다 → 채도가 낮아도 옷이 또렷하게 보인다.
//   색 띠(band)    — 흰 바탕, 옷 색을 면으로
//   옷 그림(closet) — 옅은 회색 바탕에 흰 카드, 옷 모양을 그 옷 색으로
import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../viewmodels/settings_view_model.dart';

const _ink = Color(0xFF141518);

/// 날씨 카드 바탕 — 추우면 옅은 하늘빛, 더우면 옅은 살구빛, 비 · 눈이면 옅은 보랏빛
List<Color> weatherTint(DayWeather w) => w.isWet
    ? const [Color(0xFFE6E5F1), Color(0xFFF1F0F6)]
    : w.feels >= 18
    ? const [Color(0xFFF8E9DF), Color(0xFFFAF4EC)]
    : const [Color(0xFFDFE8F3), Color(0xFFF0F2F8)];

/// 화면 좌우 여백 — 넓은 창에서는 내용을 가운데 640px로 모은다
double sideOf(BuildContext context) {
  final side = (MediaQuery.sizeOf(context).width - 640) / 2;
  return side > 16 ? side : 16;
}

ThemeData buildAppTheme(AppStyle style) {
  final (bg, card, muted) = switch (style) {
    AppStyle.band => (
      Colors.white,
      const Color(0xFFF5F5F4),
      const Color(0xFFEAEAE9),
    ),
    AppStyle.closet => (
      const Color(0xFFF2F3F5),
      Colors.white,
      const Color(0xFFE3E5E9),
    ),
  };

  final scheme = ColorScheme.fromSeed(seedColor: _ink).copyWith(
    primary: _ink,
    onPrimary: Colors.white,
    primaryContainer: _ink,
    onPrimaryContainer: Colors.white,
    secondaryContainer: muted,
    onSecondaryContainer: _ink,
    surface: bg,
    onSurface: _ink,
    onSurfaceVariant: const Color(0xFF63666D),
    surfaceContainerLow: card,
    surfaceContainer: bg,
    surfaceContainerHigh: bg,
    surfaceContainerHighest: muted,
    surfaceTint: Colors.transparent,
    outline: const Color(0xFF8A8D94),
    outlineVariant: muted,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;
  const pill = StadiumBorder();

  TextStyle? tight(TextStyle? s, double size, FontWeight w) => s?.copyWith(
    fontSize: size,
    fontWeight: w,
    letterSpacing: -size * 0.03,
    height: 1.2,
  );
  // 고른 칩은 먹색 바탕에 흰 글자
  Color onChip(Set<WidgetState> s) =>
      s.contains(WidgetState.selected) ? Colors.white : _ink;

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    textTheme: text.copyWith(
      displaySmall: tight(text.displaySmall, 46, FontWeight.w600),
      headlineMedium: tight(text.headlineMedium, 30, FontWeight.w700),
      titleLarge: tight(text.titleLarge, 22, FontWeight.w700),
      titleMedium: tight(text.titleMedium, 16, FontWeight.w600),
      titleSmall: tight(text.titleSmall, 14, FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: _ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      toolbarHeight: 64,
      titleTextStyle: tight(
        const TextStyle(color: _ink),
        28,
        FontWeight.w700,
      )?.apply(fontFamily: text.titleLarge?.fontFamily),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: bg),
    dividerTheme: DividerThemeData(color: muted),
    // 아래 탭: 알약 표시 없이 아이콘이 채워지는 것으로 지금 화면을 알린다
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bg,
      elevation: 0,
      height: 66,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 25,
          color: s.contains(WidgetState.selected) ? _ink : scheme.outline,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected)
              ? _ink
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? _ink : card,
      ),
      labelStyle: TextStyle(
        color: WidgetStateColor.resolveWith(onChip),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      checkmarkColor: Colors.white,
      showCheckmark: false,
      side: BorderSide.none,
      shape: pill,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 0,
      hoverElevation: 0,
      focusElevation: 0,
      highlightElevation: 0,
      shape: pill,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: pill,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: pill,
        side: BorderSide(color: scheme.outlineVariant, width: 1.5),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: muted,
        selectedBackgroundColor: Colors.white,
        foregroundColor: scheme.onSurfaceVariant,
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
