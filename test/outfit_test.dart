// 코디 추천 규칙 테스트 — 씨앗 옷장(demoItems)으로 실제 날씨 · 일정을 넣어 보고, 규칙이 늘 지켜지는지 본다.
import 'dart:math';

import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/logic/josa.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/style_profile.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';

final owned = demoItems.where((i) => i.owned).toList();

DayWeather sky(
  double high,
  double low, {
  int code = 0,
  int rain = 0,
  double wind = 0,
  bool forecast = true,
}) => DayWeather(
  date: DateTime(2026, 12, 23),
  code: code,
  high: high,
  low: low,
  rainChance: rain,
  wind: wind,
  isForecast: forecast,
);

final freezing = sky(-6, -12), cold = sky(5, -3), mild = sky(17, 11);
final warm = sky(22, 14), hot = sky(31, 24);

List<Outfit> ask(
  String look,
  DayWeather w, {
  List<Item>? closet,
  Item? must,
  Set<String> liked = const {},
  Set<String> worn = const {},
  int count = 3,
}) => recommendOutfits(
  OutfitRequest(
    closet: closet ?? owned,
    weather: w,
    look: look,
    mustInclude: must,
    liked: liked,
    recentlyWorn: worn,
  ),
  count: count,
);

List<String> names(Outfit o) => [for (final i in o.items) i.name];

Item item(
  String id,
  String category, {
  int warmth = 2,
  String look = '캐주얼',
  String hex = '#888888',
  bool own = true,
}) => Item(
  id: id,
  name: '$category$id',
  category: category,
  warmth: warmth,
  look: look,
  hex: hex,
  owned: own,
);

