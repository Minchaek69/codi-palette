// 옷 하나로 코디 — 한 벌을 고르거나 찍으면, 내 옷장에서 어울리는 옷을 찾아 완성된 코디를 보여 준다.
//   고르기 → 물어보기(종류 · 색 · 두께) → 결과. 상태는 StyleOneViewModel이 가진다.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../data/catalog_items.dart';
import '../data/link_opener.dart' as link;
import '../data/photo_cutout.dart' show isSticker;
import '../data/photo_picker.dart';
import '../data/shop_search.dart';
import '../logic/color_kin.dart';
import '../logic/josa.dart';
import '../logic/style_one.dart';
import '../logic/wear_log.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/style_one_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import '../widgets/sticker.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart' show clothColors;

class StyleOneScreen extends StatelessWidget {
  const StyleOneScreen({
    super.key,
    this.start,
    this.pick = pickPhoto,
    this.openLink = link.openLink,
  });

  /// 이미 고른 옷 (없으면 찍거나 고르는 단계부터)
  final Item? start;

  // 테스트에서는 가짜로 바꾼다
  final Future<String?> Function({required bool camera}) pick;
  final Future<bool> Function(String https) openLink;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) {
      final items = context.read<ItemViewModel>();
      return StyleOneViewModel(
        cutOut: items.cutOut,
        readColor: items.readColor,
        pick: pick,
        start: start,
      );
    },
    child: _Steps(started: start != null, openLink: openLink),
  );
}

class _Steps extends StatelessWidget {
  const _Steps({required this.started, required this.openLink});

  final bool started; // 옷을 고른 채로 열렸는지 — 뒤로 가면 바로 닫힌다
  final Future<bool> Function(String https) openLink;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StyleOneViewModel>();
    final step = vm.step;
    final tinted =
        step == OneStep.result || step == OneStep.ask && vm.hex != null;
    return PopScope(
      canPop: !vm.saving && (step == OneStep.pick || started),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !vm.saving) vm.back(); // 화면을 닫지 않고 앞 단계로
      },
      child: Scaffold(
        backgroundColor: tinted ? tintPaper(vm.one.swatch) : Paper.lilac,
        appBar: AppBar(),
        bottomNavigationBar: step == OneStep.ask ? _AskBar(vm) : null,
        body: SingleChildScrollView(
          key: ValueKey(step), // 단계가 바뀌면 맨 위부터
          padding: EdgeInsets.fromLTRB(
            sideOf(context),
            0,
            sideOf(context),
            bottomOf(context),
          ),
          child: switch (step) {
            OneStep.pick => _Pick(vm),
            OneStep.ask => _Ask(vm),
            OneStep.result => _Result(vm, openLink: openLink),
          },
        ),
      ),
    );
  }
}

/// 흰 알약 단추 — 먹색 단추 하나를 뺀 나머지 할 일
class _WhitePill extends StatelessWidget {
  const _WhitePill(this.label, {this.icon, required this.onPressed});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: inkColor,
      disabledBackgroundColor: Colors.white54,
      disabledForegroundColor: const Color(0xFF565B66),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      minimumSize: const Size(64, 52),
    ),
    onPressed: onPressed,
    icon: icon == null ? null : Icon(icon, size: 19),
    label: Text(label, textAlign: TextAlign.center),
  );
}

/// 단추 두 개를 나란히. 글자를 크게 쓰는 사람에게는 위아래로 쌓는다
class _Pair extends StatelessWidget {
  const _Pair(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      children.length == 1 || MediaQuery.textScalerOf(context).scale(10) > 12.5
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (n, c) in children.indexed) ...[
              if (n > 0) const SizedBox(height: 8),
              c,
            ],
          ],
        )
      : Row(
          children: [
            for (final (n, c) in children.indexed) ...[
              if (n > 0) const SizedBox(width: 8),
              Expanded(child: c),
            ],
          ],
        );
}

// ───────────────────────── 1. 고르기 ─────────────────────────

class _Pick extends StatelessWidget {
  const _Pick(this.vm);

  final StyleOneViewModel vm;

