// 앱 설정 상태 — 다크패턴 예시 켜기 · 움직임 줄이기(테스트용) 강제
import 'package:flutter/foundation.dart';

class SettingsViewModel extends ChangeNotifier {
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
