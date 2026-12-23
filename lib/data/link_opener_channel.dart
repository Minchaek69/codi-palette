// 폰(iOS · Android)용 — AppDelegate의 LinkOpener · MainActivity의 openLink를 부른다.
import 'package:flutter/services.dart';

const _channel = MethodChannel('codi_palette/link');

Future<bool> openLink(String https) async {
  try {
    return await _channel.invokeMethod<bool>('open', https) ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false; // macOS처럼 여는 코드가 없는 기기
  }
}
