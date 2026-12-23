// 앱 시작점 — Provider로 상태를 앱 맨 위에 한 번 올려 두고, 화면들이 같이 쓴다.
//
// 화면 5개 (요구: 5개 이어짐, 3개 이상 실제 동작)
//   1 목록   PlaceListScreen    — GET + FutureBuilder 4상태          (동작)
//   2 상세   PlaceDetailScreen  — Provider 공유 즐겨찾기 + Hero 전환 (동작)
//   3 폼     PlaceFormScreen    — Form 검증 + POST/PATCH            (동작)
//   4·5      TodoScreen         — 내 앱의 화면으로 바꿀 자리         (TODO)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/memory_place_repository.dart';
import 'data/place_repository.dart';
import 'screens/place_list_screen.dart';
import 'screens/todo_screen.dart';
import 'viewmodels/place_view_model.dart';
import 'viewmodels/settings_view_model.dart';

void main() {
  // 기본은 json-server. 데모 사이트(--dart-define=DEMO=true)만 메모리 목록을 쓴다.
  // 화면 코드는 어느 쪽인지 모른다 — Repository를 바꿔 끼우기만 하면 된다.
  final PlaceRepository repository = demoMode
      ? MemoryPlaceRepository()
      : HttpPlaceRepository();
  runApp(AppRoot(repository: repository));
}

/// Provider를 앱 위에 올린다. 테스트에서는 repository에 가짜를 넣는다.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.repository, this.demoState});

  final PlaceRepository repository;
  final DemoState? demoState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PlaceViewModel(repository, demoState: demoState),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const FinalStarterApp(),
    );
  }
}

class AppRoutes {
  static const home = '/';
  static const screen4 = '/screen4';
  static const screen5 = '/screen5';
}

class FinalStarterApp extends StatelessWidget {
  const FinalStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '같이가자 (기말 시작 템플릿)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      initialRoute: AppRoutes.home,
      // 상세·폼은 데이터(Place)를 넘기고 Hero를 쓰므로 Navigator.push(motionRoute)로 연다.
      routes: {
        AppRoutes.home: (_) => const PlaceListScreen(),
        AppRoutes.screen4: (_) => const TodoScreen(
          number: 4,
          hint: '예: 결과 · 통계 · 지도 화면 (중간고사 화면 흐름에서 가져오기)',
        ),
        AppRoutes.screen5: (_) =>
            const TodoScreen(number: 5, hint: '예: 설정 · 내 정보 · 온보딩 화면'),
      },
    );
  }
}
