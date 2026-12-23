// 없는 옷을 쇼핑몰에서 찾는 창 — 옷 하나로 코디 · 오늘의 '새 옷으로'가 함께 쓴다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/link_opener.dart' as link;
import '../data/shop_search.dart';
import '../logic/style_one.dart' show searchWordsOf;
import '../models/item.dart';
import 'app_style.dart';
import 'garment.dart';
import 'motion.dart';
import 'paper_bits.dart';

Future<void> showShopSheet(
  BuildContext context,
  Item item, {
  Future<bool> Function(String https) openLink = link.openLink,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: Paper.plain,
  // 왜 움직이나: 보던 코디 위에 잠깐 얹힌 창이라, 내리면 닫힌다는 것을 알려 준다.
  sheetAnimationStyle: reduceMotion(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (_) => ShopSheet(item, openLink: openLink),
);

/// 쇼핑몰로 나가는 창 — 결과는 그 쇼핑몰에서 본다.
/// StatefulWidget: 열지 못했다는 안내는 이 창에서만 쓴다 (알림 띠는 창 뒤에 가린다).
class ShopSheet extends StatefulWidget {
  const ShopSheet(this.item, {super.key, required this.openLink});

  final Item item;
  final Future<bool> Function(String https) openLink;

  @override
  State<ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<ShopSheet> {
  String _said = '';

  Future<void> _open(String url) async {
    setState(() => _said = '');
    var opened = false;
    try {
      opened = await widget.openLink(url);
    } catch (_) {
      // 아래에서 주소를 복사해 준다
    }
    if (opened) return;
    var said = '열지 못해 주소를 복사했어요. 브라우저에 붙여 넣어 주세요.';
    try {
      await Clipboard.setData(ClipboardData(text: url));
    } catch (_) {
      said = '열지 못했어요. 브라우저에서 직접 찾아 주세요.';
    }
    if (mounted) setState(() => _said = said);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = searchWordsOf(widget.item);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ItemThumb(widget.item, size: 72),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NameText(words, style: text.titleLarge),
                      const SizedBox(height: 2),
                      NameText('이 말로 쇼핑몰에서 찾아요', maxLines: 3),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final s in shopLinks(words)) ...[
              _ShopRow(s.shop, onTap: () => _open(s.url)),
              const SizedBox(height: 8),
            ],
            if (_said.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Semantics(
                  liveRegion: true,
                  child: NameText(_said, maxLines: 5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 쇼핑몰 하나 — 이름은 왼쪽, 밖으로 나간다는 그림은 오른쪽 끝에 나란히
class _ShopRow extends StatelessWidget {
  const _ShopRow(this.shop, {required this.onTap});

  final String shop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: inkColor,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      minimumSize: const Size(64, 54),
    ),
    onPressed: onTap,
    child: Row(
      children: [
        Expanded(child: Text('$shop에서 보기')),
        const Icon(Icons.open_in_new, size: 19),
      ],
    ),
  );
}
