// 서버 주소는 이 파일 한 곳에서만 정한다. (다른 파일에 주소를 쓰지 않는다)
//
// 실행 대상별 주소
//   Chrome(웹) · macOS · iOS 시뮬레이터 → http://localhost:3000
//   Android 에뮬레이터                   → http://10.0.2.2:3000 (에뮬레이터의 localhost는 에뮬레이터 자신)
//   실기기(폰)                           → http://<PC IP>:3000 (같은 Wi-Fi, PC IP: macOS `ipconfig getifaddr en0`)
//
// 코드를 고치지 않고 바꾸기:
//   flutter run --dart-define=API_BASE=http://192.168.0.10:3000
import 'package:flutter/foundation.dart';

const _apiBaseFromDefine = String.fromEnvironment('API_BASE');

/// json-server 주소. --dart-define이 있으면 그것을, 없으면 플랫폼별 기본값을 쓴다.
String get apiBase {
  if (_apiBaseFromDefine.isNotEmpty) return _apiBaseFromDefine;
  // Android 에뮬레이터는 PC의 localhost를 10.0.2.2로 본다
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}

/// 서버 없이 도는 데모 모드. GitHub Pages 데모 사이트가 이 값을 켜고 빌드한다.
/// 예) flutter build web --dart-define=DEMO=true
/// 켜면 json-server 대신 메모리 목록(MemoryPlaceRepository)을 쓴다. 새로고침하면 처음으로 돌아간다.
/// 수업 기본 실행(json-server)에서는 켜지 않는다.
const demoMode = bool.fromEnvironment('DEMO');

/// 발표·데모용 시작 상태: normal · slow · error · empty
/// 예) flutter run -d chrome --dart-define=DEMO_STATE=error
/// 앱 안의 메뉴(☰ → 데모 상태)에서도 바꿀 수 있다.
const demoStateFromDefine = String.fromEnvironment('DEMO_STATE');

/// AI 기능 자리(mock)의 가짜 로딩 시간. 가이드: 미리 준비한 답을 5초 로딩 뒤 보여 줘도 된다.
const aiMockDelay = Duration(seconds: 3);
