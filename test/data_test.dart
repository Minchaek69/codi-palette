// 데이터 테스트 — 서버 응답(MockClient) · 날씨 모델 · 날씨/설정 ViewModel. 진짜 서버와 인터넷은 쓰지 않는다.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'small_closet.dart';

import 'package:codi_palette/data/item_repository.dart';
import 'package:codi_palette/data/look_repository.dart';
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/data/weather_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/look_photo.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/viewmodels/weather_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// charset 없이 UTF-8 바이트만 보낸다 (한글이 깨지기 쉬운 응답)
http.Response reply(Object? body, [int status = 200, http.Request? to]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, request: to);

MockClient always(Object? body, [int status = 200]) =>
    MockClient((r) async => reply(body, status, r));

final seoul = cities.first, busan = City.byName('부산');

/// 답을 테스트가 직접 내보내는 날씨 서버
class ManualWeather implements WeatherRepository {
  final List<(String, Completer<List<DayWeather>>)> calls = [];
  bool throwNow = false;

  @override
  Future<List<DayWeather>> fetch(City city) {
    if (throwNow) throw StateError('바로 실패');
    final answer = Completer<List<DayWeather>>();
    calls.add((city.name, answer));
    return answer.future;
  }
}

/// 답이 늦거나 저장이 실패하는 설정 서버
class SlowProfile implements ProfileRepository {
  final answer = Completer<Map<String, Object?>>();
  final List<Map<String, Object?>> saved = [];
  bool fail = false;

  @override
  Future<Map<String, Object?>> fetch() => answer.future;

  @override
  Future<void> save(Map<String, Object?> changes) async {
    if (fail) throw Exception('저장 실패');
    // 먼저 누른 저장이 더 오래 걸려도 순서가 지켜지는지 본다
    await Future<void>.delayed(Duration(milliseconds: saved.isEmpty ? 20 : 1));
    saved.add(changes);
  }
}

/// 꺼져 있다가 켜지는 설정 서버
class _OffProfile extends MemoryProfileRepository {
  bool off = true;
  int asked = 0;

  @override
  Future<Map<String, Object?>> fetch() async {
    asked++;
    return off ? throw Exception('꺼짐') : super.fetch();
  }
}

