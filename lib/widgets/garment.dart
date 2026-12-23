// 옷 사진과 스티커 — 어느 화면에서든 옷 한 벌은 이 위젯으로 그린다.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/photo_cutout.dart' show isSticker;
import '../models/item.dart';
import 'sticker.dart';

/// 앱에 함께 넣어 둔 사진 스티커를 가리키는 말머리 (예: asset:knit-01)
const assetMark = 'asset:';

final _photoBytes = <String, Uint8List>{}; // 다시 그릴 때마다 디코딩하지 않게 보관

/// 아이템의 사진. 사진이 없거나 열리지 않으면 [fallback]을 보여 준다.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto(
    this.item, {
    super.key,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final Item item;
  final Widget fallback;
  final BoxFit fit;
  final Alignment alignment; // 잘릴 때 남길 쪽

  @override
  Widget build(BuildContext context) {
    final provider = _provider();
    if (provider == null) return fallback;
    return Image(
      image: provider,
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      semanticLabel: '${item.name} 사진',
      errorBuilder: (_, _, _) => fallback,
    );
  }

  ImageProvider? _provider() {
    final src = item.image;
    if (src.startsWith(assetMark)) {
      return AssetImage('assets/closet/${src.substring(assetMark.length)}.png');
    }
    if (src.startsWith('https://')) {
      return NetworkImage(
        src,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      );
    }
    if (!src.startsWith('data:image/')) return null;
    try {
      if (_photoBytes.length > 80) _photoBytes.clear();
      final bytes = _photoBytes[src] ??= base64Decode(
        src.substring(src.indexOf(',') + 1),
      );
      return MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }
}

/// 옷 한 벌의 스티커 — 오려 낸 사진은 그대로, 오리지 못한 사진은 흰 테두리를 두른 네모로,
/// 사진이 없으면 이름과 종류에 맞는 도안(sticker.dart)을 옷 색으로 그린다.
class ItemPicture extends StatelessWidget {
  const ItemPicture(this.item, {super.key, this.radius = 14});

  final Item item;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final drawn = Sticker(shape: stickerOfItem(item), color: item.swatch);
    final src = item.image;
    if (src.isEmpty) return drawn;
    if (isSticker(src) || src.startsWith(assetMark)) {
      return ItemPhoto(item, fit: BoxFit.contain, fallback: drawn);
    }
    return LayoutBuilder(
      builder: (context, box) => Container(
        padding: EdgeInsets.all((box.biggest.shortestSide * 0.045).clamp(2, 8)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2622252C),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius * 0.75),
          child: SizedBox.expand(child: ItemPhoto(item, fallback: drawn)),
        ),
      ),
    );
  }
}

/// 색면에 두르는 옅은 선 — 흰 옷도 바탕에 묻히지 않는다
const swatchBorder = Border.fromBorderSide(
  BorderSide(color: Color(0x1F141518)),
);

/// 작은 스티커 (목록 줄 · 일정 카드)
class ItemThumb extends StatelessWidget {
  const ItemThumb(this.item, {super.key, this.size = 44});

  final Item item;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ItemPicture(item, radius: size * 0.22),
  );
}

/// 종류를 나타내는 작은 도안 (드롭다운 · 통계 · 아직 없는 옷)
class Garment extends StatelessWidget {
  const Garment({super.key, required this.category, required this.color});

  final String category;
  final Color color;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: Sticker(
      shape: stickerOfItem(Item(id: '', name: '', category: category)),
      color: color,
    ),
  );
}