void main() {
  group('상황별 추천 (씨앗 옷장)', () {
    test('-10° 출근: 두꺼운 코트 · 니트 · 머플러', () {
      final best = ask('단정', freezing).first;
      expect(names(best), [
        '블랙 롱코트',
        '오트밀 니트',
        '차콜 와이드 슬랙스',
        '블랙 로퍼',
        '네이비 머플러',
      ]);
      expect(best.reasons.first, contains('블랙 롱코트로 보온했어요'));
      expect(best.cautions.single, '차콜 와이드 슬랙스는 얇으니 안에 한 겹 더 입으세요');
    });

    test('5° 발표: 슬랙스 · 로퍼를 갖추고 데님은 권하지 않는다', () {
      final all = ask('포멀', cold);
      expect(all.length, 3);
      for (final o in all) {
        expect(names(o), containsAll(['차콜 와이드 슬랙스', '블랙 로퍼']));
        expect(names(o), isNot(contains('스카이 숏패딩')));
      }
      expect(all.first.reasons, contains('5° / -3° 날씨에 맞는 두께예요'));
    });

    test('비 오는 15°: 패딩 대신 가볍게, 우산을 챙긴다', () {
      for (final look in ['단정', '캐주얼']) {
        for (final o in ask(look, sky(17, 11, code: 61))) {
          expect(names(o), isNot(contains('스카이 숏패딩')), reason: look);
          expect(o.cautions, contains('비 소식이 있어요. 우산을 챙기세요'));
          expect(o.missing, isEmpty);
        }
      }
      final casual = ask('캐주얼', sky(17, 11, code: 61)).first;
      expect(casual.cautions, contains('쌀쌀할 수 있으니 얇은 겉옷을 챙기세요'));
      expect(casual.cautions, contains('실버 스니커즈는 밝은색이라 젖으면 얼룩질 수 있어요'));
    });

    test('30° 데이트: 얇은 셔츠, 겉옷 · 머플러 · 니트는 없다', () {
      final all = ask('단정', hot);
      expect(names(all.first).first, '화이트 셔츠');
      for (final o in all) {
        expect(o.items.map((i) => i.category), isNot(contains('아우터')));
        expect(o.items.every((i) => i.warmth < 3), isTrue);
        // 데님 · 슬랙스는 두께가 보통이라 '맞는 두께'라고 하지 않는다
        expect(o.reasons.join(), isNot(contains('맞는 두께')));
        expect(o.cautions.join(), contains('더울 수 있어요'));
      }
    });

    test('운동: 운동복이 없으면 편한 옷 + 그 사실을 알린다', () {
      for (final w in [cold, warm]) {
        final best = ask('운동', w).first;
        expect(names(best), containsAll(['멜란지 맨투맨', '실버 스니커즈']));
        expect(best.cautions.join(), contains('운동복이 아니라'));
        expect(best.reasons.join(), isNot(contains('운동 분위기')));
        expect(best.cautions.join(), contains('움직이면 조금 더울 수 있어요'));
      }
    });

    test('운동: 운동복이 있으면 한겨울에도 먼저 고른다', () {
      final gym = [
        ...owned,
        item('g1', '상의', warmth: 1, look: '운동'),
        item('g2', '하의', warmth: 1, look: '운동'),
        item('g3', '신발', warmth: 1, look: '운동'),
        item('d', '원피스', look: '캐주얼'),
      ];
      for (final w in [freezing, cold, mild, warm, hot]) {
        final ids = ask('운동', w, closet: gym).first.items.map((i) => i.id);
        expect(ids, containsAll(['g1', 'g2', 'g3']));
        expect(ids, isNot(contains('d')));
      }
    });

    test('결혼식: 셔츠와 슬랙스, 겨울이면 코트까지', () {
      final spring = ask('포멀', warm);
      expect(names(spring.first), ['화이트 셔츠', '차콜 와이드 슬랙스', '블랙 로퍼']);
      for (final o in spring) {
        expect(names(o), contains('차콜 와이드 슬랙스'));
      }
      expect(names(ask('포멀', sky(3, -5)).first), contains('블랙 롱코트'));
    });

    test('겨울 여행: 패딩과 스니커즈', () {
      expect(
        names(ask('캐주얼', cold).first),
        containsAll(['스카이 숏패딩', '실버 스니커즈']),
      );
    });
  });

  group('늘 지켜야 하는 규칙', () {
    test('무작위 옷장 400개: 중복 없음 · 순서 · 후보 제외 · 겉옷 · 빠진 종류', () {
      final rnd = Random(7);
      T pick<T>(List<T> l) => l[rnd.nextInt(l.length)];
      String hex() =>
          '#${rnd.nextInt(0x1000000).toRadixString(16).padLeft(6, '0')}';
      for (var n = 0; n < 400; n++) {
        final closet = [
          for (var k = 0; k < rnd.nextInt(16); k++)
            item(
              '$k',
              pick(itemCategories),
              warmth: 1 + rnd.nextInt(3),
              look: pick(itemLooks),
              hex: hex(),
              own: rnd.nextInt(5) > 0,
            ),
        ];
        final before = [...closet];
        final low = rnd.nextInt(45) - 15.0;
        final w = sky(
          low + rnd.nextInt(14),
          low,
          code: pick(const [0, 3, 51, 61, 71, 95]),
        );
        final look = pick(itemLooks);
        final must = closet.isEmpty || rnd.nextBool() ? null : pick(closet);
        final all = ask(look, w, closet: closet, must: must);

        expect(closet, before); // 옷장 순서를 건드리지 않는다
        expect(all.length, lessThanOrEqualTo(3));
        final has = {
          for (final i in closet)
            if (i.owned || i == must) i.category,
        };
        final bodies = <String>{};
        for (final o in all) {
          final cats = [for (final i in o.items) i.category];
          expect({for (final i in o.items) i.id}.length, o.items.length);
          final order = [
            for (final c in ['아우터', '상의', '하의', '원피스', '신발', '포인트'])
              if (cats.contains(c)) c,
          ];
          expect(cats, order); // 종류마다 하나 · 정해진 순서
          expect(cats.contains('원피스') && cats.contains('상의'), isFalse);
          expect(o.items.every((i) => i.owned || i == must), isTrue);
          if (must != null) expect(o.items, contains(must));
          if (warmthTargetFor(w).outer == 0 && must?.category != '아우터') {
            expect(cats, isNot(contains('아우터')));
          }
          expect(o.score, lessThanOrEqualTo(all.first.score));
          expect(
            bodies.add(
              [
                for (final i in o.items)
                  if ('상의하의원피스'.contains(i.category)) i.id,
              ].join('+'),
            ),
            isTrue,
          );
          // missing은 정말 옷장에 하나도 없는 종류만
          for (final m in o.missing) {
            final other = must?.category == '하의' ? '상의' : '하의';
            expect(has.contains(m) && m != other, isFalse, reason: m);
            expect(cats, isNot(contains(m)));
          }
          expect(o.reasons.toSet().length, o.reasons.length);
          expect([...o.reasons, ...o.cautions].join(), isNot(contains('(')));
        }
      }
    });

    test('꼭 넣을 옷은 종류 · 날씨 · 분위기와 상관없이 들어간다', () {
      for (final c in itemCategories) {
        for (final w in [freezing, mild, hot]) {
          for (final look in itemLooks) {
            final must = item('wish', c, warmth: 3, look: '포멀', own: false);
            final all = ask(look, w, must: must);
            expect(all, isNotEmpty);
            for (final o in all) {
              expect(o.items.where((i) => i.id == 'wish').length, 1);
            }
          }
        }
      }
      final coat = ask('단정', hot, must: owned[1]).first;
      expect(coat.cautions.first, '겉옷이 필요 없는 기온이라 블랙 롱코트는 더울 수 있어요');
      expect(coat.reasons.join(), isNot(contains('두께')));
    });

    test('빈 옷장 · 몸통이 없는 옷장 · 모르는 종류 · count 0은 빈 목록', () {
      expect(ask('단정', cold, closet: const []), isEmpty);
      expect(ask('단정', cold, closet: [owned[1], owned[6]]), isEmpty);
      expect(ask('단정', cold, must: item('x', '모자')), isEmpty);
      expect(ask('단정', cold, count: 0), isEmpty);
    });

    test('살까 고민 중인 옷은 섞여 있어도 쓰지 않고, 꼭 넣을 때만 쓴다', () {
      final burgundy = demoItems.last;
      expect(burgundy.owned, isFalse);
      for (final look in itemLooks) {
        for (final o in ask(look, cold, closet: demoItems)) {
          expect(names(o), isNot(contains('버건디 니트')));
        }
      }
      expect(
        names(ask('단정', cold, closet: demoItems, must: burgundy).first),
        contains('버건디 니트'),
      );
    });

    test('점수가 같아도 옷장 순서와 상관없이 같은 추천', () {
      final twins = [
        for (var k = 10; k < 40; k++)
          item('$k', itemCategories[k % 6], warmth: 2),
      ];
      List<List<String>> ids(List<Item> c) => [
        for (final o in ask('캐주얼', mild, closet: c))
          [for (final i in o.items) i.id],
      ];
      final first = ids(twins);
      for (var seed = 0; seed < 5; seed++) {
        expect(ids([...twins]..shuffle(Random(seed))), first);
      }
    });

    test('옷이 200벌이어도 0.1초 안에', () {
      final many = [
        for (var k = 0; k < 200; k++)
          owned[k % owned.length].copyWith(id: 'x$k'),
      ];
      ask('단정', cold, closet: many); // 첫 실행은 준비 시간
      final watch = Stopwatch()..start();
      expect(ask('단정', cold, closet: many), hasLength(3));
      expect(watch.elapsedMilliseconds, lessThan(100));
    });

    test('빠진 종류를 적는다: 신발 · 하의 · 아우터', () {
      final top = [owned.first];
      final o = ask('단정', cold, closet: top).single;
      expect(o.missing, ['아우터', '하의', '신발']);
      expect(o.cautions, contains('겉옷 없이는 추운 기온이에요'));
      expect(o.reasons.join(), isNot(contains('두께')));
      expect(ask('단정', hot, closet: top).single.missing, ['하의', '신발']);
      final dress = ask('단정', warm, closet: [item('d', '원피스')]).single;
      expect(dress.missing, ['신발']);
    });

    test('가까운 일정에 입은 상의는 닷새 동안 돌아가며 바뀐다', () {
      final tops = <String>[];
      for (var day = 0; day < 5; day++) {
        final worn = tops.reversed.take(2).toSet();
        final o = ask('단정', cold, worn: worn).first;
        final top = o.items.firstWhere((i) => i.category == '상의');
        expect(worn, isNot(contains(top.id)));
        if (worn.isNotEmpty) {
          expect(o.reasons, contains('가까운 다른 일정과 겹치지 않는 상의예요'));
        }
        tops.add(top.id);
      }
      expect(tops.toSet().length, greaterThanOrEqualTo(3));
      // 하나뿐이면 그대로 권하되 사실대로 알린다
      final only = [owned[4], owned[2]];
      final o = ask('단정', cold, closet: only, worn: {'5'}).single;
      expect(o.cautions, contains('버터 니트는 가까운 다른 일정에도 입는 옷이에요'));
    });

    test('원피스로 한 벌이 되면 윗옷 없는 코디는 권하지 않는다', () {
      final closet = [
        item('b', '하의'),
        item('d', '원피스', warmth: 3, look: '단정'),
        item('s', '신발'),
      ];
      final o = ask('캐주얼', warm, closet: closet).single;
      expect(o.items.map((i) => i.id), ['d', 's']);
      expect(o.missing, isEmpty);
    });

    test('하트를 눌렀어도 따뜻한 날 머플러는 권하지 않는다', () {
      for (final o in ask('단정', mild, liked: {'14'})) {
        expect(names(o), isNot(contains('네이비 머플러')));
      }
    });

    test('하트를 누른 옷을 먼저 고르고 이유에 적는다', () {
      final o = ask('단정', cold, liked: {'5'}).first;
      expect(names(o), contains('버터 니트'));
      expect(o.reasons, contains('하트를 누른 옷을 넣었어요'));
      expect(ask('단정', cold).first.reasons.join(), isNot(contains('하트')));
    });
  });

  group('이유는 사실만', () {
    List<Item> set(
      int top,
      int bottom, {
      String look = '캐주얼',
      String hex = '#888888',
      String bottomHex = '#888888',
    }) => [
      item('t', '상의', warmth: top, look: look, hex: hex),
      item('b', '하의', warmth: bottom, look: look, hex: bottomHex),
    ];

    test('더운 날 두꺼운 옷은 덥다고 한다', () {
      final o = ask('캐주얼', hot, closet: set(3, 1)).single;
      expect(o.cautions, contains('상의t는 이 기온엔 더워요'));
      expect(o.reasons.join(), isNot(contains('두께')));
      final ok = ask('캐주얼', hot, closet: set(1, 1)).single;
      expect(ok.reasons.first, '31° / 24° 날씨에 맞는 두께예요');
    });

    test('겉옷까지 얇으면 보온했다고 하지 않는다', () {
      final o = ask(
        '캐주얼',
        freezing,
        closet: [...set(3, 3), item('o', '아우터', warmth: 1)],
      ).single;
      expect(o.cautions, contains('아우터o가 이 기온엔 얇아요. 겹쳐 입으세요'));
      expect(o.reasons.join(), isNot(contains('보온')));
    });

    test('평년 기온이면 예보인 척하지 않는다', () {
      final o = ask(
        '캐주얼',
        DayWeather.typical(DateTime(2027, 7, 1)),
        closet: set(1, 1),
      ).single;
      expect(o.reasons.first, startsWith('서울 평년 기온 '));
      final wide = sky(20, 5, forecast: false);
      expect(ask('캐주얼', wide).first.cautions.join(), isNot(contains('일교차')));
      expect(ask('캐주얼', sky(20, 5)).first.cautions.join(), contains('일교차'));
    });

    test('분위기: 딱 맞음 · 가까움 · 다름을 구분한다', () {
      String all(String want, String have) {
        final o = ask(want, warm, closet: set(1, 2, look: have)).single;
        return [...o.reasons, ...o.cautions].join('/');
      }

      expect(all('포멀', '포멀'), contains('포멀 분위기로 맞췄어요'));
      expect(all('포멀', '단정'), contains('포멀 분위기에 가깝게 맞췄어요'));
      expect(all('포멀', '캐주얼'), contains("상의t는 '포멀' 분위기와 조금 달라요"));
      expect(all('캐주얼', '운동'), contains('캐주얼 분위기에 가깝게 맞췄어요'));
    });

    test('편한 옷뿐이면 단정 분위기라고 칭찬하지 않는다', () {
      final o = ask('단정', warm, closet: set(1, 2)).single;
      expect(o.cautions, contains('단정한 옷이 아니라 편한 옷이에요'));
      expect(o.reasons.join(), isNot(contains('단정 분위기')));
    });

    test('두꺼운 겉옷을 입는 운동은 움직이기 좋은 두께라고 하지 않는다', () {
      final closet = [
        ...set(2, 2),
        item('o', '아우터', warmth: 3),
        item('s', '신발'),
      ];
      final o = ask('운동', freezing, closet: closet).single;
      expect(o.reasons.join(), isNot(contains('움직이기 좋은')));
      expect(o.cautions, contains('아우터o는 움직이면 더울 수 있어요. 몸이 풀리면 벗으세요'));
      final light = ask(
        '운동',
        mild,
        closet: [
          ...set(1, 1, look: '운동'),
          item('o', '아우터', warmth: 1, look: '운동'),
        ],
      ).single;
      expect(light.reasons.first, contains('움직이기 좋은 두께예요'));
    });

    test('날씨와 두 단계 어긋난 신발은 칭찬하지 않고 알린다', () {
      final snow = ask(
        '캐주얼',
        freezing,
        closet: [
          ...set(3, 3),
          item('o', '아우터', warmth: 3),
          item('s', '신발', warmth: 1),
        ],
      ).single;
      expect(snow.cautions, contains('신발s는 이 기온엔 발이 시릴 수 있어요'));
      expect(snow.reasons.join(), isNot(contains('맞는 두께')));
      final summer = ask(
        '캐주얼',
        hot,
        closet: [...set(1, 1), item('s', '신발', warmth: 3)],
      ).single;
      expect(summer.cautions, contains('신발s는 이 기온엔 더워요'));
    });

    test('색: 부딪히면 이유 대신 아쉬운 점으로', () {
      final clash = ask(
        '캐주얼',
        warm,
        closet: set(1, 2, hex: '#D02020', bottomHex: '#20A040'),
      ).single;
      expect(clash.cautions, contains('상의t와 하의b의 색이 부딪힐 수 있어요'));
      expect(clash.reasons.join(), isNot(contains('색')));
      final one = ask('캐주얼', warm, closet: set(1, 2, hex: '#D02020')).single;
      expect(one.reasons, contains('상의t의 색을 차분한 색이 받쳐 줘요'));
    });

    test('눈 · 확률만 높은 날의 문장', () {
      String cautions(DayWeather w) => ask('캐주얼', w).first.cautions.join('/');
      expect(cautions(sky(1, -5, code: 73)), contains('눈 소식'));
      final maybe = cautions(sky(15, 9, code: 3, rain: 70));
      expect(maybe, contains('강수 확률이 70%예요'));
      expect(maybe, isNot(contains('비 소식')));
    });
  });

  test('색 조화: 데님은 바탕색, 순서를 바꿔도 같은 값', () {
    const denim = Color(0xFF8FA8C8), burgundy = Color(0xFF7A3B45);
    expect(isNeutral(denim), isTrue);
    expect(isNeutral(burgundy), isFalse);
    expect(isNeutral(const Color(0xFF2050D0)), isFalse);
    final rnd = Random(1);
    for (var k = 0; k < 200; k++) {
      final a = Color(0xFF000000 | rnd.nextInt(0x1000000));
      final b = Color(0xFF000000 | rnd.nextInt(0x1000000));
      expect(colorHarmony(a, b), colorHarmony(b, a));
      expect(colorHarmony(a, b), inInclusiveRange(-1, 1));
    }
  });

  test('옷차림 문장과 추천 두께가 모든 기온에서 맞는다', () {
    WarmthTarget? previous;
    for (var t = -25; t <= 40; t++) {
      final w = sky(t.toDouble(), t.toDouble());
      final target = warmthTargetFor(w), text = dressAdvice(w);
      expect(text.contains('겉옷') || text.contains('코트'), target.outer > 0);
      expect(text.contains('두꺼운'), target.outer == 3);
      if (text.contains('반팔')) expect(target.top, 1);
      if (text.contains('니트')) expect(target.top, 3);
      if (previous != null) {
        expect(target.top, lessThanOrEqualTo(previous.top));
        expect(target.bottom, lessThanOrEqualTo(previous.bottom));
        expect(target.outer, lessThanOrEqualTo(previous.outer));
      }
      previous = target;
    }
  });

  test('조사: 받침 · ㄹ · 괄호 · 숫자 · 영어', () {
    expect(josa('니트', '은', '는'), '니트는');
    expect(josa('맨투맨', '은', '는'), '맨투맨은');
    expect(josa('코트', '으로', '로'), '코트로');
    expect(josa('패딩', '으로', '로'), '패딩으로');
    expect(josa('샌들', '으로', '로'), '샌들로');
    expect(josa('샌들', '이', '가'), '샌들이');
    expect(josa('코트(겨울)', '을', '를'), '코트(겨울)을');
    expect(josa('501', '으로', '로'), '501로');
    expect(josa('셔츠 2', '은', '는'), '셔츠 2는');
    expect(josa('Denim', '이', '가'), 'Denim이');
    expect(josa('hoodie', '이', '가'), 'hoodie가');
    for (final w in [
      'black jacket',
      'ZIP-UP',
      'crop top',
      'eco bag',
      'black',
    ]) {
      expect(josa(w, '은', '는'), '$w은');
    }
    for (final w in ['shirt', 'knit', 'coat', 'skirt', 'cape']) {
      expect(josa(w, '은', '는'), '$w는');
    }
    expect(josa('', '은', '는'), '는');
  });

  test('평소 옷차림: 기록만 세고, 앞으로의 일정 · 지운 옷은 뺀다', () {
    Plan plan(String id, int day, List<String> outfit) => Plan(
      id: id,
      title: '일정',
      date: DateTime(2026, 12, day, 15),
      outfit: outfit,
    );
    final profile = StyleProfile.from(
      [
        plan('1', 21, ['1', '3', '3']),
        plan('2', 23, ['1', '지운 옷']),
        plan('3', 24, ['5']),
        plan('4', 22, []),
      ],
      owned,
      until: DateTime(2026, 12, 23, 9),
    );
    expect(profile.wornDays, 2);
    expect(profile.counts, {'1': 2, '3': 1});
    expect(profile.look, '단정');
    expect(profile.colors, ['#E4DED4', '#4A4D54']);
    final none = StyleProfile.from([], owned, until: DateTime(2026));
    expect(none.look, isNull);
  });
}
