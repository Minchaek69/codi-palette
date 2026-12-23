// 앱 시작점 — Provider로 상태를 앱 맨 위에 한 번 올려 두고, 화면들이 같이 쓴다.
//
// 아래 탭 5개 (HomeShell)
//   오늘   TodayScreen     — 날씨 + 일정 → 오늘 코디 추천
//   옷장   ItemListScreen  — GET + FutureBuilder 4상태 → 상세 → 추가/수정 폼
//   영감   InspireScreen   — 날씨에 맞는 코디를 블록으로 추천 · 손으로 바꾸기
//   일정   PlanScreen      — 기온이 보이는 달력 → 일정 폼 · 코디 일기(DiaryScreen)
//   쇼핑   ShopScreen      — 위시 항아리 · 사기 전에 내 옷장과 맞춰 보기
// 메뉴(☰)에서: 최애 · 색 매칭 · 종류 통계
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/demo_diary.dart';
import 'data/diary_repository.dart';
import 'data/item_repository.dart';
import 'data/look_repository.dart';
import 'data/memory_item_repository.dart';
import 'data/plan_repository.dart';
import 'data/profile_repository.dart';
import 'data/weather_repository.dart';
import 'screens/home_shell.dart';
import 'viewmodels/diary_view_model.dart';
import 'viewmodels/item_view_model.dart';
import 'viewmodels/look_view_model.dart';
import 'viewmodels/plan_view_model.dart';
import 'viewmodels/settings_view_model.dart';
import 'viewmodels/weather_view_model.dart';
import 'widgets/app_style.dart';

void main() {
  // 기본은 json-server. 데모 사이트(--dart-define=DEMO=true)만 메모리 목록을 쓴다.
  // 화면 코드는 어느 쪽인지 모른다 — Repository를 바꿔 끼우기만 하면 된다.
  runApp(
    AppRoot(
      repository: demoMode ? MemoryItemRepository() : HttpItemRepository(),
      plans: demoMode ? MemoryPlanRepository() : HttpPlanRepository(),
      looks: demoMode ? MemoryLookRepository() : HttpLookRepository(),
      profile: demoMode ? MemoryProfileRepository() : HttpProfileRepository(),
      diary: demoMode
          ? MemoryDiaryRepository(seed: demoDiary())
          : HttpDiaryRepository(),
      weather: OpenMeteoRepository(),
    ),
  );
}

/// Provider를 앱 위에 올린다. 테스트에서는 가짜 Repository를 넣는다(test/fakes.dart의 testApp).
class AppRoot extends StatelessWidget {
  const AppRoot({
    super.key,
    required this.repository,
    required this.plans,
    required this.looks,
    required this.profile,
    required this.diary,
    required this.weather,
    this.demoState,
    this.now,
    this.initialTab = 0,
  });

  final ItemRepository repository;
  final PlanRepository plans;
  final LookRepository looks;
  final ProfileRepository profile;
  final DiaryRepository diary;
  final WeatherRepository weather;
  final DemoState? demoState;
  final DateTime Function()? now; // 테스트에서 오늘을 고정할 때
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ItemViewModel(repository, demoState: demoState),
        ),
        ChangeNotifierProvider(create: (_) => PlanViewModel(plans, now: now)),
        ChangeNotifierProvider(create: (_) => LookViewModel(looks)),
        ChangeNotifierProvider(create: (_) => DiaryViewModel(diary, now: now)),
        ChangeNotifierProvider(
          create: (_) => WeatherViewModel(weather, now: now),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel(profile)),
        ChangeNotifierProvider(create: (_) => HomeTab(initialTab)),
      ],
      child: const MyClosetApp(),
    );
  }
}

class MyClosetApp extends StatelessWidget {
  const MyClosetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '내 옷장',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // 다른 화면은 모두 Navigator.push(motionRoute)로 연다 → '움직임 줄이기'가 똑같이 적용된다.
      home: const HomeShell(),
    );
  }
}
