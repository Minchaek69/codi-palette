// 사진 → 옷만 오린 스티커. iPhone은 기기 안의 Vision이 오리고(AppDelegate의 Cutout),
// 그 밖의 기기나 Vision이 못 찾은 사진은 photo_cutout.dart가 바탕색을 보고 오린다.
// 사진은 어디로도 보내지 않는다. 깔끔하게 못 오리면 null → 원본 사진을 그대로 쓴다.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'photo_cutout.dart';
import 'photo_pieces.dart' show clearBackdrop;

const _channel = MethodChannel('codi_palette/photo');

/// 일기의 전신 사진 — 한 쪽을 다 채우므로 크게 오린다
Future<String?> makePersonSticker(String image) =>
    _cut(image, 'cutoutTall', side: 900, outline: 0.014);

Future<String?> makeSticker(String image) => _cut(image, 'cutout');

Future<String?> _cut(
  String image,
  String method, {
  int? side,
  double? outline,
}) async {
  if (isSticker(image)) return image;
  if (!kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      image.startsWith('data:image/')) {
    try {
      final bytes = base64Decode(image.substring(image.indexOf(',') + 1));
      final png = await _channel.invokeMethod<Uint8List>(method, bytes);
      if (png != null) {
        return 'data:image/png;sticker=1;base64,${base64Encode(png)}';
      }
    } on Exception catch (_) {
      // 오래된 iOS · 시뮬레이터 → 아래 방식으로
    }
  }
  final sticker = await stickerOf(image, side: side, outline: outline);
  if (sticker != null) return sticker;
  // 쇼핑몰 상품 사진은 바탕이 한 가지 색이다 → 먼저 바탕을 투명하게 지우고 다시 오린다
  final clear = await clearBackdrop(image);
  return clear == null ? null : stickerOf(clear, side: side, outline: outline);
}
