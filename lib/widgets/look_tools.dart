// 추천받은 코디를 내 마음대로 — 한 가지만 바꾸기 · 별로예요 · 다른 추천.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/dislike.dart';
import '../logic/josa.dart';
import '../logic/outfit.dart';
import '../logic/swap.dart';
import '../models/item.dart';
import '../screens/item_detail_screen.dart';
import '../viewmodels/settings_view_model.dart';
import 'app_style.dart';
import 'collage.dart';
import 'garment.dart';
import 'motion.dart';
import 'paper_bits.dart';

/// 코디 옆의 둥근 흰 단추
class RoundTool extends StatelessWidget {
  const RoundTool(this.icon, this.tooltip, this.onPressed, {super.key});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(56),
      backgroundColor: Colors.white,
      foregroundColor: inkColor,
    ),
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

/// 이 코디를 앞으로 권하지 않는다. 잘못 눌렀으면 바로 되돌린다
Future<void> dislikeLook(BuildContext context, List<Item> items) async {
  final settings = context.read<SettingsViewModel>();
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  final look = dislikedLookOf(items);
  final saving = settings.setMyStyle(settings.myStyle.dislike(look));
  messenger.showSnackBar(
    SnackBar(
      // 이어서 고를 수 있게 단추 위에 띄운다
      behavior: SnackBarBehavior.floating,
      persist: false, // 되돌리기가 있어도 잠시 뒤 사라져 단추를 가리지 않는다
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 76),
      backgroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: const Text(
        '이 코디는 이제 나오지 않아요.',
        style: TextStyle(color: inkColor),
      ),
      action: SnackBarAction(
        label: '되돌리기',
        textColor: inkColor,
        onPressed: () =>
            unawaited(settings.setMyStyle(settings.myStyle.undislike(look))),
      ),
    ),
  );
  if (await saving) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      const SnackBar(content: Text('서버에 저장하지 못했어요. 앱을 끄기 전까지만 빼 둘게요.')),
    );
}

/// [old] 자리에 넣을 옷을 고른다. 고르지 않고 닫으면 null
Future<Item?> showSwapSheet(
  BuildContext context, {
  required OutfitRequest request,
  required List<Item> closet,
  required List<Item> items,
  required Item old,
}) async {
  final choices = swapChoices(request, closet, items, old);
  final picked = await showModalBottomSheet<Item>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Paper.plain,
    barrierLabel: '닫기',
    // 왜 움직이나: 보던 코디 위에 잠깐 얹힌 것이라, 내리면 돌아간다는 것을 알려 준다.
    sheetAnimationStyle: reduceMotion(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _SwapSheet(old, choices),
  );
  if (picked == null || !context.mounted) return null;
  if (picked.id != old.id) return picked;
  // '자세히 보기'를 눌렀다
  unawaited(
    Navigator.of(
      context,
    ).push(motionRoute(context, ItemDetailScreen(card: old))),
  );
  return null;
}

class _SwapSheet extends StatelessWidget {
  const _SwapSheet(this.old, this.choices);

  final Item old;
  final List<Item> choices;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: choices.length > 3 ? 0.72 : 0.5,
      maxChildSize: 0.92,
      builder: (context, scroll) => CustomScrollView(
        controller: scroll,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            sliver: SliverList.list(
              children: [
                BigTitle('${old.category} 바꾸기'),
                const SizedBox(height: 4),
                Text(
                  choices.isEmpty
                      ? '옷장에 바꿔 입을 ${old.category}가 없어요.'
                      : '지금 코디와 잘 어울리는 순서예요',
                  style: text.bodyMedium,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => Navigator.of(context).pop(old),
                    child: const Text('지금 옷 자세히 보기'),
                  ),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 150,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent:
                    118 + MediaQuery.textScalerOf(context).scale(13) * 3,
              ),
              itemCount: choices.length,
              itemBuilder: (context, n) => _Choice(choices[n]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.item);

  final Item item;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${josa(item.name, '으로', '로')} 바꾸기',
    excludeSemantics: true,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(item),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
          child: Column(
            children: [
              Expanded(child: ItemPicture(item)),
              const SizedBox(height: 6),
              NameText(
                item.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 추천 코디 한 벌과 고르는 단추 — 옷을 누르면 그것만, 섞기를 누르면 통째로 바뀐다.
/// StatefulWidget: 몇 번째를 보는지와 바꿔 넣은 옷은 여기서만 쓴다.
class LookPicker extends StatefulWidget {
  const LookPicker({
    super.key,
    required this.looks,
    required this.request,
    required this.closet,
    required this.button,
    this.height = 300,
    this.note,
  });

  final List<Outfit> looks; // 비어 있지 않다
  final OutfitRequest request;
  final List<Item> closet;
  final double height;
  final Widget Function(List<Item>) button;
  final String? Function(List<Item>)? note; // 코디 위에 적을 말

  @override
  State<LookPicker> createState() => _LookPickerState();
}

class _LookPickerState extends State<LookPicker> {
  int _turn = 0;
  List<Item>? _mine; // 한 가지라도 직접 바꾼 코디

  @override
  Widget build(BuildContext context) {
    final looks = widget.looks;
    final items = _mine ?? looks[_turn % looks.length].items;
    final note = widget.note?.call(items);
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null) Text(note),
        const SizedBox(height: 10),
        SizedBox(
          height: widget.height,
          child: Center(
            child: OutfitCollage(
              items,
              onTap: (old) async {
                final next = await showSwapSheet(
                  context,
                  request: widget.request,
                  closet: widget.closet,
                  items: items,
                  old: old,
                );
                if (next == null || !mounted) return;
                setState(() => _mine = swapped(items, old, next));
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('옷을 누르면 그것만 바꿀 수 있어요', textAlign: TextAlign.center, style: small),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: widget.button(items)),
            const SizedBox(width: 8),
            RoundTool(Icons.thumb_down_outlined, '별로예요', () {
              setState(() => _mine = null);
              unawaited(dislikeLook(context, items));
            }),
            if (looks.length > 1) ...[
              const SizedBox(width: 8),
              RoundTool(
                Icons.shuffle,
                '다른 추천',
                () => setState(() {
                  _mine = null;
                  _turn++;
                }),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
