// 움직임 도우미 — 기기의 '동작 줄이기(Reduce Motion)'를 존중한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/settings_view_model.dart';

/// 기기 설정(MediaQuery.disableAnimations) 또는 앱 안 테스트 스위치가 켜져 있으면 true
bool reduceMotion(BuildContext context) {
  return MediaQuery.disableAnimationsOf(context) ||
      context.read<SettingsViewModel>().forceReduceMotion;
}

/// 화면 이동 라우트. 움직임 줄이기면 전환 시간이 0 → Hero도 날아가지 않고 바로 바뀐다.
Route<T> motionRoute<T>(BuildContext context, Widget page) {
  final reduce = reduceMotion(context);
  final duration = reduce ? Duration.zero : const Duration(milliseconds: 350);
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// 카테고리 → 아이콘 (목록·상세의 Hero 아이콘)
IconData categoryIcon(String category) => switch (category) {
  '카페' => Icons.local_cafe,
  '식당' => Icons.restaurant,
  '공부' => Icons.menu_book,
  '산책' => Icons.park,
  _ => Icons.place,
};
