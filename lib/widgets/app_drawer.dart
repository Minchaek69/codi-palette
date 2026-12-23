// 서랍 메뉴 — 다섯 탭이 같이 쓴다: 화면 이동 + 데모 스위치(데모 상태 · 다크패턴 예시 · 움직임 줄이기)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../screens/closet_screen.dart';
import '../screens/home_shell.dart';
import '../screens/item_form_screen.dart';
import '../screens/match_screen.dart';
import '../screens/palette_screen.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'app_style.dart';
import 'motion.dart';
import 'paper_bits.dart';

/// StatefulWidget: 메뉴가 열리고 닫힐 때 아래 탭에 알려 비켜 있게 한다.
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  late final HomeTab _tab;

  void _tell(bool open) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_tab.alive) _tab.menuOpen.value = open;
  });

  @override
  void initState() {
    super.initState();
    _tab = context.read<HomeTab>();
    _tell(true);
  }

  @override
  void dispose() {
    _tell(false);
    super.dispose();
  }

  static const _tabs = [
    (HomeTab.today, '오늘'),
    (HomeTab.closet, '옷장'),
    (HomeTab.inspire, '영감'),
    (HomeTab.plan, '일정'),
    (HomeTab.shop, '쇼핑'),
  ];

  static const _pages = [
    (Icons.add, '옷 추가', ItemFormScreen()),
    (Icons.favorite_border, '최애', PaletteScreen()),
    (Icons.colorize, '색 매칭', MatchScreen()),
    (Icons.bar_chart, '종류 통계', ClosetScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final tab = context.watch<HomeTab>();
    final nav = Navigator.of(context);
    final text = Theme.of(context).textTheme;

    return Drawer(
      backgroundColor: Paper.lilac,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomOf(context)),
        children: [
          SafeArea(bottom: false, child: _Cover(vm.lastLoaded)),
          // 다섯 탭 — 큰 글자만. 지금 화면은 먹색 알약
          for (final (i, label) in _tabs)
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                selected: tab.index == i,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(64, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    backgroundColor: tab.index == i ? inkColor : null,
                    foregroundColor: tab.index == i ? Colors.white : inkColor,
                    textStyle: text.titleLarge?.copyWith(fontSize: 26),
                  ),
                  onPressed: () {
                    nav.pop(); // 서랍을 닫고 이동한다
                    tab.go(i);
                  },
                  child: Text(label),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              for (final (icon, label, page) in _pages)
                ActionChip(
                  avatar: Icon(icon),
                  label: Text(label),
                  onPressed: () {
                    nav.pop();
                    // 왜 움직이나: 고른 화면이 위에 새로 열렸음을 알린다. 움직임 줄이기면 바로 바뀐다
                    nav.push(motionRoute<void>(context, page));
                  },
                ),
            ],
          ),
          const SizedBox(height: 32),
          Text('데모 상태 (옷장의 4상태 보기)', style: text.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              for (final s in DemoState.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: vm.demoState == s,
                  onSelected: (_) => vm.setDemoState(s),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('다크패턴 예시 보기'),
            subtitle: const Text('옷 추가 폼에 나쁜 예 · 정직한 예를 나란히 표시'),
            value: settings.showDarkPattern,
            onChanged: settings.setShowDarkPattern,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('움직임 줄이기 (테스트용)'),
            subtitle: const Text('기기의 Reduce Motion과 같은 효과'),
            value: settings.forceReduceMotion,
            onChanged: settings.setForceReduceMotion,
          ),
        ],
      ),
    );
  }
}

/// 서랍 표지 — 앱 이름 옆에 내 옷 세 벌을 붙인다 (옷장이 비었으면 이름만)
class _Cover extends StatelessWidget {
  const _Cover(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (items.isNotEmpty)
        ExcludeSemantics(child: StickerPile(items.take(3).toList())),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 8, 0, 14),
        child: BigTitle('내 옷장'),
      ),
    ],
  );
}
