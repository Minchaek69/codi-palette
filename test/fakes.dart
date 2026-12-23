// 가짜 Repository — 서버 없이 테스트하기 위해 메모리 목록으로 흉내 낸다.
import 'package:codi_palette/data/diary_repository.dart';
import 'package:codi_palette/data/item_repository.dart';
import 'package:codi_palette/data/look_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/data/weather_repository.dart';
import 'package:codi_palette/main.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({List<Item>? seed, this.fail = false})
    : colors = [...?seed];

  final List<Item> colors;
  final bool fail; // true면 GET이 실패한다 (오류 상태 테스트)
  final List<Item> created = [];
  int _nextId = 100;

  @override
  Future<List<Item>> fetchAll() async {
    if (fail) throw Exception('가짜 서버 오류');
    return List.of(colors);
  }

  @override
  Future<Item> create(Item draft) async {
    final saved = draft.copyWith(id: '${_nextId++}');
    colors.add(saved);
    created.add(saved);
    return saved;
  }

  @override
  Future<Item> update(Item card) async {
    final i = colors.indexWhere((c) => c.id == card.id);
    colors[i] = card;
    return card;
  }

  @override
  Future<void> delete(String id) async => colors.removeWhere((c) => c.id == id);
}

const sampleItems = [
  Item(
    id: '1',
    name: '베이지 니트',
    category: '상의',
    code: 'KNT-204',
    hex: '#E8DCC8',
  ),
  Item(
    id: '2',
    name: '카멜 코트',
    category: '아우터',
    code: 'OUT-318',
    hex: '#A9774B',
  ),
];

/// 테스트의 오늘 — 2026-12-23 (수) 오전 9시
final testNow = DateTime(2026, 12, 23, 9);

/// 가짜 날씨 — 오늘부터 7일, 모두 같은 날씨
class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({
    this.high = 5,
    this.low = -3,
    this.code = 0,
    this.rainChance = 0,
    this.fail = false,
  });

  final double high;
  final double low;
  final int code;
  final int rainChance;
  bool fail;
  final List<String> asked = []; // 요청한 도시 이름

  @override
  Future<List<DayWeather>> fetch(City city) async {
    asked.add(city.name);
    if (fail) throw Exception('가짜 날씨 오류');
    return [
      for (var i = 0; i < 7; i++)
        DayWeather(
          date: DateTime(testNow.year, testNow.month, testNow.day + i),
          code: code,
          high: high,
          low: low,
          rainChance: rainChance,
        ),
    ];
  }
}

/// 서버 · 인터넷 없이 도는 앱. [tab]은 처음 열 탭(HomeTab.today 등)
AppRoot testApp({
  ItemRepository? items,
  List<Plan> plans = const [],
  PlanRepository? planRepository,
  LookRepository? looks,
  ProfileRepository? profile,
  DiaryRepository? diary,
  WeatherRepository? weather,
  DemoState? demoState,
  int tab = HomeTab.closet,
}) => AppRoot(
  repository: items ?? FakeItemRepository(seed: sampleItems),
  plans: planRepository ?? MemoryPlanRepository(seed: plans),
  looks: looks ?? MemoryLookRepository(),
  profile: profile ?? MemoryProfileRepository(),
  diary: diary ?? MemoryDiaryRepository(),
  weather: weather ?? FakeWeatherRepository(),
  demoState: demoState,
  now: () => testNow,
  initialTab: tab,
);
