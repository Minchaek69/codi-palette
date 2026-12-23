// 화면의 색 · 글자 · 모양을 정하는 곳. 매장 진열대처럼 바탕은 비우고 옷만 또렷하게 둔다.
// 바탕은 어느 탭이나 같은 옅은 종이색, 글자와 버튼은 먹색 하나 → 화면에서 색을 가진 것은 옷뿐이다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/weather.dart';

const inkColor = Color(0xFF22252C);

/// 바탕색 — 날씨만 아주 옅게 비친다
abstract final class Paper {
  static const mist = Color(0xFFF1F3F5); // 오늘 (추운 날) · 기본
  static const rain = Color(0xFFECEEF2); // 비 · 눈
  static const warm = Color(0xFFF8F2EF); // 더운 날
  static const plain = Color(0xFFF5F4F1); // 옷장 · 일정 · 쇼핑과 그 안의 화면
  static const night = Color(0xFF17181B); // 영감
}

/// 오늘 화면의 바탕 — 추우면 푸른 기, 더우면 따뜻한 기, 비 · 눈이면 조금 어둡게
Color weatherPaper(DayWeather w) => w.isWet
    ? Paper.rain
    : w.feels >= 18
    ? Paper.warm
    : Paper.mist;

/// 화면 좌우 여백 — 넓은 창에서는 내용을 가운데 640px로 모은다
double sideOf(BuildContext context) {
  final side = (MediaQuery.sizeOf(context).width - 640) / 2;
  return side > 16 ? side : 16;
}

/// 목록 맨 아래 여백 — 아래 탭에 마지막 줄이 가리지 않게
double bottomOf(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + 24;

ThemeData buildAppTheme() {
  const bg = Paper.mist, card = Colors.white, muted = Color(0xFFE6E8EC);

  final scheme = ColorScheme.fromSeed(seedColor: inkColor).copyWith(
    primary: inkColor,
    onPrimary: Colors.white,
    primaryContainer: inkColor,
    onPrimaryContainer: Colors.white,
    secondaryContainer: muted,
    onSecondaryContainer: inkColor,
    surface: card,
    onSurface: inkColor,
    onSurfaceVariant: const Color(0xFF565B66),
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: card,
    surfaceContainerHighest: muted,
    surfaceTint: Colors.transparent,
    outline: const Color(0xFF7D828D),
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
      s.contains(WidgetState.selected) ? Colors.white : inkColor;

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    textTheme: text.copyWith(
      displaySmall: tight(text.displaySmall, 32, FontWeight.w700),
      headlineMedium: tight(text.headlineMedium, 26, FontWeight.w700),
      titleLarge: tight(text.titleLarge, 20, FontWeight.w700),
      titleMedium: tight(text.titleMedium, 16, FontWeight.w600),
      titleSmall: tight(text.titleSmall, 14, FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent, // 화면마다 다른 종이 색이 비친다
      foregroundColor: inkColor,
      // 바탕이 투명이라 자동으로는 흰 글자가 된다 → 밝은 종이 위 시계 · 배터리를 먹색으로
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      toolbarHeight: 52,
      titleTextStyle: tight(
        const TextStyle(color: inkColor),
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
    drawerTheme: const DrawerThemeData(backgroundColor: bg),
    dividerTheme: DividerThemeData(color: muted),
    // 아래 탭: 지금 화면만 채운 그림과 진한 글자
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      height: 58,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected)
              ? inkColor
              : const Color(0xFF8A8F99),
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected)
              ? inkColor
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? inkColor : card,
      ),
      labelStyle: TextStyle(
        fontFamily: text.bodyMedium?.fontFamily,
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
