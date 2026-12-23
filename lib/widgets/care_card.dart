// 상세 화면의 세탁법 카드 — 기호 서너 개와 한 문장만. 누르면 세탁법 전체가 열린다.
import 'package:flutter/material.dart';

import '../logic/care.dart';
import '../models/item.dart';
import '../screens/care_screen.dart';
import 'care_icon.dart';
import 'motion.dart';
import 'paper_bits.dart';

class CareCard extends StatelessWidget {
  const CareCard(this.item, {super.key, this.enabled = true});

  final Item item;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final kind = careOf(item).kind;
    final ThemeData(textTheme: text, colorScheme: scheme) = Theme.of(context);
    return Semantics(
      button: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // 왜 움직이나: 카드에서 자세한 화면으로 들어갔음을 알린다. 움직임 줄이기면 바로 바뀐다
          onTap: enabled
              ? () => Navigator.of(
                  context,
                ).push(motionRoute<void>(context, CareScreen(item: item)))
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(kind.title, style: text.titleLarge)),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
                const SizedBox(height: 16),
                CareSigns(kind.signs),
                const SizedBox(height: 16),
                NameText(
                  kind.key,
                  maxLines: 4,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                NameText(
                  '짐작이에요. 옷 안쪽 라벨이 먼저예요.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 기호 서너 개를 같은 폭의 네 칸에 나란히 — 셋이면 왼쪽부터 채운다
class CareSigns extends StatelessWidget {
  const CareSigns(this.signs, {super.key, this.size = 38});

  final List<CareSign> signs;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final s in signs) Expanded(child: CareSignTile(s, size: size)),
      for (var n = signs.length; n < 4; n++) const Spacer(),
    ],
  );
}