  Future<void> _mine(BuildContext context) async {
    final item = await showModalBottomSheet<Item>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Paper.lilac,
      // 왜 움직이나: 보던 화면 위에 잠깐 얹힌 창이라, 내리면 닫힌다는 것을 알려 준다.
      sheetAnimationStyle: reduceMotion(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => const _MySheet(),
    );
    if (item != null && context.mounted) vm.useMine(item);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final album = canChoosePhoto
        ? () => vm.takePhoto(camera: false)
        : null; // 사진첩이 없는 기기
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('한 벌만\n보여 주세요'),
        const SizedBox(height: 8),
        NameText('어울리는 나머지는 골라 드릴게요.', style: text.titleMedium),
        const SizedBox(height: 20),
        const _Example(),
        const SizedBox(height: 24),
        if (vm.problem.isNotEmpty) ...[
          Semantics(
            liveRegion: true,
            child: NameText(
              vm.problem,
              maxLines: 4,
              style: text.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (canTakePhoto) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
            onPressed: () => vm.takePhoto(camera: true),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('옷 찍기'),
          ),
          const SizedBox(height: 8),
        ],
        _Pair([
          if (album != null)
            _WhitePill(
              '사진 고르기',
              icon: Icons.photo_library_outlined,
              onPressed: album,
            ),
          _WhitePill(
            '내 옷에서',
            icon: Icons.checkroom,
            onPressed: () => _mine(context),
          ),
        ]),
      ],
    );
  }
}

/// 한 벌이 코디가 되는 모습 — 도감의 옷이라 예시라고 적는다
class _Example extends StatelessWidget {
  const _Example();

  static const _names = [
    '네이비 블레이저 자켓',
    '크림 코튼 셔츠',
    '다크 플레어 데님',
    '화이트 스웨이드 스니커즈',
  ];

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final n in _names)
        ?catalogItems.where((i) => i.name == n).firstOrNull,
    ];
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          height: (MediaQuery.sizeOf(context).height * 0.42).clamp(220, 380),
          child: _Stage(items, one: items.first, example: true),
        ),
      ),
    );
  }
}

