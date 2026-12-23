// 화면 — 영감: 오늘 날씨에 맞는 코디를 겉옷 · 윗옷 · 아래옷 · 신발 블록으로 권하고, 손으로 바꿔 보고, 오늘 옷으로 고정한다.
// 위시나 아직 없는 옷(도감)을 한 벌 끼워 보거나, 마음에 든 코디 사진과 비슷한 내 옷을 블록에 올릴 수도 있다.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../data/catalog_items.dart';
import '../data/photo_color.dart' show hexOf;
import '../logic/inspire.dart';
import '../logic/outfit.dart' show targetFor;
import '../logic/recommend_blocks.dart';
import '../logic/taste.dart';
import '../logic/wear_log.dart';
import '../models/item.dart';
import '../models/look_photo.dart';
import '../models/my_style.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/look_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/color_match.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_blocks.dart';
import '../widgets/photo_source.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'item_form_screen.dart';
import 'today_screen.dart' show reservedOn;

/// StatefulWidget: 고른 블록 · 고정 · 어디까지 봤는지는 이 화면만 쓰는 값이라 setState로 바꾼다.
class InspireScreen extends StatefulWidget {
  const InspireScreen({super.key});

  @override
  State<InspireScreen> createState() => _InspireScreenState();
}

class _InspireScreenState extends State<InspireScreen> {
  final _scroll = ScrollController();
  final Set<BlockSlot> _locked = {};
  Blocks _chosen = {}; // 고른 옷. 고르기 전에는 가장 좋은 추천을 보여 준다
  bool _byHand = false; // 손으로 고른 옷이 섞였는지 — 날씨가 바뀌어도 지키려고 적어 둔다
  IdeaSource _source = IdeaSource.mine;
  String _note = ''; // 막대에 잠깐 적는 안내 (다음에 무언가 누르면 지운다)

  List<BlockIdea> _ideas = const []; // 좋은 순서의 추천
  final Map<String, BlockIdea> _known = {}; // 지금 날씨에서 권한 코디와 그 이유
  final Set<String> _seen = {}; // '다른 추천'으로 이미 본 코디
  String _day = '', _basis = '', _limits = ''; // 추천을 만든 조건 — 달라지면 새로 만든다
  final Set<String> _promised = {}; // 오늘 입기로 해서 블록에 올린 옷

  final _below = GlobalKey(); // 블록 아래의 의견 자리
  final _looks = GlobalKey(); // '사진 따라 입기' 자리
  int _spin = 0;
  bool _saving = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 쇼핑 화면에서 '블록에서 입어 보기'로 넘어온 옷
    final item = context.watch<HomeTab>().takeTryOn();
    final slot = item == null ? null : _slotOf(item);
    if (item == null || slot == null) return;
    _keepShown(); // 위시가 섞인 목록에서 다시 고르지 않게, 먼저 굳힌다
    if (isCatalog(item)) {
      _source = IdeaSource.catalog;
    } else if (!item.owned && _source == IdeaSource.mine) {
      _source = IdeaSource.wishes;
    }
    _place({slot: item});
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// 옷이 놓일 블록. 포인트(가방 · 목도리)는 블록이 없어 null이다.
  static BlockSlot? _slotOf(Item item) => isDress(item)
      ? BlockSlot.top
      : BlockSlot.values.where((s) => s.category == item.category).firstOrNull;

  BlockOptions _optionsOf(ItemViewModel vm) => blockOptions(
    ideaItems(
      _source,
      // 세탁 중인 옷은 뺀다
      closet: wearableOn(vm.lastLoaded, context.read<PlanViewModel>().today),
      wishes: vm.wishes,
      catalog: catalogFor(
        context.read<SettingsViewModel>().myStyle,
        vm.lastLoaded,
      ),
    ),
  );

  /// 지금 옷장과 날씨에서 보여 줄 것 — 추천은 조건이 바뀐 때에만 다시 만든다
  ({BlockOptions options, Blocks blocks, _Today today}) _now() {
    final vm = context.read<ItemViewModel>();
    final today = _Today.of(context, listen: false);
    final options = _optionsOf(vm);

    // 날씨나 그날의 분위기가 바뀌면 추천도 따라간다. 손으로 고른 것과 고정한 것은 둔다
    if (today.key != _day) {
      _day = today.key;
      if (!_byHand) _chosen = _lockedOf(_chosen);
    }
    _keepPromises(vm.lastLoaded, context.read<PlanViewModel>().today);
    // 옷장에서 지운 옷은 고정도 풀린다
    if (!_saving) {
      _locked.removeWhere(
        (s) =>
            !_chosen.containsKey(s) ||
            !options[s]!.any((i) => i?.id == _chosen[s]?.id),
      );
    }

    final liked = {for (final i in vm.paletteItems) i.id};
    final basis = [
      _day,
      '${today.taste.toJson()} ${today.free}', // 내 스타일을 바꾸면 추천도 새로 만든다
      ...liked,
      '/',
      ...today.recentlyWorn,
      for (final i in vm.lastLoaded.followedBy(vm.wishes))
        '${i.id} ${i.name} ${i.category} ${i.warmth} ${i.look} ${i.hex} ${i.laundry}',
    ].join('|');
    final limits = [
      _source.name,
      for (final s in _locked) '${s.name}:${_chosen[s]?.id}',
    ].join('|');
    if (basis != _basis || limits != _limits) {
      if (basis != _basis) _known.clear();
      _basis = basis;
      _limits = limits;
      _seen.clear();
      _ideas = recommendBlocks(
        options: options,
        current: _lockedOf(placeBlocks(options, _chosen)),
        locked: _locked,
        weather: today.weather,
        look: today.look,
        liked: liked,
        recentlyWorn: today.recentlyWorn,
        taste: today.taste,
        free: today.free,
      );
      for (final i in _ideas) {
        _known[ideaKey(i.blocks)] = i;
      }
    }
    final blocks = placeBlocks(
      options,
      _chosen,
      ideas: [for (final i in _ideas) i.blocks],
    );
    return (options: options, blocks: blocks, today: today);
  }

