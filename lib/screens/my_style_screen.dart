// 화면 — 내 스타일: 좋아하는 옷 사진 · 나이대 · 자주 가는 곳을 골라 두면 오늘과 영감의 추천이 따라간다.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog_items.dart';
import '../logic/taste.dart';
import '../models/item.dart';
import '../models/my_style.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import 'home_shell.dart';

/// StatefulWidget: '이대로 추천받기'를 누르기 전까지 고른 것은 이 화면만 갖는다.
class MyStyleScreen extends StatefulWidget {
  const MyStyleScreen({super.key});

  @override
  State<MyStyleScreen> createState() => _MyStyleScreenState();
}

class _MyStyleScreenState extends State<MyStyleScreen> {
  late MyStyle _style = context.read<SettingsViewModel>().myStyle;
  late final bool _first = _style.isEmpty; // 처음 고르는 것인지 (건너뛸 수 있다)

  static List<String> _flip(List<String> list, String v) =>
      list.contains(v) ? ([...list]..remove(v)) : [...list, v];

  void _pickLook(String look) {
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    if (!_style.looks.contains(look) && _style.looks.length >= maxStyles) {
      final side = sideOf(context);
      messenger.showSnackBar(
        SnackBar(
          // 먹색 단추와 한 덩어리로 보이지 않게 흰 쪽지로 띄운다
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          margin: EdgeInsets.fromLTRB(side, 0, side, 8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: inkColor, width: 2),
          ),
          content: const NameText(
            '세 가지까지예요. 바꾸려면 하나를 먼저 빼 주세요.',
            maxLines: 4,
            style: TextStyle(color: inkColor),
          ),
        ),
      );
      return;
    }
    setState(() => _style = _style.copyWith(looks: _flip(_style.looks, look)));
  }

  /// 저장하고 오늘로 돌아간다 — 추천이 바뀐 모습을 바로 본다
  Future<void> _done() async {
    final settings = context.read<SettingsViewModel>();
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    final plans = context.read<PlanViewModel>();
    context.read<HomeTab>().go(HomeTab.today);
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (_style.isEmpty) unawaited(settings.dismissStyleInvite());
    final saved = await settings.setMyStyle(_style);
    // 고정한 옷은 바뀌지 않으니, 왜 그대로인지 알려 준다
    final today = plans.plansOn(plans.today);
    final pinned =
        !_style.isEmpty &&
        today.isNotEmpty &&
        today.every((p) => p.outfit.isNotEmpty);
    if (saved && !pinned) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? '오늘은 고정한 옷이 있어 그대로예요. 고정을 풀면 내 스타일로 골라요.'
              : '서버에 저장하지 못했어요. 앱을 끄기 전까지만 이 스타일로 골라요.',
        ),
      ),
    );
  }

  void _skip() {
    unawaited(context.read<SettingsViewModel>().dismissStyleInvite());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final side = sideOf(context);
    return Scaffold(
      backgroundColor: Paper.plain,
      appBar: AppBar(
        backgroundColor: Paper.plain,
        actions: [
          // 하나라도 골랐으면 건너뛸 것이 없다
          if (_first && _style.isEmpty)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _skip,
              child: const Text('건너뛰기'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _FadeEnd(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 4, side, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BigTitle('어떤 옷을\n좋아해요?'),
              const SizedBox(height: 8),
              _Hint('세 가지까지 골라요'),
              const SizedBox(height: 18),
              _StyleGrid(picked: _style.looks, onTap: _pickLook),
              const SizedBox(height: 36),
              _Question('입는 옷', '고른 쪽과 공용 옷으로만 코디를 맞춰요'),
              _Chips(
                all: wearNames,
                on: (w) => _style.wear == w,
                // 다시 누르면 고르지 않은 것으로
                onTap: (w) => setState(
                  () =>
                      _style = _style.copyWith(wear: _style.wear == w ? '' : w),
                ),
              ),
              const SizedBox(height: 32),
              _Question('나이대', '비슷한 옷이 여럿일 때 순서를 정하는 데만 조금 써요'),
              _Chips(
                all: const [...ageGroups, _noAge],
                on: (a) => _style.age == (a == _noAge ? '' : a),
                onTap: (a) => setState(
                  () => _style = _style.copyWith(age: a == _noAge ? '' : a),
                ),
              ),
              const SizedBox(height: 32),
              _Question('자주 가는 곳', '일정이 없는 날의 옷차림을 여기에 맞춰요'),
              _Chips(
                all: placeNames,
                on: _style.places.contains,
                onTap: (p) => setState(
                  () =>
                      _style = _style.copyWith(places: _flip(_style.places, p)),
                ),
              ),
              if (_style.disliked.isNotEmpty) ...[
                const SizedBox(height: 32),
                _Question(
                  '별로라고 한 코디',
                  '${_style.disliked.length}벌은 추천에 나오지 않아요',
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 14,
                    ),
                    label: const Text('모두 다시 보기'),
                    onPressed: () => setState(
                      () => _style = _style.copyWith(disliked: const []),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
            onPressed: _done,
            child: const Text('이대로 추천받기'),
          ),
        ),
      ),
    );
  }

  static const _noAge = '말하지 않을래요';
}

/// 스크롤하는 내용이 아래 단추 앞에서 칼로 자른 듯 끊기지 않고 종이색으로 옅어지게
class _FadeEnd extends StatelessWidget {
  const _FadeEnd({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: child),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: 24,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Paper.plain, Paper.plain.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// 작은 도움말 — 낱말 가운데서 줄이 바뀌지 않는다
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => NameText(
    text,
    maxLines: 4,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _Question extends StatelessWidget {
  const _Question(this.title, this.hint);

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 4),
        _Hint(hint),
      ],
    ),
  );
}

class _Chips extends StatelessWidget {
  const _Chips({required this.all, required this.on, required this.onTap});

  final List<String> all;
  final bool Function(String) on;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final label in all)
        ChoiceChip(
          label: Text(label),
          // 칩 자체가 44px을 넘어, 글자를 키워도 줄 사이가 붙지 않는다
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          selected: on(label),
          onSelected: (_) => onTap(label),
        ),
    ],
  );
}