/// 내 옷 고르기 — 옷장의 로딩 · 오류 · 빈 상태도 여기서 보인다
class _MySheet extends StatelessWidget {
  const _MySheet();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final big = MediaQuery.textScalerOf(context).scale(10) > 13;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: ItemsLoader(
        builder: (all) {
          final items = [
            for (final c in itemCategories)
              for (final i in all)
                if (i.category == c) i,
          ];
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  '옷장이 비어 있어요.\n옷을 찍어서 시작해 보세요.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text('어떤 옷으로 맞출까요?', style: text.titleLarge),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
                sliver: SliverGrid.builder(
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: big ? 200 : 140,
                    mainAxisExtent:
                        112 + MediaQuery.textScalerOf(context).scale(44),
                  ),
                  itemBuilder: (context, n) => _MyTile(items[n], tilt: n),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MyTile extends StatelessWidget {
  const _MyTile(this.item, {required this.tilt});

  final Item item;
  final int tilt;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${item.category} ${item.name}',
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).pop(item),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
        child: Column(
          children: [
            SizedBox(
              height: 96,
              child: Tilted(tilt.isEven ? -4 : 4, child: ItemPicture(item)),
            ),
            const SizedBox(height: 6),
            NameText(
              item.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    ),
  );
}

// ───────────────────────── 2. 물어보기 ─────────────────────────

const _warmthWords = {1: '얇아요', 2: '보통', 3: '두꺼워요'};
const _lookWords = {'캐주얼': '편한', '단정': '단정한', '포멀': '차려입는', '운동': '운동복'};

/// StatefulWidget: 색 고르기를 폈는지는 이 단계만 쓴다.
class _Ask extends StatefulWidget {
  const _Ask(this.vm);

  final StyleOneViewModel vm;

  @override
  State<_Ask> createState() => _AskState();
}

class _AskState extends State<_Ask> {
  bool _showColors = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final text = Theme.of(context).textTheme;
    final noColor = !vm.working && vm.hex == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8), // 기울인 사진의 모서리가 위에서 잘리지 않게
        _PhotoSticker(vm),
        const SizedBox(height: 20),
        const BigTitle('이 옷은 뭐예요?', maxLines: 2),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            children: [
              for (final (n, c) in itemCategories.indexed)
                SizedBox(
                  width: box.maxWidth / (box.maxWidth > 500 ? 6 : 3),
                  child: _KindTile(
                    c,
                    tilt: n.isEven ? -6 : 5,
                    selected: vm.kind == c,
                    onTap: () => vm.answer(kind: c),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Label('색'),
        if (noColor)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NameText('사진에서 색을 읽지 못했어요. 가까운 색을 골라 주세요.', maxLines: 4),
          )
        else
          Row(
            children: [
              if (vm.hex != null) ...[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: vm.draft.swatch,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: NameText(
                  vm.hex == null
                      ? '색을 읽는 중…'
                      : '${colorNameOf(vm.draft.swatch)}'
                            '${vm.colorByPhoto ? ' · 사진에서 읽었어요' : ''}',
                  style: text.titleSmall,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(56, 48),
                  // 글자의 오른쪽 끝을 화면 여백에 맞춘다
                  padding: const EdgeInsets.only(left: 16),
                  alignment: Alignment.centerRight,
                ),
                onPressed: () => setState(() => _showColors = !_showColors),
                child: Text(_showColors ? '접기' : '바꾸기'),
              ),
            ],
          ),
        if (_showColors || noColor)
          _Colors(
            selected: vm.hex,
            onPick: (h) => vm.answer(hex: h),
          ),
        const SizedBox(height: 20),
        _Label('두께'),
        _Chips(
          _warmthWords,
          selected: vm.warmth,
          onPick: (v) => vm.answer(warmth: v),
        ),
        const SizedBox(height: 16),
        _Label('느낌'),
        _Chips(
          _lookWords,
          selected: vm.look,
          onPick: (v) => vm.answer(look: v),
        ),
        const SizedBox(height: 16),
        _Label('무늬'),
        _Chips(
          const {false: '없어요', true: '있어요'},
          selected: vm.patterned,
          onPick: (v) => vm.answer(patterned: v),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// 찍은 사진이 스티커가 되는 자리와, 지금 무엇을 하는지 한 줄
class _PhotoSticker extends StatelessWidget {
  const _PhotoSticker(this.vm);

  final StyleOneViewModel vm;

  @override
  Widget build(BuildContext context) {
    final item = vm.draft;
    final cut = isSticker(item.image);
    return Column(
      children: [
        SizedBox(
          height: (MediaQuery.sizeOf(context).height * 0.225).clamp(140, 250),
          // 왜 움직이나: 사진에서 옷만 떼어져 스티커가 된 순간을 보여 준다.
          child: AnimatedSwitcher(
            duration: reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 320),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween(begin: 0.86, end: 1.0).animate(
                  CurvedAnimation(parent: a, curve: Curves.easeOutBack),
                ),
                child: child,
              ),
            ),
            child: Opacity(
              key: ValueKey(cut),
              opacity: vm.working && !cut ? 0.55 : 1,
              child: Tilted(
                cut ? -5 : 3,
                child: cut
                    ? ItemPicture(item)
                    : AspectRatio(
                        aspectRatio: 0.8,
                        child: ItemPicture(item, radius: 18),
                      ),
              ),
            ),
          ),
        ),
        if (vm.working || vm.cutFailed) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (vm.working) ...[
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: NameText(
                    !vm.working
                        ? '옷만 오리지 못했어요. 사진 그대로 쓸게요.'
                        : cut
                        ? '색을 읽는 중…'
                        : '옷만 오리는 중…',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 종류 하나 — 도안과 이름. 고른 것만 이름이 먹색 이름표가 된다
class _KindTile extends StatelessWidget {
  const _KindTile(
    this.kind, {
    required this.tilt,
    required this.selected,
    required this.onTap,
  });

  final String kind;
  final double tilt;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: kind,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            SizedBox(
              width: 72,
              height: 60,
              child: Tilted(
                tilt,
                child: Sticker(
                  shape: stickerOfItem(Item(id: '', name: '', category: kind)),
                  color: selected ? inkColor : const Color(0xFFB9BDC7),
                ),
              ),
            ),
            const SizedBox(height: 6),
            if (selected)
              StickerTag(kind)
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  kind,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// 하나만 고르는 알약 줄
class _Chips<T> extends StatelessWidget {
  const _Chips(this.options, {required this.selected, required this.onPick});

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    children: [
      for (final MapEntry(:key, :value) in options.entries)
        ChoiceChip(
          label: Text(value),
          selected: selected == key,
          onSelected: (_) => onPick(key),
        ),
    ],
  );
}

/// 옷에 흔한 색 — 옷 추가 화면과 같은 18가지
class _Colors extends StatelessWidget {
  const _Colors({required this.selected, required this.onPick});

  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: GridView.count(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 6,
      childAspectRatio: 1.15,
      children: [
        for (final MapEntry(key: name, value: hex) in clothColors.entries)
          Semantics(
            button: true,
            selected: selected == hex,
            label: name,
            excludeSemantics: true,
            onTap: () => onPick(hex),
            child: Material(
              color: _of(hex),
              child: InkWell(
                onTap: () => onPick(hex),
                child: selected == hex
                    ? Icon(Icons.check, color: onSwatch(_of(hex)))
                    : null,
              ),
            ),
          ),
      ],
    ),
  );

  static Color _of(String hex) =>
      Item(id: '', name: '', category: '', hex: hex).swatch;
}

/// 늘 아래에 있는 '코디 보기'
class _AskBar extends StatelessWidget {
  const _AskBar(this.vm);

  final StyleOneViewModel vm;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(sideOf(context), 8, sideOf(context), 12),
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          disabledBackgroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFF565B66),
        ),
        onPressed: vm.canStyle ? vm.showResult : null,
        child: Text(
          vm.working
              ? '옷을 준비하는 중…'
              : vm.kind == null
              ? '종류를 골라 주세요'
              : vm.hex == null
              ? '색을 골라 주세요'
              : '코디 보기',
        ),
      ),
    ),
  );
}

// ───────────────────────── 3. 결과 ─────────────────────────

class _Result extends StatelessWidget {
  const _Result(this.vm, {required this.openLink});

  final StyleOneViewModel vm;
  final Future<bool> Function(String https) openLink;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemViewModel>();
    return FutureBuilder<List<Item>>(
      future: items.itemsFuture,
      builder: (context, closet) {
        if (!closet.hasData && closet.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 120),
            child: LoadingView(label: '옷장을 여는 중…'),
          );
        }
        if (closet.hasError) {
          return ErrorView(message: '${closet.error}', onRetry: items.load);
        }
        return _loaded(context, items);
      },
    );
  }

