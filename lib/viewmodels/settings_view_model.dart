// 앱 설정 상태 — 화면 스타일 · 다크패턴 예시 켜기 · 움직임 줄이기(테스트용) 강제
import 'package:flutter/foundation.dart';

/// 화면 스타일 — 색이 주인공인 '색 띠'와 옷 모양이 주인공인 '옷장'
enum AppStyle {
  band('색 띠'),
  closet('옷장');

  const AppStyle(this.label);
  final String label;
}

class SettingsViewModel extends ChangeNotifier {
  AppStyle _style = AppStyle.band;
  AppStyle get style => _style;
  void setStyle(AppStyle s) {
    _style = s;
    notifyListeners();
  }

  /// 기본은 꺼짐. 켜면 폼에 "다크패턴 예시"와 정직한 버전이 나란히 보인다.
  bool _showDarkPattern = false;
  bool get showDarkPattern => _showDarkPattern;
  void setShowDarkPattern(bool v) {
    _showDarkPattern = v;
    notifyListeners();
  }

  /// 기기 설정을 바꾸지 않고도 Reduce Motion 동작을 확인하기 위한 스위치
  bool _forceReduceMotion = false;
  bool get forceReduceMotion => _forceReduceMotion;
  void setForceReduceMotion(bool v) {
    _forceReduceMotion = v;
    notifyListeners();
  }
}
