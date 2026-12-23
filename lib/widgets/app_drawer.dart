// 서랍 메뉴 — 화면 5개 지도 + 데모 스위치(데모 상태 · 다크패턴 예시 · 움직임 줄이기)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../screens/place_form_screen.dart';
import '../viewmodels/place_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import 'motion.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlaceViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final nav = Navigator.of(context);

    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text('화면 지도 · 데모 스위치', style: TextStyle(fontSize: 20)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('1 목록'),
            onTap: () => nav.pop(),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('2 상세'),
            subtitle: Text('목록에서 항목을 누르면 열립니다'),
            enabled: false,
          ),
          ListTile(
            leading: const Icon(Icons.edit_note),
            title: const Text('3 추가 폼'),
            onTap: () {
              nav.pop();
              nav.push(motionRoute(context, const PlaceFormScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.construction),
            title: const Text('4 TODO 화면'),
            onTap: () {
              nav.pop(); // 서랍을 닫고
              nav.pushNamed(AppRoutes.screen4); // 이름 붙은 라우트로 이동
            },
          ),
          ListTile(
            leading: const Icon(Icons.construction),
            title: const Text('5 TODO 화면'),
            onTap: () {
              nav.pop(); // 서랍을 닫고
              nav.pushNamed(AppRoutes.screen5); // 이름 붙은 라우트로 이동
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
            subtitle: const Text('추가 폼에 나쁜 예 · 정직한 예를 나란히 표시'),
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