  Widget _loaded(BuildContext context, ItemViewModel items) {
    vm.follow(items.itemOf(vm.one.id));
    final settings = context.watch<SettingsViewModel>();
    final weathers = context.watch<WeatherViewModel>();
    final plans = context.watch<PlanViewModel>();
    final text = Theme.of(context).textTheme;
    final city = settings.homeCity;
    final status = weathers.statusOf(city);
    final weather = weathers.day(city, plans.today);
    final ready = status != WeatherStatus.loading;
    // 옷장에 다른 옷이 없으면 고를 것도 없이 새 옷으로 맞춘다
    final alone = items.lastLoaded.every((i) => i.id == vm.one.id);
    final withNew = alone || vm.withNew;
    final looks = !ready
        ? const <OneLook>[]
        : vm.looksFor(
            closet: wearableOn(items.lastLoaded, plans.today), // 세탁 중인 옷은 뺀다
            weather: weather,
            liked: {for (final i in items.paletteItems) i.id},
            recentlyWorn: plans.wornAround(plans.today),
            taste: settings.myStyle,
            withNew: withNew,
          );
    final look = looks.isEmpty ? null : looks[vm.at];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('이렇게 입어요', maxLines: 2),
        const SizedBox(height: 4),
        NameText(_weatherLine(city, weather, status), style: text.bodyMedium),
        const SizedBox(height: 10),
        _Chips(
          {for (final o in Outing.values) o: o.label},
          selected: vm.outing,
          onPick: vm.setOuting,
        ),
        const SizedBox(height: 4),
        if (alone)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: NameText(
              '옷장${vm.fromPhoto ? '이 비어 있어' : '에 이 옷뿐이라'} 아직 없는 옷으로 맞췄어요.',
              maxLines: 3,
            ),
          )
        else
          _SourceSwitch(withNew: withNew, onPick: vm.setWithNew),
        const SizedBox(height: 14),
        if (!ready)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 100),
            child: LoadingView(label: '날씨에 맞게 고르는 중…'),
          )
        else if (look == null)
          _NoLook(vm, withNew: withNew)
        else
          ..._look(context, look, looks.length, items),
      ],
    );
  }

  static String _weatherLine(City city, DayWeather w, WeatherStatus status) =>
      switch (status) {
        WeatherStatus.loading => '날씨를 확인하는 중…',
        WeatherStatus.error => '날씨를 못 불러와 ${w.dayTemp}로 맞췄어요',
        WeatherStatus.ready =>
          '오늘 ${city.name} ${w.dayTemp}'
              '${w.isForecast ? ' · ${w.label}' : ''}',
      };

  List<Widget> _look(
    BuildContext context,
    OneLook look,
    int total,
    ItemViewModel items,
  ) {
    final text = Theme.of(context).textTheme;
    final one = vm.one;
    final fresh = [
      for (final i in look.items)
        if (isCatalog(i) && !i.owned) i,
    ];
    final notYet = [
      for (final i in fresh)
        if (!vm.isJarred(i, items.wishes)) i,
    ];
    final pinned = vm.isPinned(look.items);
    // 할 수 있는 일만, 중요한 것부터
    final actions = <(String, VoidCallback?)>[
      if (vm.fromPhoto) ('옷장에 넣기', () => _keep(context)),
      if (!vm.fromPhoto && look.items.every((i) => i.owned))
        (
          pinned ? '오늘 입기로 했어요' : '오늘 입기',
          pinned ? null : () => _wearToday(context, look.items),
        ),
      if (fresh.isNotEmpty)
        (
          notYet.isEmpty
              ? '항아리에 넣었어요'
              : notYet.length == 1
              ? '없는 옷 항아리에 넣기'
              : '없는 옷 ${notYet.length}개 항아리에 넣기',
          notYet.isEmpty ? null : () => _jar(context, notYet),
        ),
    ];
    final busy = vm.saving;
    final (firstLabel, firstTap) = actions.firstOrNull ?? ('', null);
    return [
      SizedBox(
        height: (MediaQuery.sizeOf(context).height * 0.42).clamp(260, 460),
        child: _Stage(look.items, one: one, onTap: (i) => _tapped(context, i)),
      ),
      const SizedBox(height: 16),
      for (final w in look.why)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: NameText(w, maxLines: 3, style: text.titleMedium),
        ),
      const SizedBox(height: 12),
      _Pair([
        if (firstLabel.isNotEmpty)
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 52),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              disabledBackgroundColor: Colors.white54,
              disabledForegroundColor: inkColor,
            ),
            onPressed: busy ? null : firstTap,
            child: Text(
              busy ? '저장하는 중…' : firstLabel,
              textAlign: TextAlign.center,
            ),
          ),
        if (total > 1)
          _WhitePill(
            '다른 코디 ${vm.at + 1}/$total',
            icon: Icons.shuffle,
            onPressed: busy ? null : vm.next,
          ),
      ]),
      for (final (label, tap) in actions.skip(1)) ...[
        const SizedBox(height: 8),
        _WhitePill(label, onPressed: busy ? null : tap),
      ],
      const SizedBox(height: 16),
      for (final c in look.cautions.take(2)) _Note(Icons.error_outline, c),
      if (look.missing.isNotEmpty)
        _Missing(look.missing, onNew: () => vm.setWithNew(true)),
      _Basics(look.basics),
      const SizedBox(height: 12),
      for (final i in look.items)
        _PieceRow(
          i,
          isOne: i.id == one.id,
          isNew: fresh.contains(i),
          onFind: fresh.contains(i) || i.id == one.id
              ? () => _findSheet(context, i)
              : null,
        ),
    ];
  }

  /// 내 옷은 상세로, 없는 옷과 방금 찍은 옷은 쇼핑몰 찾기로
  void _tapped(BuildContext context, Item i) {
    if (isCatalog(i) || i.id == photoItemId) {
      _findSheet(context, i);
    } else {
      Navigator.of(
        context,
      ).push(motionRoute<void>(context, ItemDetailScreen(card: i)));
    }
  }

  void _findSheet(BuildContext context, Item i) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Paper.butter,
    // 왜 움직이나: 보던 코디 위에 잠깐 얹힌 창이라, 내리면 닫힌다는 것을 알려 준다.
    sheetAnimationStyle: reduceMotion(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _ShopSheet(i, openLink: openLink),
  );

  void _say(ScaffoldMessengerState messenger, String words) => messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(words)));

  Future<void> _keep(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final items = context.read<ItemViewModel>();
    final ok = await vm.keep((d) => items.save(d, isNew: true));
    if (ok == null) return;
    _say(messenger, ok ? '옷장에 넣었어요.' : '저장하지 못했어요. 연결을 확인하고 다시 눌러 주세요.');
  }

  Future<void> _jar(BuildContext context, List<Item> fresh) async {
    final messenger = ScaffoldMessenger.of(context);
    final items = context.read<ItemViewModel>();
    final ok = await vm.putInJar(fresh, (d) => items.save(d, isNew: true));
    if (ok == null) return;
    _say(messenger, ok ? '위시 항아리에 넣었어요.' : '다 넣지 못했어요. 연결을 확인하고 다시 눌러 주세요.');
  }

  /// 오늘 화면의 '고정'과 같은 길(PlanViewModel.wear). 오늘 일정이 여럿이거나
  /// 이미 정한 옷이 있으면 어느 일정인지 먼저 묻는다
  Future<void> _wearToday(BuildContext context, List<Item> outfit) async {
    final messenger = ScaffoldMessenger.of(context);
    final plans = context.read<PlanViewModel>();
    final items = context.read<ItemViewModel>();
    if (outfit.any((i) => items.itemOf(i.id) == null)) {
      return _say(messenger, '옷장에서 사라진 옷이 있어요. 다른 코디를 골라 주세요.');
    }
    final today = plans.plansOn(plans.today);
    var plan = today.firstOrNull;
    if (today.length > 1 || (plan?.outfit.isNotEmpty ?? false)) {
      plan = await showModalBottomSheet<Plan>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: Paper.sage,
        // 왜 움직이나: 보던 코디 위에 잠깐 얹힌 창이라는 것을 알려 준다.
        sheetAnimationStyle: reduceMotion(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (_) => _PlanSheet(today),
      );
      if (plan == null) return;
    }
    final ok = await vm.pin(outfit, () async {
      await plans.wear(outfit, plan: plan, day: plans.today);
      // 다시 읽을 때까지 잠가 일정이 두 번 생기지 않게 한다
      await plans.plansFuture.then((_) {}, onError: (_) {});
    });
    if (ok == null) return;
    _say(
      messenger,
      !ok
          ? '코디를 저장하지 못했어요. 다시 시도해 주세요.'
          : plan == null
          ? '오늘 입을 옷으로 정했어요.'
          : '‘${plan.title}’에 입을 옷으로 정했어요.',
    );
  }
}

