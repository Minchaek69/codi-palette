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

/// 종류 → 아이콘 (드롭다운·칩 보조 표시용)
IconData categoryIcon(String category) => switch (category) {
  '상의' => Icons.checkroom,
  '하의' => Icons.dry_cleaning,
  '아우터' => Icons.ac_unit,
  '신발' => Icons.ice_skating,
  '포인트' => Icons.star_outline,
  _ => Icons.style_outlined,
};

/// 색상 위에 글자를 얹을 때 쓸 대비색(밝은 색엔 검정, 어두운 색엔 흰색)
Color onSwatch(Color c) {
  final luminance = c.computeLuminance();
  return luminance > 0.5 ? Colors.black87 : Colors.white;
}