  Blocks _lockedOf(Blocks from) => {
    for (final s in _locked)
      if (from.containsKey(s)) s: from[s],
  };

  /// 오늘 입기로 한 옷을 블록에 올리고 고정한다. 한 번 올린 뒤에는 고정을 풀 수 있다
  void _keepPromises(List<Item> closet, DateTime day) {
    // 자리가 겹치는 약속은 오늘 탭과 똑같이 하나만 남긴다
    final due = {
      for (final i in reservedOn(closet, day).use)
        if (_slotOf(i) != null) i.id: i,
    };
    // 날이 바뀌었거나 약속이 없어진 옷
    for (final id in _promised.difference(due.keys.toSet())) {
      _promised.remove(id);
      _locked.removeWhere((s) => _chosen[s]?.id == id);
    }
    for (final item in due.values) {
      if (!_promised.add(item.id)) continue;
      final slot = _slotOf(item)!;
      if (slot == BlockSlot.bottom && isDress(_chosen[BlockSlot.top])) {
        _chosen = {..._chosen}..remove(BlockSlot.top); // 바지를 덮지 않게
        _locked.remove(BlockSlot.top);
      }
      _chosen = {..._chosen, slot: item};
      _locked.add(slot);
      if (isDress(item)) _locked.remove(BlockSlot.bottom);
    }
  }

  /// 저절로 놓여 있던 옷까지 고른 것으로 굳힌다 → 한 자리만 바꿔도 다른 자리가 따라 바뀌지 않는다
  void _keepShown() {
    final now = _now();
    _note = '';
    _chosen = {
      for (final s in BlockSlot.values)
        if (now.options[s]!.isNotEmpty) s: now.blocks[s],
    };
  }