/// 내 옷장 | 새 옷도 — 고른 쪽만 흰 알약
class _SourceSwitch extends StatelessWidget {
  const _SourceSwitch({required this.withNew, required this.onPick});

  final bool withNew;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final (value, label) in const [(false, '내 옷장'), (true, '새 옷도')])
            Expanded(
              child: Semantics(
                button: true,
                selected: withNew == value,
                child: Material(
                  color: withNew == value ? Colors.white : Colors.transparent,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onPick(value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        heightFactor: 1,
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: withNew == value
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// 한 벌을 크게 붙인 자리 — 기준이 된 옷과 없는 옷에 이름표를 단다
class _Stage extends StatelessWidget {
  const _Stage(
    this.items, {
    required this.one,
    this.onTap,
    this.example = false,
  });

  final List<Item> items;
  final Item one;
  final ValueChanged<Item>? onTap;
  final bool example;

  /// 이름표 자리 — 콜라주에서 그 옷의 바깥쪽 가장자리 (0~1)
  static FractionalOffset _spot(String category, bool hasOuter) =>
      switch (category) {
        '아우터' => const FractionalOffset(0, 0.1),
        '상의' =>
          hasOuter
              ? const FractionalOffset(1, 0.06)
              : const FractionalOffset(0, 0.1),
        '원피스' =>
          hasOuter
              ? const FractionalOffset(1, 0.1)
              : const FractionalOffset(0.82, 0.32),
        '하의' => const FractionalOffset(1, 0.72),
        '신발' => const FractionalOffset(0, 0.98),
        _ => const FractionalOffset(0.55, 0.98),
      };

  @override
  Widget build(BuildContext context) {
    final hasOuter = items.any((i) => i.category == '아우터');
    final collage = OutfitCollage(
      items,
      key: ValueKey(items.map((i) => i.image.length + i.id.hashCode).join()),
      onTap: onTap,
    );
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: SizedBox(
          width: math.min(box.maxWidth, box.maxHeight * 1.2),
          height: box.maxHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: reduceMotion(context)
                    ? collage
                    // 왜 움직이나: '다른 코디'를 누르면 새 옷이 톡 붙어, 정말 바뀌었다는 것을 알아차리게 한다.
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        // 앞의 옷은 바로 떼어 두 벌이 겹쳐 보이지 않게
                        switchOutCurve: const Threshold(1),
                        layoutBuilder: (child, old) => Stack(
                          fit: StackFit.expand,
                          children: [...old, ?child],
                        ),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: ScaleTransition(
                            scale: Tween(begin: 0.93, end: 1.0).animate(
                              CurvedAnimation(
                                parent: a,
                                curve: Curves.easeOutBack,
                              ),
                            ),
                            child: child,
                          ),
                        ),
                        child: collage,
                      ),
              ),
              for (final i in items)
                if (i.id == one.id || !i.owned && !example)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: _spot(i.category, hasOuter),
                        child: i.id == one.id
                            ? const StickerTag('이 옷', tilt: -5)
                            : const StickerTag('없는 옷', tilt: 4, light: true),
                      ),
                    ),
                  ),
              if (example)
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: StickerTag('예시 사진이에요', tilt: 4, light: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 맞출 옷이 없을 때 — 무엇이 없는지와 다음 할 일
class _NoLook extends StatelessWidget {
  const _NoLook(this.vm, {required this.withNew});

  final StyleOneViewModel vm;
  final bool withNew;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 160, child: ItemPicture(vm.one)),
        const SizedBox(height: 20),
        NameText(
          withNew ? '이 자리에 맞는 옷을 찾지 못했어요' : '옷장에 맞출 옷이 아직 없어요',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: withNew
              ? () => vm.setOuting(Outing.daily)
              : () => vm.setWithNew(true),
          child: Text(withNew ? '일상으로 보기' : '새 옷으로 맞춰 보기'),
        ),
      ],
    ),
  );
}

