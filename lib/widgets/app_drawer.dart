// 서랍 메뉴 — 다섯 탭이 같이 쓴다: 화면 이동 + 데모 스위치(데모 상태 · 다크패턴 예시 · 움직임 줄이기)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/closet_screen.dart';
import '../screens/home_shell.dart';
import '../screens/item_form_screen.dart';
import '../screens/match_screen.dart';
import '../screens/palette_screen.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'motion.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const _tabs = [
    (HomeTab.today, Icons.wb_sunny_outlined, '오늘'),
    (HomeTab.closet, Icons.checkroom_outlined, '옷장'),
    (HomeTab.inspire, Icons.auto_awesome_mosaic_outlined, '영감'),
    (HomeTab.plan, Icons.calendar_month_outlined, '일정'),
    (HomeTab.shop, Icons.shopping_bag_outlined, '쇼핑'),
  ];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final tab = context.watch<HomeTab>();
    final nav = Navigator.of(context);

    // 왜 움직이나: 서랍에서 고른 화면이 위에 새로 열렸음을 알린다. 움직임 줄이기면 바로 바뀐다
    void open(Widget page) => nav.push(motionRoute<void>(context, page));

    // 서랍을 닫고 이동한다
    Widget entry(
      IconData icon,
      String label,
      VoidCallback go, {
      bool selected = false,
    }) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      onTap: () {
        nav.pop();
        go();
      },
    );

    return Drawer(
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: Text(
              '내 옷장',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          for (final (i, icon, label) in _tabs)
            entry(icon, label, () => tab.go(i), selected: tab.index == i),
          const Divider(),
          entry(
            Icons.add_circle_outline,
            '옷 추가',
            () => open(const ItemFormScreen()),
          ),
          entry(
            Icons.favorite_border,
            '내 코디',
            () => open(const PaletteScreen()),
          ),
          entry(Icons.colorize, '색 매칭', () => open(const MatchScreen())),
          entry(Icons.bar_chart, '종류 통계', () => open(const ClosetScreen())),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('데모 상태 (옷장의 4상태 보기)'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final s in DemoState.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: vm.demoState == s,
                    onSelected: (_) => vm.setDemoState(s),
                  ),
              ],
            ),
          ),
          SwitchListTile(
            title: const Text('다크패턴 예시 보기'),
            subtitle: const Text('옷 추가 폼에 나쁜 예 · 정직한 예를 나란히 표시'),
            value: settings.showDarkPattern,
            onChanged: settings.setShowDarkPattern,
          ),
          SwitchListTile(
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
