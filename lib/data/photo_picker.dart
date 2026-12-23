// 사진 고르기 — 촬영하거나 사진첩에서 골라 "data:image/jpeg;base64,…" 문자열로 받는다.
// 추가 패키지 없이: 웹은 web/index.html의 함수, 폰은 MethodChannel(AppDelegate · MainActivity)을 쓴다.
import 'package:flutter/foundation.dart';

import 'photo_picker_channel.dart'
    if (dart.library.js_interop) 'photo_picker_web.dart'
    as platform;

bool get _isPhone =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

/// 카메라 촬영은 폰(앱 · 모바일 웹)에서만 보여 준다
bool get canTakePhoto => _isPhone;

/// 사진 선택은 폰과 웹에서 된다
bool get canChoosePhoto => kIsWeb || _isPhone;

/// 고르지 않고 닫으면 null. [maxSide]는 줄인 뒤의 긴 변 —
/// 화면 캡처는 옷이 화면의 일부뿐이라 [screenshotSide]로 크게 받아야 오려도 흐리지 않다
Future<String?> pickPhoto({required bool camera, int maxSide = 800}) =>
    platform.pickPhoto(camera: camera, maxSide: maxSide);

/// 화면 캡처를 받을 때의 긴 변
const screenshotSide = 1600;
