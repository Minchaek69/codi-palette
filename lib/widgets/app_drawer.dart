// 서랍 메뉴 — 화면 5개 지도 + 데모 스위치(데모 상태 · 다크패턴 예시 · 움직임 줄이기)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../screens/item_form_screen.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'motion.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final nav = Navigator.of(context);

    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text('코디 팔레트 · 화면 지도', style: TextStyle(fontSize: 20)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('1 아이템 목록'),
            onTap: () => nav.pop(),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('2 아이템 상세'),
            subtitle: Text('목록에서 아이템을 누르면 열립니다'),
            enabled: false,
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('3 아이템 추가 폼'),
            onTap: () {
              nav.pop();
              nav.push(motionRoute(context, const ItemFormScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('4 내 코디'),
            onTap: () {
              nav.pop(); // 서랍을 닫고
              nav.pushNamed(AppRoutes.palette); // 이름 붙은 라우트로 이동
            },
          ),
          ListTile(
            leading: const Icon(Icons.colorize),
            title: const Text('5 색 매칭'),
            onTap: () {
              nav.pop();
              nav.pushNamed(AppRoutes.match);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('6 종류 통계'),
            onTap: () {
              nav.pop();
              nav.pushNamed(AppRoutes.category);
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('데모 상태 (목록의 4상태 보기)'),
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
            subtitle: const Text('아이템 추가 폼에 나쁜 예 · 정직한 예를 나란히 표시'),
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
