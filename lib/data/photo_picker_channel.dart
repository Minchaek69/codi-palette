// 폰(iOS · Android)용 — 네이티브 코드가 줄인 JPEG 바이트를 돌려준다.
import 'dart:convert';

import 'package:flutter/services.dart';

const _channel = MethodChannel('codi_palette/photo');

Future<String?> pickPhoto({required bool camera, required int maxSide}) async {
  final bytes = await _channel.invokeMethod<Uint8List>(
    camera ? 'camera' : 'gallery',
    maxSide,
  );
  return bytes == null ? null : 'data:image/jpeg;base64,${base64Encode(bytes)}';
}
