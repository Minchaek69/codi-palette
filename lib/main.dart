// 앱 시작점 — Provider로 상태를 앱 맨 위에 한 번 올려 두고, 화면들이 같이 쓴다.
//
// 화면 5개 (요구: 5개 이어짐, 3개 이상 실제 동작 → 5개 모두 동작)
//   1 목록    ItemListScreen   — GET + FutureBuilder 4상태            (동작)
//   2 상세    ItemDetailScreen — Provider 공유 팔레트 + Hero 색견본   (동작)
//   3 폼      ItemFormScreen   — Form 검증 + POST/PATCH              (동작)
//   4 팔레트  PaletteScreen     — 담은 색을 띠로 (Provider 공유)        (동작)
//   5 매칭    MatchScreen       — 목표 색과 가까운 색 N개 찾기          (동작)
//   6 종류  ClosetScreen      — 종류별 개수 통계                    (동작)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/item_repository.dart';
import 'data/memory_item_repository.dart';
import 'screens/item_list_screen.dart';
import 'screens/match_screen.dart';
import 'screens/palette_screen.dart';
import 'screens/closet_screen.dart';
import 'viewmodels/item_view_model.dart';
import 'viewmodels/settings_view_model.dart';
import 'widgets/app_style.dart';

void main() {
  // 기본은 json-server. 데모 사이트(--dart-define=DEMO=true)만 메모리 목록을 쓴다.
  // 화면 코드는 어느 쪽인지 모른다 — Repository를 바꿔 끼우기만 하면 된다.
  final ItemRepository repository = demoMode
      ? MemoryItemRepository()
      : HttpItemRepository();
  runApp(AppRoot(repository: repository));
}

/// Provider를 앱 위에 올린다. 테스트에서는 repository에 가짜를 넣는다.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.repository, this.demoState});

  final ItemRepository repository;
  final DemoState? demoState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ItemViewModel(repository, demoState: demoState),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const CodiPaletteApp(),
    );
  }
}

class AppRoutes {
  static const home = '/';
  static const palette = '/palette';
  static const match = '/match';
  static const category = '/category';
}

class CodiPaletteApp extends StatelessWidget {
  const CodiPaletteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '코디 팔레트',
      debugShowCheckedModeBanner: false,
      // 스타일(색 띠 · 옷장)에 따라 저채도 테마가 바뀐다
      theme: buildAppTheme(context.watch<SettingsViewModel>().style),
      initialRoute: AppRoutes.home,
      // 상세·폼은 데이터(Item)를 넘기고 Hero를 쓰므로 Navigator.push(motionRoute)로 연다.
      routes: {
        AppRoutes.home: (_) => const ItemListScreen(),
        AppRoutes.palette: (_) => const PaletteScreen(),
        AppRoutes.match: (_) => const MatchScreen(),
        AppRoutes.category: (_) => const ClosetScreen(),
      },
    );
  }
}
