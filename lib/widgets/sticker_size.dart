// 스티커의 세로 ÷ 가로 — 그림마다 다른 실제 비율을 알아야 빈틈 없이 붙이고 이름을 바로 밑에 적을 수 있다.
// 사진 전체를 열지 않고 PNG · WebP 머리글(가로 · 세로)만 읽는다.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

import '../data/photo_cutout.dart' show isSticker;
import '../models/item.dart';
import 'garment.dart' show assetFile, assetMark;
import 'sticker.dart';
import 'sticker_shapes.dart';

final _ratios = <String, double>{}; // 앱에 든 사진 이름 → 비율

/// 오리지 못한 사진은 둥근 네모 — 옷이 잘리지 않게 조금 길게
const photoRatio = 1.2;

double stickerRatio(Item item) {
  final src = item.image;
  if (src.startsWith(assetMark)) return _ratios[src] ?? 1.05;
  if (isSticker(src)) return _dataRatio(src) ?? 1.05;
  if (src.isNotEmpty) return photoRatio;
  final (w, h, _) = stickerShapes[stickerOfItem(item)]!;
  return (h + 13) / (w + 13); // 그림자 여백만큼 더한다
}

double? _dataRatio(String src) {
  final at = src.indexOf(',') + 1;
  if (src.length < at + 32) return null;
  try {
    return _pngRatio(base64Decode(src.substring(at, at + 32)));
  } on FormatException {
    return null;
  }
}

double? _pngRatio(Uint8List bytes) {
  if (bytes.length < 24 || bytes[1] != 0x50) return null; // 'P'NG
  final data = ByteData.sublistView(bytes);
  final (w, h) = (data.getUint32(16), data.getUint32(20));
  return w == 0 || h == 0 ? null : h / w;
}

/// 투명한 WebP는 머리글(VP8X)에 가로 - 1, 세로 - 1을 3바이트씩 적는다
double? _webpRatio(Uint8List b) {
  if (b.length < 30 || String.fromCharCodes(b, 12, 16) != 'VP8X') return null;
  int size(int at) => b[at] + (b[at + 1] << 8) + (b[at + 2] << 16) + 1;
  return size(27) / size(24);
}

/// StatefulWidget: 앱에 든 사진의 비율을 읽는 동안만 기다렸다가 다시 그린다.
class Measured extends StatefulWidget {
  const Measured(this.items, {super.key, required this.builder});

  final List<Item> items;
  final WidgetBuilder builder;

  @override
  State<Measured> createState() => _MeasuredState();
}

class _MeasuredState extends State<Measured> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Measured old) {
    super.didUpdateWidget(old);
    _load();
  }

  Future<void> _load() async {
    final wanted = {
      for (final i in widget.items)
        if (i.image.startsWith(assetMark) && !_ratios.containsKey(i.image))
          i.image,
    };
    if (wanted.isEmpty) return;
    await Future.wait([
      for (final src in wanted)
        () async {
          double? ratio;
          try {
            final file = await rootBundle.load(assetFile(src));
            ratio = _webpRatio(file.buffer.asUint8List(file.offsetInBytes, 30));
          } on FlutterError {
            // 없는 사진이면 기본 비율
          }
          _ratios[src] = ratio ?? 1.05;
        }(),
    ]);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