  /// 옷을 블록에 놓는다. 원피스가 덮은 자리에 아래옷을 놓으면, 보이도록 윗옷도 바꾼다.
  void _place(Blocks picked) {
    _keepShown();
    _byHand = true;
    _chosen = {..._chosen, ...picked};
    if (isDress(picked[BlockSlot.top])) _locked.remove(BlockSlot.bottom);
    if (picked[BlockSlot.bottom] == null) return;
    final options = _optionsOf(context.read<ItemViewModel>());
    if (!isDress(placeBlocks(options, _chosen)[BlockSlot.top])) return;
    // 되도록 오늘 추천에 나온 윗옷으로
    final top = [
      for (final i in _ideas) i.blocks[BlockSlot.top],
      ...options[BlockSlot.top]!,
    ].nonNulls.where((i) => !isDress(i)).firstOrNull;
    if (top != null) {
      _chosen = {..._chosen, BlockSlot.top: top};
      _locked.remove(BlockSlot.top);
      return;
    }
    // 그리는 도중일 수 있어 한 프레임 뒤에 알린다
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('원피스가 아래옷 자리를 덮고 있어요. 윗옷을 담으면 함께 맞춰 볼 수 있어요.'),
        ),
      );
    });
  }

  /// 고정한 블록인지. 고정한 원피스에 덮인 아래옷 자리와, 고정한 아래옷을 덮을 원피스도 막는다.
  bool _isKept(BlockSlot slot, Item? item) {
    if (_locked.contains(slot)) return true;
    if (isDress(item)) return _locked.contains(BlockSlot.bottom);
    if (slot != BlockSlot.bottom || !_locked.contains(BlockSlot.top)) {
      return false;
    }
    return isDress(_now().blocks[BlockSlot.top]);
  }

  void _pick(BlockSlot slot, Item? item) => setState(() {
    _keepShown();
    _byHand = true;
    _chosen = {..._chosen, slot: item};
    // 원피스가 덮은 아래옷은 보이지 않으니 고정도 푼다
    if (isDress(item)) _locked.remove(BlockSlot.bottom);
  });

  void _toggleLock(BlockSlot slot) => setState(() {
    _keepShown();
    if (!_locked.remove(slot)) _locked.add(slot);
  });

  /// 순위를 따라 다음 추천을 보여 준다. 다 봤으면 가장 좋은 것부터 다시
  void _next() {
    final now = _now();
    final shown = ideaKey(now.blocks);
    final keys = [for (final i in _ideas) ideaKey(i.blocks)];
    if (keys.every((k) => k == shown)) {
      setState(() => _note = '지금 옷과 고정으로는 이 추천뿐이에요');
      return;
    }
    final all = keys.every((k) => k == shown || _seen.contains(k));
    final next = nextIdea(_ideas, now.blocks, _seen)!;
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _chosen = {
        ..._chosen,
        for (final MapEntry(key: s, value: i) in next.entries)
          if (i != null || s == BlockSlot.outer) s: i,
      };
      _byHand = false;
      _note = all ? '추천을 다 봤어요. 가장 좋은 것부터 다시예요' : '';
      _spin++;
    });
  }

  /// 어떤 옷까지 넣을지 바꾸고, 그 안에서 가장 좋은 추천을 보여 준다. 고정한 블록은 그대로 둔다
  void _setSource(IdeaSource source, List<Item> wishes) {
    if (source == _source) return;
    if (source == IdeaSource.wishes && wishes.isEmpty) {
      final tab = context.read<HomeTab>();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('위시 항아리가 아직 비어 있어요.'),
          persist: false, // 버튼이 있어도 잠시 뒤 사라져 막대를 가리지 않는다
          action: SnackBarAction(
            label: '담으러 가기',
            onPressed: () => tab.go(HomeTab.shop),
          ),
        ),
      );
      return;
    }
    setState(() {
      _source = source;
      _chosen = _lockedOf(_chosen);
      _byHand = false;
      final shown = outfitOf(_now().blocks);
      // 날씨에 안 맞는 위시는 권하지 않는다. 왜 안 보이는지는 말한다
      _note = source == IdeaSource.wishes && shown.every((i) => i.owned)
          ? '오늘 날씨에 맞는 위시가 없어요. 화살표로 볼 수 있어요'
          : '';
    });
  }

  /// 블록 아래에 접혀 있던 [target]까지 내려간다
  void _reveal(GlobalKey target) {
    final to = target.currentContext;
    if (to == null) return;
    // 왜 움직이나: 블록 아래로 내려가는 모습을 보여 줘, 위로 밀면 블록으로 돌아온다는 것을 안다.
    unawaited(
      Scrollable.ensureVisible(
        to,
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _addItem(BlockSlot slot) => Navigator.of(context).push(
    motionRoute(
      context,
      ItemFormScreen(
        // 색은 비워 둔다 → 고르지 않은 회색이 그대로 저장되지 않게
        prefill: Item(id: '', name: '', category: slot.category, hex: '#'),
      ),
    ),
  );

  Future<void> _wear(List<Item> outfit) async {
    final dreams = outfit.where(isCatalog).toList();
    if (dreams.isNotEmpty) return _offerWish(dreams);
    final wishes = outfit.where((i) => !i.owned).toList();
    if (wishes.isNotEmpty) return _explainWish(wishes);

    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _keepShown(); // 저장하면 일정이 바뀌는데, 그래도 이 코디가 그대로 보인다
      _saving = true;
    });
    try {
      // 일정을 다 읽은 뒤에 오늘 일정이 있는지 본다. 앞서 실패했으면 한 번 다시 읽는다
      try {
        await vm.plansFuture;
      } catch (_) {
        vm.load();
        await vm.plansFuture;
      }
      if (!mounted) return;
      final plans = vm.plansOn(vm.today);
      Plan? plan;
      if (plans.isNotEmpty) {
        final choice = await showModalBottomSheet<({Plan? plan})>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          // 왜 움직이나: 블록 위에 잠깐 얹힌 목록이라, 내리면 그만둘 수 있다는 것을 알려 준다.
          sheetAnimationStyle: reduceMotion(context)
              ? AnimationStyle.noAnimation
              : null,
          builder: (_) => _PlanSheet(plans),
        );
        if (choice == null) return;
        plan = choice.plan;
      }
      _byHand = true; // 정한 뒤에는 날씨가 바뀌어도 그대로 둔다
      await vm.wear(outfit, plan: plan, day: vm.today);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            plan == null
                ? '오늘은 이 코디로 고정했어요.'
                : "'${plan.title}' 일정에 이 코디를 고정했어요.",
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장하지 못했어요. 잠시 뒤 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _explainWish(List<Item> wishes) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('아직 옷장에 없는 옷이에요'),
        content: Text(
          '위시: ${wishes.map((i) => i.name).join(', ')}\n\n'
          '맞춰 보기만 할 수 있고, 오늘 코디로 고정할 수는 없어요. '
          '쇼핑 탭에서 살지 말지 살펴볼까요?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('쇼핑 탭으로'),
          ),
        ],
      ),
    );
    if (go == true && mounted) context.read<HomeTab>().go(HomeTab.shop);
  }

  /// 아직 없는 옷은 입을 수 없다고 말하고, 위시 항아리에 담아 둘지 묻는다
  Future<void> _offerWish(List<Item> dreams) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('아직 없는 옷이 있어요'),
        content: Text(
          '${dreams.map((i) => i.name).join(', ')}\n\n'
          '맞춰 보기만 할 수 있고, 오늘 코디로 고정할 수는 없어요. '
          '마음에 들면 위시 항아리에 담아 두고 천천히 생각해 보세요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('항아리에 담기'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    final vm = context.read<ItemViewModel>();
    final tab = context.read<HomeTab>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _keepShown();
      _byHand = true;
      _saving = true;
    });
    try {
      for (final item in dreams) {
        // 같은 사진의 옷이 이미 있으면 또 담지 않는다
        final has = [
          ...vm.lastLoaded,
          ...vm.wishes,
        ].any((i) => i.image == item.image);
        if (has) continue;
        final saved = await vm.save(
          item.copyWith(id: '', owned: false),
          isNew: true,
        );
        // 목록을 다시 읽은 뒤 바꿔 끼워, 블록에는 방금 담은 위시가 그대로 남는다 (못 읽으면 화면이 알린다)
        await vm.itemsFuture.then<void>((_) {}, onError: (_) {});
        final slot = _slotOf(item)!;
        if ((_chosen[slot]?.id ?? item.id) == item.id) {
          _chosen = {..._chosen, slot: saved};
        }
      }
      messenger.showSnackBar(
        SnackBar(
          content: const Text('위시 항아리에 담았어요.'),
          persist: false, // 버튼이 있어도 잠시 뒤 사라져 막대를 가리지 않는다
          action: SnackBarAction(
            label: '쇼핑 탭으로',
            onPressed: () => tab.go(HomeTab.shop),
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('항아리에 담지 못했어요. 잠시 뒤 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openLook(LookPhoto look) async {
    final picked = await Navigator.of(
      context,
    ).push<Blocks>(motionRoute(context, LookScreen(look)));
    if (picked == null || !mounted) return;
    final free = {
      for (final MapEntry(key: slot, value: item) in picked.entries)
        if (!_isKept(slot, item)) slot: item,
    };
    final kept = [
      for (final s in picked.keys)
        if (_locked.contains(s)) s.label,
    ].join(' · ');
    setState(() => _place(free));
    // 블록이 보이는 맨 위로 돌아간다
    _scroll.jumpTo(0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          free.isEmpty
              ? '고정한 블록이라 그대로 뒀어요. 고정을 풀면 올릴 수 있어요.'
              : '사진과 가장 가까운 옷을 블록에 올렸어요.'
                    '${kept.isEmpty ? '' : ' 고정한 $kept은 그대로 뒀어요.'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    _Today.of(context); // 날씨 · 일정 · 도시가 바뀌면 다시 그린다
    final day = Theme.of(context); // 메뉴(☰)는 밤 화면이 아니다
    final side = sideOf(context);

    return FutureBuilder<List<Item>>(
      future: vm.itemsFuture,
      builder: (context, snapshot) {
        // 위시를 담는 동안에는 블록을 치우지 않는다
        final loading =
            snapshot.connectionState != ConnectionState.done &&
            !(_saving && snapshot.hasData);
        final wishes = [
          for (final i in vm.wishes)
            if (i.category != '포인트') i, // 포인트 블록은 없다
        ];
        final (:options, :blocks, :today) = _now();
        final nothing = options.values.every((l) => l.isEmpty);
        final ready = !loading && !snapshot.hasError && !nothing;
        final outfit = outfitOf(blocks);
        // 날씨를 읽는 중이면 아직 추천이라고 말하지 않는다
        final waiting = today.status == WeatherStatus.loading;
        final idea = waiting ? null : _known[ideaKey(blocks)];
        final remarks = today.remarksFor(outfit);
        // 아래 줄에는 한 가지만: 추천이면 날씨와 옷, 손으로 고른 것이면 고칠 점부터
        final summary = _note.isNotEmpty
            ? (good: false, text: _note)
            : waiting
            ? (good: false, text: '오늘 날씨를 확인하는 중이에요…')
            : idea != null
            ? (good: true, text: headline(idea, today.weather))
            : remarks.where((r) => !r.good).firstOrNull ?? remarks.firstOrNull;
        final canMove =
            _ideas.isNotEmpty &&
            BlockSlot.values.any(
              (s) => !_locked.contains(s) && options[s]!.length > 1,
            );

        return _Night(
          child: Scaffold(
            appBar: AppBar(
              title: const Text('영감'),
              toolbarHeight: 56,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              actions: [
                if (ready) _WeatherTag(today),
                IconButton(
                  tooltip: '사진 따라 입기로 내려가기',
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  onPressed: () => _reveal(_looks),
                ),
                const SizedBox(width: 4),
              ],
            ),
            drawer: Theme(data: day, child: const AppDrawer()),
            body: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.only(
                        bottom: ready ? 32 : bottomOf(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (loading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 120),
                              child: LoadingView(label: '옷장을 여는 중…'),
                            )
                          else if (snapshot.hasError)
                            ErrorView(
                              message: '${snapshot.error}',
                              onRetry: () => reloadAll(context),
                            )
                          else ...[
                            _SourceRow(
                              _source,
                              onSelected: (s) => _setSource(s, wishes),
                            ),
                            if (nothing)
                              _EmptyCloset(
                                onAdd: () => _addItem(BlockSlot.top),
                                onBrowse: () =>
                                    _setSource(IdeaSource.catalog, wishes),
                              )
                            else ...[
                              OutfitBlocks(
                                options: options,
                                blocks: blocks,
                                locked: _locked,
                                spin: _spin,
                                height: box.maxHeight - _SourceRow.height,
                                onPick: _pick,
                                onLock: _toggleLock,
                                onAdd: _addItem,
                                bareNote: waiting ? null : today.bareNote,
                                promised: {
                                  for (final i in outfit)
                                    if (today.promised(i)) i.id,
                                },
                              ),
                              Padding(
                                key: _below,
                                padding: EdgeInsets.fromLTRB(side, 28, side, 0),
                                child: _Remarks(outfit, today, idea),
                              ),
                            ],
                          ],
                          Padding(
                            key: _looks,
                            padding: EdgeInsets.fromLTRB(side, 40, side, 0),
                            child: _LookSection(onOpen: _openLook),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // 스크롤해도 늘 손닿는 곳에 둔다
                if (ready)
                  _NightBar(
                    summary: summary,
                    saving: _saving,
                    onSummary: () => _reveal(_below),
                    onNext: canMove ? _next : null,
                    onWear: _saving || outfit.isEmpty
                        ? null
                        : () => _wear(outfit),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 밤 바탕에서 쓰는 색 — 글자는 희게, 알약은 흰색 하나만 눈에 띄게
class _Night extends StatelessWidget {
  const _Night({required this.child});

  final Widget child;

  static const raised = Color(0xFF2A2C31); // 밤 위에 한 겹 올린 면
  static const soft = Color(0xFFB9BDC6); // 덜 중요한 글자

  @override
  Widget build(BuildContext context) {
    final day = Theme.of(context);
    Color onChip(Set<WidgetState> s) =>
        s.contains(WidgetState.selected) ? inkColor : Colors.white;
    return Theme(
      data: day.copyWith(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Paper.night,
        colorScheme: day.colorScheme.copyWith(
          brightness: Brightness.dark,
          primary: Colors.white,
          onPrimary: inkColor,
          surface: raised,
          onSurface: Colors.white,
          onSurfaceVariant: soft,
          surfaceContainerLow: raised,
          surfaceContainer: raised,
          surfaceContainerHigh: raised,
          secondaryContainer: raised,
          onSecondaryContainer: Colors.white,
          outline: soft,
          outlineVariant: const Color(0xFF44474E),
        ),
        textTheme: day.textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        appBarTheme: day.appBarTheme.copyWith(
          foregroundColor: Colors.white,
          titleTextStyle: day.appBarTheme.titleTextStyle?.copyWith(
            color: Colors.white,
          ),
        ),
        inputDecorationTheme: day.inputDecorationTheme.copyWith(
          fillColor: Paper.night,
        ),
        chipTheme: day.chipTheme.copyWith(
          color: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : raised,
          ),
          labelStyle: day.textTheme.labelLarge?.copyWith(
            fontSize: 14,
            color: WidgetStateColor.resolveWith(onChip),
          ),
          iconTheme: const IconThemeData(color: Colors.white, size: 18),
        ),
      ),
      child: child,
    );
  }
}

/// 추천이 보고 있는 오늘 날씨 — 예) '체감 1° · 바람 8m/s'. 누르는 것이 아니라 알려 주는 이름표다
class _WeatherTag extends StatelessWidget {
  const _WeatherTag(this.today);

  final _Today today;

  @override
  Widget build(BuildContext context) {
    final w = today.weather;
    final waiting = today.status == WeatherStatus.loading;
    final wind = w.windText.replaceFirst('최대', '바람').replaceFirst('순간', '돌풍');
    return MediaQuery.withClampedTextScaling(
      // 위 막대의 제목을 밀어내지 않고 한 줄 안에 머문다
      maxScaleFactor: MediaQuery.sizeOf(context).width < 380 ? 1 : 1.3,
      child: StickerTag(
        waiting
            ? '날씨 확인 중'
            : [
                w.dayTemp.replaceFirst('낮 ', ''),
                if (w.isWindy) wind,
              ].join(' · '),
        icon: waiting || !w.isForecast ? Icons.cloud_outlined : w.icon,
        tilt: -2,
        light: true,
      ),
    );
  }
}

/// 어떤 옷까지 넣을지 — 내 옷만 · 위시도 · 없는 옷도
class _SourceRow extends StatelessWidget {
  const _SourceRow(this.source, {required this.onSelected});

  static const height = 52.0;

  final IdeaSource source;
  final ValueChanged<IdeaSource> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: MouseDrag(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: sideOf(context)),
        child: Row(
          children: [
            for (final s in IdeaSource.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s.label),
                  selected: s == source,
                  onSelected: (_) => onSelected(s),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// 블록 아래의 막대 — 지금 코디에 대한 한마디와 다른 추천 · 오늘 고정
class _NightBar extends StatelessWidget {
  const _NightBar({
    required this.summary,
    required this.saving,
    required this.onSummary,
    required this.onNext,
    required this.onWear,
  });

  final Remark? summary;
  final bool saving;
  final VoidCallback onSummary;
  final VoidCallback? onNext;
  final VoidCallback? onWear;

  @override
  Widget build(BuildContext context) {
    final side = sideOf(context);
    final summary = this.summary;
    final label = Theme.of(context).textTheme.titleMedium;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        summary == null ? 10 : 0,
        side,
        MediaQuery.paddingOf(context).bottom + 14,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (summary != null)
            Tooltip(
              message: '이 조합에 대한 의견 모두 보기',
              child: InkWell(
                onTap: onSummary,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Icon(
                        summary.good ? Icons.check : Icons.info_outline,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          summary.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _Night.raised,
                    foregroundColor: Colors.white,
                    textStyle: label,
                  ),
                  onPressed: onNext,
                  icon: const Icon(Icons.shuffle),
                  label: const FittedBox(child: Text('다른 추천')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(textStyle: label),
                  onPressed: onWear,
                  child: FittedBox(
                    child: Text(
                      saving ? '저장 중…' : '오늘 고정',
                      semanticsLabel: saving ? null : '오늘은 이 코디로 고정하기',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 오늘의 조건 — 날씨 · 오늘 할 일의 분위기 · 요즘 입은 옷. 오늘 탭과 같은 것을 본다
class _Today {
  const _Today({
    required this.day,
    required this.city,
    required this.status,
    required this.weather,
    required this.look,
    required this.usualLook,
    required this.recentlyWorn,
    required this.taste,
    required this.free,
  });

  /// 버튼을 눌렀을 때처럼 그리는 중이 아니면 [listen]을 끈다
  factory _Today.of(BuildContext context, {bool listen = true}) {
    T of<T>() => Provider.of<T>(context, listen: listen);
    final plans = of<PlanViewModel>();
    final weather = of<WeatherViewModel>();
    final closet = of<ItemViewModel>().lastLoaded;
    final today = plans.plansOn(plans.today);
    // 아직 옷을 안 정한 일정부터 생각한다
    final plan =
        today.where((p) => p.outfit.isEmpty).firstOrNull ?? today.firstOrNull;
    final settings = of<SettingsViewModel>();
    final city = settings.cityOf(plan?.city ?? '');
    final taste = settings.myStyle;
    final usual = recentStyle(plans.plans, closet, plans.today).look;
    return _Today(
      day: dayKey(plans.today),
      city: city,
      status: weather.statusOf(city),
      weather: weather.day(city, plans.today),
      // 오늘 탭과 같은 기준
      look: plan?.look ?? freeDayLook(taste, plans.today).look,
      usualLook: usual,
      recentlyWorn: plans.wornAround(plans.today, exceptPlan: plan?.id),
      taste: taste,
      free: plan == null,
    );
  }

  final String day; // 'yyyy-MM-dd'
  final City city;
  final WeatherStatus status;
  final DayWeather weather;
  final String look; // 오늘 어울리는 분위기
  final String? usualLook;
  final Set<String> recentlyWorn;
  final MyStyle taste; // 내 스타일
  final bool free; // 일정이 없는 날

  /// 추천이 달라지는 날씨와 분위기를 한 줄로 — 달라졌는지 견줄 때 쓴다
  String get key => [
    day,
    look,
    weather.code,
    weather.high,
    weather.low,
    weather.feels,
    weather.feelsHigh,
    weather.windText,
    weather.isWindy,
    weather.rainChance,
    weather.isForecast,
  ].join(' ');

  /// 오늘 입기로 한 옷인지
  bool promised(Item i) => i.owned && i.wearOn.contains(day);

  /// 겉옷이 필요 없는 날이면 그 까닭
  String? get bareNote => targetFor(weather, look).outer > 0
      ? null
      : weather.feels >= 23
      ? '더운 날이라 겉옷은 뺐어요'
      : '겉옷 없이 딱 좋은 날이에요';

  /// 아직 불러오는 중이면 날씨 의견을 미룬다 (평년 기온으로 말했다가 바뀌지 않게)
  List<Remark> remarksFor(List<Item> outfit) => remarksOn(
    outfit,
    status == WeatherStatus.loading ? null : weather,
    usualLook: usualLook,
  );

  /// 예보가 아니면 예보가 아니라고 말한다 (평년 기온은 서울 기준)
  String get line {
    final temp = '${weather.high.round()}° / ${weather.low.round()}°';
    if (weather.isForecast) return '${city.name} · ${weather.label} · $temp';
    return switch (status) {
      WeatherStatus.loading => '${city.name} 날씨를 불러오는 중…',
      WeatherStatus.error => '날씨를 불러오지 못했어요 · 서울 평년 기온 $temp 기준',
      WeatherStatus.ready => '예보 없음 · 서울 평년 기온 $temp 기준',
    };
  }
}

/// 블록 아래의 살아 있는 의견 — 옷을 바꿀 때마다 다시 계산한다
class _Remarks extends StatelessWidget {
  const _Remarks(this.outfit, this.today, this.idea);

  final List<Item> outfit;
  final _Today today;
  final BlockIdea? idea; // 놓인 옷이 추천이면 그 이유, 손으로 바꿨으면 null

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plans = context.watch<PlanViewModel>();
    final closet = context.watch<ItemViewModel>().lastLoaded;

    final idea = this.idea;
    final remarks = idea == null
        ? today.remarksFor(outfit)
        : [
            for (final t in idea.reasons) (good: true, text: t),
            for (final t in idea.cautions) (good: false, text: t),
          ];
    final dreams = outfit.where(isCatalog).map((i) => i.name).join(', ');

    Widget row(
      IconData icon,
      String text, {
      bool strong = true,
      Widget? action,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: strong ? null : _Night.soft),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 15,
                color: strong ? null : _Night.soft,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: StickerTag(
                today.line,
                icon: today.weather.isForecast
                    ? today.weather.icon
                    : Icons.cloud_outlined,
                tilt: -2,
                light: true,
              ),
            ),
            if (today.status == WeatherStatus.error)
              IconButton(
                tooltip: '날씨 다시 불러오기',
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    context.read<WeatherViewModel>().refresh(today.city),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          idea == null ? '이 조합은 어때요?' : '이렇게 고른 이유',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        for (final r in remarks)
          row(r.good ? Icons.check : Icons.info_outline, r.text),
        if (dreams.isNotEmpty)
          row(Icons.shopping_bag_outlined, '아직 없는 옷이에요: $dreams'),
        FutureBuilder<List<Plan>>(
          future: plans.plansFuture,
          builder: (context, snapshot) => row(
            Icons.person_outline,
            snapshot.connectionState != ConnectionState.done
                ? '평소 스타일을 살펴보는 중…'
                : snapshot.hasError
                ? '일정을 불러오지 못해 평소 스타일은 볼 수 없어요.'
                : usualStyleLine(
                    recentStyle(snapshot.data!, closet, plans.today),
                  ),
            strong: false,
            action:
                snapshot.hasError &&
                    snapshot.connectionState == ConnectionState.done
                ? IconButton(
                    tooltip: '일정 다시 불러오기',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => reloadAll(context),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// 옷장이 비었을 때 — 옷을 넣거나, 없는 옷으로 먼저 구경한다
class _EmptyCloset extends StatelessWidget {
  const _EmptyCloset({required this.onAdd, required this.onBrowse});

  final VoidCallback onAdd;
  final VoidCallback onBrowse;

  /// 맛보기로 붙여 두는 도감의 옷 (종류마다 하나)
  static final _samples = [
    for (final c in const ['상의', '아우터', '하의', '신발'])
      ?catalogItems.where((i) => i.category == c).firstOrNull,
  ].take(3).toList();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(sideOf(context), 12, sideOf(context), 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 230,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  for (final (n, i) in _samples.indexed)
                    Positioned(
                      left: box.maxWidth * 0.28 * n,
                      width: box.maxWidth * 0.44,
                      top: n.isEven ? 0 : 34,
                      bottom: n.isEven ? 30 : 0,
                      child: Tilted(n.isEven ? -8 : 7, child: ItemPicture(i)),
                    ),
                  const Positioned(
                    right: 0,
                    bottom: 16,
                    child: StickerTag('아직 없어요', tilt: -5, light: true),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '옷장이 아직\n비어 있어요',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text('윗옷부터 하나 넣으면 블록으로 맞춰 볼 수 있어요.\n아직 없는 옷으로 먼저 추천받아도 좋아요.'),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('윗옷 추가'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _Night.raised,
            foregroundColor: Colors.white,
          ),
          onPressed: onBrowse,
          child: const Text('없는 옷으로 추천받기'),
        ),
      ],
    ),
  );
}

/// 오늘 일정이 있을 때 — 어느 일정에 입을지 고른다
class _PlanSheet extends StatelessWidget {
  const _PlanSheet(this.plans);

  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                '어느 일정에 입을까요?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final p in plans)
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(p.title),
                subtitle: Text(
                  '${p.time.isEmpty ? '하루 종일' : p.time} · ${p.type}'
                  '${p.outfit.isEmpty ? '' : ' · 정해 둔 옷을 바꿔요'}',
                ),
                onTap: () => nav.pop((plan: p)),
              ),
            ListTile(
              leading: const Icon(Icons.checkroom_outlined),
              title: const Text('일정과 상관없이 입기'),
              subtitle: const Text("오늘 날짜에 '일상' 일정이 하나 생겨요"),
              onTap: () => nav.pop((plan: null)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 사진 따라 입기 ──────────────────────────────────────────

/// StatefulWidget: 사진을 저장하는 중인지는 이 구역만 쓰는 값이다.
class _LookSection extends StatefulWidget {
  const _LookSection({required this.onOpen});

  final ValueChanged<LookPhoto> onOpen;

  @override
  State<_LookSection> createState() => _LookSectionState();
}

class _LookSectionState extends State<_LookSection> {
  bool _adding = false;

  Future<void> _add(String image, {String title = ''}) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding = true);
    try {
      final look = await context.read<LookViewModel>().add(image, title: title);
      // 그사이 다른 탭이나 화면으로 갔으면 그 위에 덮어 열지 않고 알리기만 한다
      final here =
          mounted &&
          context.read<HomeTab>().index == HomeTab.inspire &&
          (ModalRoute.of(context)?.isCurrent ?? false);
      if (here) {
        widget.onOpen(look);
      } else {
        messenger.showSnackBar(const SnackBar(content: Text('사진을 저장했어요.')));
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('사진을 저장하지 못했어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _delete(LookPhoto look) async {
    final vm = context.read<LookViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 사진을 지울까요?'),
        content: const Text('영감 모음에서만 사라지고, 옷장의 옷은 그대로예요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await vm.delete(look.id);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('사진을 지우지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LookViewModel>();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('사진 따라 입기', style: text.headlineMedium),
        const SizedBox(height: 8),
        const Text('마음에 든 코디 사진을 넣으면,\n색이 가장 비슷한 내 옷을 찾아 드려요.'),
        const SizedBox(height: 12),
        if (_adding)
          const SizedBox(
            height: 48,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Expanded(child: Text('사진에서 색을 읽는 중…')),
              ],
            ),
          )
        else
          PhotoSourceBar(
            onPhoto: _add,
            onLink: (link) => _add(link.image, title: link.title),
          ),
        const SizedBox(height: 12),
        FutureBuilder<List<LookPhoto>>(
          future: vm.looksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 120,
                child: LoadingView(label: '사진을 불러오는 중…'),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  const Expanded(child: Text('모아 둔 사진을 불러오지 못했어요.')),
                  TextButton(onPressed: vm.load, child: const Text('다시 시도')),
                ],
              );
            }
            final looks = snapshot.data!.reversed.toList(); // 새 사진부터
            if (looks.isEmpty) {
              return const Text(
                '아직 모아 둔 사진이 없어요.',
                style: TextStyle(color: _Night.soft),
              );
            }
            return SizedBox(
              height: 236,
              child: MouseDrag(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none, // 화면 끝까지 이어진다
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                  itemCount: looks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => Tilted(
                    const [-3.0, 2.0, -1.5, 4.0][i % 4],
                    key: ValueKey(looks[i].id),
                    child: _LookTile(
                      looks[i],
                      onOpen: () => widget.onOpen(looks[i]),
                      onDelete: () => _delete(looks[i]),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// 모서리를 둥글린 사진
class _PhotoSticker extends StatelessWidget {
  const _PhotoSticker({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: ClipRRect(borderRadius: BorderRadius.circular(11), child: child),
    ),
  );
}

/// 모아 둔 영감 사진 한 장
class _LookTile extends StatelessWidget {
  const _LookTile(this.look, {required this.onOpen, required this.onDelete});

  final LookPhoto look;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 156,
    child: _PhotoSticker(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 넘치면 아래를 자른다 → 얼굴이 잘리지 않는다
          FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.hardEdge,
            child: _LookPicture(look),
          ),
          Material(
            type: MaterialType.transparency,
            child: Tooltip(
              message: '사진과 비슷한 내 옷 보기',
              child: InkWell(onTap: onOpen),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: '사진 지우기',
              icon: const Icon(Icons.close, size: 16),
              style: IconButton.styleFrom(
                minimumSize: const Size.square(28),
                fixedSize: const Size.square(28),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
                foregroundColor: Colors.white,
                backgroundColor: inkColor.withValues(alpha: 0.6),
              ),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    ),
  );
}

/// 영감 사진. ItemPhoto가 옷(Item)을 받으므로 한 번만 만들어 두고 다시 그릴 때 디코딩을 아낀다.
class _LookPicture extends StatefulWidget {
  const _LookPicture(this.look);

  final LookPhoto look;

  @override
  State<_LookPicture> createState() => _LookPictureState();
}

class _LookPictureState extends State<_LookPicture> {
  late final _item = Item(
    id: widget.look.id,
    name: widget.look.title.isEmpty ? '코디' : widget.look.title,
    category: '',
    image: widget.look.image,
  );

  @override
  Widget build(BuildContext context) => ItemPhoto(
    _item,
    fallback: SizedBox(
      width: 210,
      height: 280,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: const Center(
          child: Text('사진을 열 수\n없어요', textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

/// 사진 한 장 보기 — 세 자리의 색과 가장 가까운 내 옷. '블록에 올리기'를 누르면 고른 옷을 돌려준다.
/// StatefulWidget: 고치는 중인 색은 이 화면만 쓰는 값이고, 닫힐 때 한 번 저장한다.
class LookScreen extends StatefulWidget {
  const LookScreen(this.look, {super.key});

  final LookPhoto look;

  @override
  State<LookScreen> createState() => _LookScreenState();
}

class _LookScreenState extends State<LookScreen> {
  /// 이보다 멀면 비슷한 색이라고 말하지 않는다 (남색과 세이지는 350쯤)
  static const _nearColor = 75.0;

  static const _slots = [BlockSlot.top, BlockSlot.bottom, BlockSlot.shoes];

  /// 옷장에 없는 색도 고를 수 있게 두는 기본 색
  static const _basicColors = {
    '흰색': Color(0xFFF7F7F5),
    '검정': Color(0xFF1F2122),
    '회색': Color(0xFF9A9D9F),
    '베이지': Color(0xFFD9C7A8),
    '갈색': Color(0xFF6F4E37),
    '남색': Color(0xFF26324F),
    '하늘색': Color(0xFFA9C4DE),
    '빨강': Color(0xFFB23A3A),
    '초록': Color(0xFF55704F),
  };

  late final Map<BlockSlot, Color> _zones = {
    for (final (slot, hex) in [
      (BlockSlot.top, widget.look.top),
      (BlockSlot.bottom, widget.look.bottom),
      (BlockSlot.shoes, widget.look.shoes),
    ])
      if (hex.isNotEmpty)
        slot: Item(id: '', name: '', category: '', hex: hex).swatch,
  };
  late final bool _unread = _zones.isEmpty; // 사진에서 색을 하나도 못 읽었다
  late BlockSlot? _editing = _unread ? BlockSlot.top : null;

  bool _changed = false;

  void _setColor(BlockSlot slot, Color color) => setState(() {
    _zones[slot] = color;
    _changed = true;
    // 못 읽은 사진이면 아직 색이 없는 다음 자리를 이어서 고르게 한다
    _editing = _slots.where((s) => !_zones.containsKey(s)).firstOrNull;
  });

  /// 손으로 고른 색을 사진과 함께 저장해, 다음에 열어도 그대로 보인다
  Future<void> _saveColors() async {
    if (!_changed) return;
    final messenger = ScaffoldMessenger.of(context);
    String hex(BlockSlot s) => _zones[s] == null ? '' : hexOf(_zones[s]!);
    try {
      await context.read<LookViewModel>().update(
        LookPhoto(
          id: widget.look.id,
          image: widget.look.image,
          title: widget.look.title,
          top: hex(BlockSlot.top),
          bottom: hex(BlockSlot.bottom),
          shoes: hex(BlockSlot.shoes),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('고른 색은 저장하지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ItemViewModel>().lastLoaded;
    final matches = matchLook(_zones, closet);
    final colors = {
      ..._basicColors,
      for (final i in closet)
        if (!_basicColors.values.contains(i.swatch)) i.name: i.swatch,
    };

    final side = sideOf(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveColors();
      },
      child: _Night(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('사진 따라 입기'),
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.only(top: 12, bottom: bottomOf(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Tilted(
                    -2,
                    // 테두리가 사진 비율을 그대로 따라가, 발끝까지 다 보인다
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 316,
                        maxHeight: 410,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: _PhotoSticker(child: _LookPicture(widget.look)),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 24, side, 20),
                  child: Text(
                    _unread
                        ? '이 사진에서는 색을 읽지 못했어요. 사진을 보고 자리마다 비슷한 색을 골라 주세요.'
                        : '사진의 윗옷 · 아래옷 · 신발 자리에서 어림한 색이에요. '
                              '배경이나 자세에 따라 다를 수 있으니, 다르면 눌러서 바꿔 주세요.',
                  ),
                ),
                for (final slot in _slots) ...[
                  _zoneBlock(slot, matches[slot], side),
                  if (_editing == slot) _colorRow(slot, colors, side),
                ],
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 24, side, 0),
                  child: FilledButton.icon(
                    onPressed: matches.isEmpty
                        ? null
                        : () => Navigator.of(context).pop<Blocks>({
                            for (final m in matches.entries)
                              m.key: m.value.card,
                          }),
                    icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                    label: const Text('블록에 올리기'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 사진에서 읽은 색을 화면 끝까지 깔고, 그 위에 가장 가까운 내 옷을 붙인다
  Widget _zoneBlock(BlockSlot slot, ColorMatch? match, double side) {
    final theme = Theme.of(context);
    final color = _zones[slot];
    final fg = color == null ? Colors.white : textOn(color);
    return Semantics(
      button: true,
      child: Material(
        color: color ?? _Night.raised,
        child: InkWell(
          onTap: () =>
              setState(() => _editing = _editing == slot ? null : slot),
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 8, side, 8),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 104,
                  child: match == null
                      ? Icon(Icons.question_mark, size: 32, color: fg)
                      : Tilted(
                          slot.index.isOdd ? -5 : 4,
                          child: ItemPicture(match.card),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        color == null
                            ? '${slot.label} 색을 골라 주세요'
                            : match?.card.name ?? '옷장에 ${slot.label} 없음',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (color != null)
                        Text(
                          match == null
                              ? hexOf(color)
                              : match.distance < _nearColor
                              ? '${slot.label} · 비슷한 색'
                              : '${slot.label} · 비슷한 색이 없어 그나마 가까운 옷',
                          style: theme.textTheme.bodySmall?.copyWith(color: fg),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _editing == slot ? Icons.expand_less : Icons.palette_outlined,
                  size: 22,
                  color: fg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _colorRow(BlockSlot slot, Map<String, Color> colors, double side) =>
      SizedBox(
        height: 60,
        child: MouseDrag(
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side - 6, vertical: 6),
            children: [
              for (final MapEntry(key: name, value: color) in colors.entries)
                IconButton(
                  tooltip: '${slot.label} 색: $name',
                  padding: const EdgeInsets.all(6),
                  icon: _ColorDot(color),
                  onPressed: () => _setColor(slot, color),
                ),
            ],
          ),
        ),
      );
}

class _ColorDot extends StatelessWidget {
  const _ColorDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
  );
}