/// 옆 글의 첫 줄과 높이를 맞춘다 — 글자를 키워도 그림이 위로 뜨지 않게
class _Line extends StatelessWidget {
  const _Line(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(20),
    child: Center(widthFactor: 1, child: child),
  );
}

/// 작은 그림이 붙은 한 줄
class _Note extends StatelessWidget {
  const _Note(this.icon, this.words);

  final IconData icon;
  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Line(Icon(icon, size: 17)),
        const SizedBox(width: 7),
        Expanded(child: NameText(words, maxLines: 4)),
      ],
    ),
  );
}

/// 옷장에 없어 비운 종류 — 새 옷으로 채워 볼 수 있다
class _Missing extends StatelessWidget {
  const _Missing(this.kinds, {required this.onNew});

  final List<String> kinds;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: NameText(
          '지금 입을 ${josa(kinds.join(', '), '이', '가')} 없어요',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: onNew,
        child: const Text('새 옷도 보기'),
      ),
    ],
  );
}

/// 코디 기본 3가지. StatefulWidget: 펼쳤는지는 여기서만 쓰는 값이다.
class _Basics extends StatefulWidget {
  const _Basics(this.basics);

  final List<Basic> basics;

  @override
  State<_Basics> createState() => _BasicsState();
}

class _BasicsState extends State<_Basics> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final kept = widget.basics.where((b) => b.kept).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Flexible(child: Text('코디 기본 3가지', style: text.titleSmall)),
                  const SizedBox(width: 8),
                  Text('$kept개 지켰어요', style: text.bodySmall),
                  Icon(_open ? Icons.expand_less : Icons.expand_more, size: 20),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final b in widget.basics)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Line(
                    Icon(
                      b.kept ? Icons.check_circle : Icons.circle_outlined,
                      size: 19,
                      semanticLabel: b.kept ? '지켰어요' : '넘었어요',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: NameText(b.rule)),
                  const SizedBox(width: 8),
                  _Line(Text('지금 ${b.now}', style: text.bodySmall)),
                ],
              ),
            ),
      ],
    );
  }
}