/// 스타일 일곱 가지 — 두 칸씩 놓고, 마지막 하나는 한 줄을 다 쓴다
class _StyleGrid extends StatelessWidget {
  const _StyleGrid({required this.picked, required this.onTap});

  final List<String> picked;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final columns = box.maxWidth >= 560 ? 3 : 2;
      final cell = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (n, s) in styleNames.indexed)
            _StyleChoice(
              s,
              width: n == styleNames.length - 1 ? box.maxWidth : cell,
              on: picked.contains(s),
              onTap: () => onTap(s),
            ),
        ],
      );
    },
  );
}

/// 도감 옷 세 벌로 보여 주는 스타일 하나. 고르면 흰 종이가 되고 먹색 체크가 붙는다
class _StyleChoice extends StatelessWidget {
  const _StyleChoice(
    this.style, {
    required this.width,
    required this.on,
    required this.onTap,
  });

  final String style;
  final double width;
  final bool on;
  final VoidCallback onTap;

  // 왼쪽 · 위 · 너비 · 높이(칸에 대한 비율), 기울기
  static const _spots = [
    (-0.03, 0.00, 0.68, 0.64, -5.0),
    (0.47, 0.02, 0.56, 0.96, 4.0),
    (-0.01, 0.62, 0.58, 0.38, -5.0),
  ];
  static const _wideSpots = [
    (0.02, 0.02, 0.36, 0.96, -5.0),
    (0.36, 0.00, 0.28, 1.00, 3.0),
    (0.66, 0.26, 0.32, 0.60, -4.0),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = width > 260;
    final items = [
      for (final id in styleSamples[style]!)
        catalogItems.firstWhere((i) => i.id == 'catalog-$id'),
    ];
    return Semantics(
      button: true,
      selected: on,
      label: style,
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Material(
          color: on ? Colors.white : const Color(0x73FFFFFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(
              color: on ? inkColor : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 144,
                    child: _stickers(items, wide ? _wideSpots : _spots),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Text(
                            style,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(fontSize: 18),
                          ),
                        ),
                      ),
                      _Check(on),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stickers(
    List<Item> items,
    List<(double, double, double, double, double)> spots,
  ) => LayoutBuilder(
    builder: (context, box) {
      // 넓은 창에서도 세 벌이 흩어지지 않고 한 벌로 모이게
      final w = math.min(box.maxWidth, 340.0), h = box.maxHeight;
      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 바지 → 윗옷 → 신발 순으로 겹친다
              for (final n in const [1, 0, 2])
                Positioned(
                  left: spots[n].$1 * w,
                  top: spots[n].$2 * h,
                  width: spots[n].$3 * w,
                  height: spots[n].$4 * h,
                  child: Tilted(spots[n].$5, child: ItemPicture(items[n])),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// 고른 것에 붙는 먹색 체크. 고르지 않은 자리에는 빈 동그라미를 둬 누를 수 있음을 알린다
class _Check extends StatelessWidget {
  const _Check(this.on);

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    // 고르면 테두리를 없애, 체크가 동그라미를 빈틈없이 덮는다
    foregroundDecoration: on
        ? null
        : BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF9A98A3), width: 1.6),
          ),
    child: AnimatedScale(
      // 왜 움직이나: 체크가 톡 찍혀, 방금 누른 것이 골라졌음을 알아차리게 한다.
      scale: on ? 1 : 0,
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      child: const DecoratedBox(
        decoration: BoxDecoration(color: inkColor, shape: BoxShape.circle),
        child: Icon(Icons.check, size: 17, color: Colors.white),
      ),
    ),
  );
}
