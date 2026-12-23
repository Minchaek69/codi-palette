// 오늘의 '새 옷으로' 아래에 붙는 글 — 왜 어울리는지, 옷마다 가진 옷과 몇 가지로 돌려 입는지, 어디서 찾는지.
import 'package:flutter/material.dart';

import '../logic/buy_look.dart';
import '../logic/outfit.dart';
import '../models/item.dart';
import 'garment.dart';
import 'paper_bits.dart';
import 'shop_sheet.dart';

class BuyNotes extends StatelessWidget {
  const BuyNotes(
    this.outfit, {
    super.key,
    required this.caption,
    required this.isNew,
    required this.waysOf,
  });

  final Outfit outfit;
  final String caption;
  final bool Function(Item) isNew;
  final int Function(Item) waysOf; // 가진 옷과 만들 수 있는 코디 수

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final quiet = text.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NameText(caption, maxLines: 3, style: quiet),
        const SizedBox(height: 8),
        for (final i in outfit.items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ItemThumb(i, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NameText(i.name, style: text.titleSmall),
                      NameText(_about(i), maxLines: 3, style: quiet),
                    ],
                  ),
                ),
                if (isNew(i)) ...[
                  const SizedBox(width: 8),
                  Semantics(
                    label: '${i.name} 쇼핑몰에서 찾기',
                    excludeSemantics: true,
                    button: true,
                    onTap: () => showShopSheet(context, i),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(60, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => showShopSheet(context, i),
                      child: const Text('찾기'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 6),
        for (final c in outfit.cautions)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.error_outline, size: 17),
                ),
                const SizedBox(width: 7),
                Expanded(child: Text(c, style: text.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: 4),
        NameText('사진은 예시예요. 비슷한 옷을 쇼핑몰에서 찾아 드려요.', maxLines: 3, style: quiet),
      ],
    );
  }

  String _about(Item i) {
    if (!isNew(i)) return '내 옷 다시 입기';
    final n = waysOf(i);
    return n == 0 ? '아직 없는 옷' : '내 옷과 ${waysText(n)}로 돌려 입어요';
  }
}