/// 입는 옷 한 줄 — 이름, 없는 옷과 기준 옷에는 쇼핑몰 찾기
class _PieceRow extends StatelessWidget {
  const _PieceRow(
    this.item, {
    required this.isOne,
    required this.isNew,
    required this.onFind,
  });

  final Item item;
  final bool isOne;
  final bool isNew;
  final VoidCallback? onFind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 글자를 크게 쓰면 단추를 이름 아래로 내려, 이름이 낱말 안에서 끊기지 않게 한다
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 12.5;
    final find = onFind == null
        ? null
        : TextButton(
            style: TextButton.styleFrom(
              foregroundColor: inkColor,
              backgroundColor: Colors.white,
              minimumSize: const Size(64, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: onFind,
            child: Text(isOne ? '비슷한 옷 찾기' : '쇼핑몰에서 찾기'),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ItemThumb(item, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameText(item.name, style: theme.textTheme.titleSmall),
                Text(
                  isOne
                      ? '이 옷'
                      : isNew
                      ? '없는 옷'
                      : item.owned
                      ? '내 옷'
                      : '위시',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (stacked) ?find,
              ],
            ),
          ),
          if (!stacked && find != null) ...[const SizedBox(width: 8), find],
        ],
      ),
    );
  }
}

/// 쇼핑몰로 나가는 창 — 결과는 그 쇼핑몰에서 본다.
/// StatefulWidget: 열지 못했다는 안내는 이 창에서만 쓴다 (알림 띠는 창 뒤에 가린다).
class _ShopSheet extends StatefulWidget {
  const _ShopSheet(this.item, {required this.openLink});

  final Item item;
  final Future<bool> Function(String https) openLink;

  @override
  State<_ShopSheet> createState() => _ShopSheetState();
}

class _ShopSheetState extends State<_ShopSheet> {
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

/// 오늘 일정이 여럿이거나 이미 옷을 정했을 때 — 어느 일정에 입을지
class _PlanSheet extends StatelessWidget {
  const _PlanSheet(this.plans);

  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('어느 일정에 입을까요?', style: text.titleLarge),
            const SizedBox(height: 14),
            for (final p in plans)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(p),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NameText(
                            [if (p.time.isNotEmpty) p.time, p.title].join(' '),
                            style: text.titleMedium,
                          ),
                          if (p.outfit.isNotEmpty)
                            const NameText('정해 둔 옷을 이 코디로 바꿔요'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