void main() {
  group('json-server Repository', () {
    test('한글을 읽고, 형식이 틀린 항목은 건너뛴다', () async {
      final items = await HttpItemRepository(
        client: always([
          {'id': 1, 'name': '베이지 니트', 'category': '상의', 'warmth': 9},
          {'id': 2, 'name': null, 'category': '상의'},
          '글자',
          null,
        ]),
      ).fetchAll();
      expect(items.single.name, '베이지 니트');
      expect(items.single.warmth, 3);

      final plans = await HttpPlanRepository(
        client: always([
          {
            'id': 1,
            'title': '발표',
            'date': '2026-12-23',
            'time': '25:99',
            'outfit': [1, null, '2'],
          },
          {'id': 2, 'title': '없는 날', 'date': '2026-02-31'},
          {'title': 'id 없음', 'date': '2026-12-23'},
        ]),
      ).fetchAll();
      expect(plans.single.time, ''); // 없는 시각은 하루 종일로
      expect(plans.single.outfit, ['1', '2']);

      final looks = await HttpLookRepository(
        client: always([
          {'id': 1, 'image': 'https://a.b/c.jpg', 'top': 3},
          {'id': 2, 'image': ''},
        ]),
      ).fetchAll();
      expect(looks.single.top, '');
    });

    test('2xx가 아니면 던지고, 배열이 아니거나 깨진 JSON도 던진다', () async {
      for (final status in [400, 404, 413, 500]) {
        final client = always({}, status);
        final throwsServer = throwsA(isA<ServerException>());
        final items = HttpItemRepository(client: client);
        final plans = HttpPlanRepository(client: client);
        final looks = HttpLookRepository(client: client);
        expect(items.fetchAll(), throwsServer);
        expect(items.update(smallCloset.first), throwsServer);
        expect(items.delete('1'), throwsServer);
        expect(plans.fetchAll(), throwsServer);
        expect(plans.delete('1'), throwsServer);
        expect(looks.fetchAll(), throwsServer);
        expect(looks.delete('1'), throwsServer);
      }
      expect(
        HttpItemRepository(client: always({})).fetchAll(),
        throwsFormatException,
      );
      final broken = MockClient((_) async => http.Response('<html>', 200));
      expect(
        HttpPlanRepository(client: broken).fetchAll(),
        throwsFormatException,
      );
      expect(
        HttpItemRepository(client: always({})).create(smallCloset.first),
        throwsFormatException,
      );
    });

    test('옛 db.json(plans · looks · profile 없음)이면 할 일을 알려 준다', () async {
      Future<String> message(Future<Object?> f) async {
        try {
          await f;
        } catch (e) {
          return '$e';
        }
        return '';
      }

      final old = always({}, 404); // json-server는 없는 주소에 {}와 404를 준다
      final plans = await message(HttpPlanRepository(client: old).fetchAll());
      expect(plans, contains('plans 칸이 없어요'));
      expect(plans, contains('npm run reset'));
      expect(plans, contains('처음 데이터로 돌아가요'));
      expect(
        await message(HttpLookRepository(client: old).fetchAll()),
        contains('looks 칸이 없어요'),
      );
      // 항목 하나가 없는 404는 reset을 권하지 않는다
      expect(
        await message(HttpPlanRepository(client: old).delete('7')),
        contains('이미 지워진 항목'),
      );
      // 설정은 없어도 기본값으로 쓰고, 저장은 실패로 알린다
      final profile = HttpProfileRepository(client: old);
      expect(await profile.fetch(), isEmpty);
      expect(
        profile.save({'style': 'closet'}),
        throwsA(isA<ServerException>()),
      );
      expect(
        HttpProfileRepository(client: always({}, 500)).fetch(),
        throwsA(isA<ServerException>()),
      );
    });

    test('POST · PATCH · DELETE 요청 모양 (큰 사진 포함)', () async {
      final sent = <http.Request>[];
      final client = MockClient((r) async {
        sent.add(r);
        if (r.method == 'DELETE') return reply({}); // json-server 0.17
        final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
        return reply({...body, 'id': 7}, r.method == 'POST' ? 201 : 200);
      });
      final items = HttpItemRepository(client: client);
      final photo = 'data:image/jpeg;base64,${'A' * 3000000}';
      final saved = await items.create(
        smallCloset.first.copyWith(image: photo, owned: false),
      );
      expect(saved.id, '7');
      expect(saved.image.length, photo.length);
      expect(saved.owned, isFalse);
      expect((await items.update(saved)).image, photo);
      await items.delete('7');

      final plans = HttpPlanRepository(client: client);
      final plan = Plan(id: '7', title: '발표', date: DateTime(2026, 1, 5));
      expect((await plans.create(plan)).date, DateTime(2026, 1, 5));
      await plans.update(plan);
      await plans.delete('7');
      const look = LookPhoto(
        id: '',
        image: 'https://a.b/c.jpg',
        top: '#112233',
      );
      final looks = HttpLookRepository(client: client);
      expect((await looks.create(look)).id, '7');
      await HttpProfileRepository(client: client).save({'homeCity': '부산'});

      expect(
        [for (final r in sent) '${r.method} ${r.url.path}'],
        [
          'POST /items',
          'PATCH /items/7',
          'DELETE /items/7',
          'POST /plans',
          'PATCH /plans/7',
          'DELETE /plans/7',
          'POST /looks',
          'PATCH /profile',
        ],
      );
    });

    test('새 옷의 id는 JS에서 안전한 정수이고, 바로 이어 만들어도 겹치지 않는다', () async {
      final ids = <int>[];
      final repo = HttpItemRepository(
        client: MockClient((r) async {
          final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
          ids.add(body['id'] as int);
          return reply(body, 201);
        }),
      );
      await Future.wait([
        for (var i = 0; i < 50; i++) repo.create(smallCloset.first),
      ]);
      expect(ids.toSet(), hasLength(50));
      expect(ids.every((i) => i > 1000 && i < 9007199254740991), isTrue);
    });

    test('영감 사진의 색을 고칠 때 사진은 다시 보내지 않는다', () async {
      late http.Request sent;
      final repo = HttpLookRepository(
        client: MockClient((r) async {
          sent = r;
          final body = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
          return reply({...body, 'id': 3, 'image': 'https://a.b/c.jpg'});
        }),
      );
      final saved = await repo.update(
        const LookPhoto(id: '3', image: 'https://a.b/c.jpg', top: '#112233'),
      );
      expect((sent.method, sent.url.path), ('PATCH', '/looks/3'));
      expect(jsonDecode(sent.body), isNot(contains('image')));
      expect(saved.top, '#112233');
    });

    test('데모 옷장과 server/db.seed.json의 옷이 같다', () {
      final seed =
          jsonDecode(File('server/db.seed.json').readAsStringSync()) as Map;
      final items = [for (final i in seed['items'] as List) ?Item.fromJson(i)];
      expect(
        [
          for (final i in items) {'id': i.id, ...i.toJson()},
        ],
        [
          for (final i in demoItems) {'id': i.id, ...i.toJson()},
        ],
      );
    });

    test('색상코드가 이상하면 회색', () {
      for (final hex in ['', '#12', '-12345', '+12345', '#GGGGGG']) {
        final i = Item(id: '1', name: '', category: '상의', hex: hex);
        expect(i.swatch, const Color(0xFFCCCCCC), reason: hex);
      }
    });
  });

  group('Open-Meteo', () {
    test('빈 칸(null)이 있는 날은 건너뛰고, 나머지 칸은 기본값', () {
      final days = OpenMeteoRepository.parse({
        'daily': {
          'time': ['2026-12-23', '2026-12-24', '날짜 아님', '2026-12-26'],
          'temperature_2m_max': [5.2, null, 1, 3],
          'temperature_2m_min': [-3, 0, 0, -1],
          'weather_code': [71, 0, 0],
          'precipitation_probability_max': [80, null, null, null],
        },
      });
      expect(
        [for (final d in days) dayKey(d.date)],
        ['2026-12-23', '2026-12-26'],
      );
      expect(days.first.isSnow, isTrue);
      expect(days.first.rainChance, 80);
      expect((days.last.code, days.last.rainChance, days.last.wind), (3, 0, 0));
      // 체감 온도가 없는 옛 응답도 읽는다
      expect(days.first.feelsHigh, isNull);
      expect(days.first.gusts, isNull);
      expect(days.first.feels, closeTo(2.47, 0.01));
    });

    test('체감 온도와 바람(km/h)을 읽는다', () {
      final d = OpenMeteoRepository.parse({
        'daily': {
          'time': ['2026-12-26'],
          'temperature_2m_max': [-6.2],
          'temperature_2m_min': [-13.6],
          'apparent_temperature_max': [-12.6],
          'apparent_temperature_min': [-18.7],
          'wind_speed_10m_max': [16.0],
          'wind_gusts_10m_max': [42.1],
        },
      }).single;
      expect(
        (d.feelsHigh, d.feelsLow, d.wind, d.gusts),
        (-12.6, -18.7, 16, 42.1),
      );
      // 체감 평균은 -14.6도. 바람이 약한 만큼(1.8도) 되돌려 본다
      expect(d.feels, closeTo(-12.83, 0.01));
      expect(d.isWindy, isFalse);
      expect(d.dayTemp, '낮 체감 -13°');
    });

    test('쓸 수 없는 응답은 오류', () async {
      for (final bad in [
        null,
        [],
        {'daily': 1},
        {
          'daily': {'time': <String>[]},
        },
      ]) {
        expect(
          () => OpenMeteoRepository.parse(bad),
          throwsFormatException,
          reason: '$bad',
        );
      }
      expect(
        OpenMeteoRepository(client: always({}, 429)).fetch(seoul),
        throwsA(isA<http.ClientException>()),
      );
    });

    test('도시 좌표만 보낸다', () async {
      late Uri asked;
      final client = MockClient((r) async {
        asked = r.url;
        return reply({
          'daily': {
            'time': ['2026-12-23'],
            'temperature_2m_max': [5],
            'temperature_2m_min': [-3],
          },
        });
      });
      expect(
        await OpenMeteoRepository(client: client).fetch(busan),
        hasLength(1),
      );
      expect(asked.queryParameters['latitude'], '35.18');
      expect(asked.queryParameters.keys, {
        'latitude',
        'longitude',
        'daily',
        'timezone',
        'forecast_days',
      });
      expect(
        asked.queryParameters['daily']!.split(','),
        containsAll([
          'apparent_temperature_max',
          'apparent_temperature_min',
          'wind_gusts_10m_max',
        ]),
      );
    });
  });

  test('날씨 코드마다 이름 · 아이콘 · 젖는 날', () {
    DayWeather day(int code, {int? rain, double wind = 0}) => DayWeather(
      date: DateTime(2026),
      code: code,
      high: 9,
      low: 0,
      rainChance: rain,
      wind: wind,
    );
    const labels = {
      '맑음': [0],
      '구름 조금': [1, 2],
      '흐림': [3],
      '안개': [45, 48],
      '이슬비': [51, 53, 55, 56, 57],
      '비': [61, 63, 65, 66, 67],
      '눈': [71, 73, 75, 77, 85, 86],
      '소나기': [80, 81, 82],
      '뇌우': [95, 96, 99],
    };
    labels.forEach((label, codes) {
      for (final c in codes) {
        final d = day(c);
        expect(d.label, label, reason: '$c');
        expect(d.isSnow, label == '눈', reason: '$c');
        expect(d.isWet, c >= 51, reason: '$c');
        expect(d.icon == Icons.ac_unit, d.isSnow, reason: '$c');
        expect(
          d.icon == Icons.water_drop_outlined,
          const {'이슬비', '비', '소나기'}.contains(label),
          reason: '$c',
        );
      }
    });
    expect(day(3, rain: 60).isWet, isTrue);
    expect(day(3, rain: 59).isWet, isFalse);
    // 이슬비는 확률이 낮으면 비 오는 날로 보지 않는다. 확률을 모르면 챙긴다
    for (final (rain, wet) in [
      (null, true),
      (0, false),
      (9, false),
      (30, true),
    ]) {
      final d = day(51, rain: rain);
      expect((d.isWet, d.label == '이슬비'), (wet, wet), reason: '$rain');
      expect(d.icon == Icons.water_drop_outlined, wet);
    }
    expect(day(61, rain: 9).isWet, isTrue); // 비 예보는 그대로 믿는다
    expect(day(51).rainChance, 0);
    expect(day(0).feels, 6);
    expect(day(0, wind: 25).feels, 4);
  });

  test('체감 온도와 바람: 두 번 빼지 않고, 예보가 있을 때만 말한다', () {
    DayWeather day({
      double wind = 0,
      double? gusts,
      double? high,
      double? low,
      bool forecast = true,
    }) => DayWeather(
      date: DateTime(2026),
      code: 0,
      high: 9,
      low: 0,
      wind: wind,
      gusts: gusts,
      feelsHigh: high,
      feelsLow: low,
      isForecast: forecast,
    );
    // 서버의 체감 온도에는 바람이 이미 들어 있다
    expect(day(high: 5, low: -4, wind: 25).feels, 2);
    expect(day(high: 5, low: -4, wind: 60).feels, 2);
    // 바람이 없어도 체감은 2도쯤 낮게 나온다 → 그만큼 되돌린다. 원래 기온보다 높이지는 않는다
    expect(day(high: 5, low: -4).feels, 4);
    expect(day(high: 5, low: -4, wind: 20).feels, 3);
    expect(day(high: 8, low: -1).feels, 6);
    // 더운 날의 체감(습도)은 그대로 쓴다
    expect(day(high: 12, low: 3).feels, 9);
    // 하나만 있으면 쓰지 않는다
    expect(day(high: 5).feels, 6);
    // 체감이 없으면 바람만큼 조금씩 낮춘다 (약한 바람은 그대로, 많아야 4도)
    expect(day(wind: 10).feels, 6);
    expect(day(wind: 17.5).feels, 5);
    expect(day(wind: 90).feels, 2);

    expect(day(wind: 24.9).isWindy, isFalse);
    expect(day(wind: 25).isWindy, isTrue);
    expect(day(wind: 90, forecast: false).isWindy, isFalse);
    expect(
      (day(wind: 25).windText, day(wind: 25).windWord),
      ('최대 7m/s', '바람이 조금 세요'),
    );
    expect(
      (day(wind: 33).windText, day(wind: 33).windWord),
      ('최대 9m/s', '바람이 세요'),
    );
    // 평소엔 잔잔해도 돌풍이 센 날
    expect(day(wind: 12, gusts: 49).isWindy, isFalse);
    expect(day(wind: 12, gusts: 54).isWindy, isTrue);
    expect(day(wind: 12, gusts: 54).windText, '순간 15m/s');
    // 평균도 센 날의 돌풍을 숨기지 않는다
    for (final (wind, gusts, text) in [
      (26.0, 80.0, '순간 22m/s'),
      (30.0, 75.0, '순간 21m/s'),
      (33.0, 60.0, '순간 17m/s'),
    ]) {
      final d = day(wind: wind, gusts: gusts);
      expect((d.windWord, d.windText), ('바람이 세요', text));
    }

    expect(day().dayTemp, '낮 9°');
    expect(day(high: 8.2, low: 0).dayTemp, '낮 9°'); // 비슷하면 체감을 따로 말하지 않는다
    expect(day(high: -0.4, low: -6).dayTemp, '낮 체감 0°');
    expect(day(forecast: false).dayTemp, '평년 낮 9°');
  });

  test('평년 기온: 열두 달 모두 예보가 아니라고 표시한다', () {
    for (var m = 1; m <= 12; m++) {
      final d = DayWeather.typical(DateTime(2027, m, 15, 20));
      expect(d.isForecast, isFalse);
      expect(d.isWet, isFalse);
      expect(d.high, greaterThan(d.low));
      expect(d.date, DateTime(2027, m, 15));
    }
  });

  group('WeatherViewModel', () {
    late ManualWeather repo;
    late DateTime now;
    late WeatherViewModel vm;
    List<DayWeather> forecast(double high) => [
      for (var i = 0; i < 16; i++)
        DayWeather(
          date: DateTime(now.year, now.month, now.day + i),
          code: 0,
          high: high,
          low: 0,
        ),
    ];
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    setUp(() {
      repo = ManualWeather();
      now = DateTime(2026, 12, 23, 23, 40);
      vm = WeatherViewModel(repo, now: () => now);
    });

    test('여러 화면이 동시에 물어도 도시마다 한 번만 요청한다', () async {
      expect(vm.statusOf(seoul), WeatherStatus.loading); // 이것만으로도 요청이 나간다
      for (var i = 0; i < 5; i++) {
        expect(vm.day(seoul, now).isForecast, isFalse);
      }
      vm.day(busan, now);
      final again = vm.refresh(seoul); // 로딩 중 새로고침도 겹치지 않는다
      expect([for (final c in repo.calls) c.$1], ['서울', '부산']);
      repo.calls.first.$2.complete(forecast(7));
      await again;
      expect(vm.statusOf(seoul), WeatherStatus.ready);
      expect(vm.day(seoul, now).high, 7);
      expect(vm.day(seoul, DateTime(2027, 3, 1)).isForecast, isFalse);
      expect(vm.statusOf(busan), WeatherStatus.loading);
    });

    test('실패하면 1분 뒤 다시 묻고, 새로고침은 바로 묻는다', () async {
      vm.day(seoul, now);
      repo.calls.last.$2.completeError(Exception());
      await settle();
      expect(vm.statusOf(seoul), WeatherStatus.error);
      vm.day(seoul, now);
      expect(repo.calls.length, 1); // 다시 그릴 때마다 묻지는 않는다

      now = now.add(const Duration(seconds: 61));
      vm.day(seoul, now);
      expect(repo.calls.length, 2);
      repo.calls.last.$2.completeError(Exception());
      await settle();

      final done = vm.refresh(seoul);
      expect(vm.statusOf(seoul), WeatherStatus.loading);
      repo.calls.last.$2.complete(forecast(3));
      await done;
      expect(vm.statusOf(seoul), WeatherStatus.ready);
    });

    test('자정이 지나면 새로 받고, 그동안과 실패 뒤에는 옛 예보를 쓴다', () async {
      vm.day(seoul, now);
      repo.calls.last.$2.complete(forecast(7));
      await settle();
      now = now.add(const Duration(minutes: 30)); // 00:10
      expect(vm.day(seoul, now).high, 7);
      expect(repo.calls.length, 2);
      repo.calls.last.$2.completeError(Exception());
      await settle();
      expect(vm.statusOf(seoul), WeatherStatus.ready);
      expect(vm.day(seoul, now).isForecast, isTrue);
    });

    test('화면이 닫힌 뒤 온 답은 조용히 버린다', () async {
      vm.day(seoul, now);
      vm.dispose();
      repo.calls.last.$2.complete(forecast(7));
      await settle();
    });

    testWidgets('바로 실패하는 요청도 build 도중에 알리지 않는다', (tester) async {
      repo.throwNow = true;
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: vm,
          builder: (_, _) {
            vm.day(seoul, now);
            return Text(
              vm.statusOf(seoul).name,
              textDirection: TextDirection.ltr,
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('error'), findsOneWidget);
    });
  });

  group('SettingsViewModel', () {
    test('켤 때 못 읽은 설정은 다시 읽고, 한 번 읽었으면 더 묻지 않는다', () async {
      final repo = _OffProfile()
        ..data.addAll({'homeCity': '부산', 'style': 'closet'});
      final vm = SettingsViewModel(repo);
      await pumpEventQueue();
      expect((repo.asked, vm.homeCity.name), (1, '서울'));

      repo.off = false;
      await Future.wait([vm.restoreIfNeeded(), vm.restoreIfNeeded()]);
      expect((repo.asked, vm.homeCity.name), (2, '부산'));
      expect(vm.style, AppStyle.closet);
      await vm.restoreIfNeeded();
      expect(repo.asked, 2);
    });

    test('읽어 오기 전에 바꾼 칸만 지키고 나머지는 서버 값', () async {
      final repo = SlowProfile();
      final vm = SettingsViewModel(repo);
      unawaited(vm.setHomeCity(busan));
      repo.answer.complete({'style': 'closet', 'homeCity': '제주'});
      await pumpEventQueue();
      expect(vm.homeCity.name, '부산');
      expect(vm.style, AppStyle.closet);
      expect(vm.cityOf('').name, '부산');
      expect(vm.cityOf('제주').name, '제주');
    });

    test('이상한 값은 기본값으로, 닫힌 뒤 온 답은 버린다', () async {
      final odd = SlowProfile();
      final vm = SettingsViewModel(odd);
      odd.answer.complete({'style': 3, 'homeCity': '화성'});
      await pumpEventQueue();
      expect((vm.style, vm.homeCity.name), (AppStyle.closet, '서울'));

      final late = SlowProfile();
      SettingsViewModel(late).dispose();
      late.answer.complete({'style': 'closet'});
      await pumpEventQueue();
    });

    test('빨리 여러 번 바꿔도 누른 순서대로 저장하고, 실패를 알려 준다', () async {
      final repo = SlowProfile();
      final vm = SettingsViewModel(repo);
      final first = vm.setStyle(AppStyle.closet);
      expect(await vm.setStyle(AppStyle.band), isTrue);
      expect(await first, isTrue);
      expect(repo.saved, [
        {'style': 'closet'},
        {'style': 'band'},
      ]);
      repo.fail = true;
      expect(await vm.setHomeCity(busan), isFalse);
      expect(vm.homeCity.name, '부산'); // 화면은 바뀐 값 그대로
      repo.fail = false;
      expect(await vm.setHomeCity(seoul), isTrue); // 실패 뒤에도 저장된다
    });
  });
}
