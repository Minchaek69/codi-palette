// 코디 추천 규칙 테스트 — 고정한 옷장(sampleItems)으로 실제 날씨 · 일정을 넣어 보고, 규칙이 늘 지켜지는지 본다.
import 'dart:math';

import 'package:codi_palette/logic/josa.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/style_profile.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';

/// 추천 · 쇼핑 테스트가 같이 쓰는 옷 15벌 (마지막은 살까 고민 중).
/// 데모 데이터가 늘어도 기대한 추천이 바뀌지 않게 여기에 고정한다.
const sampleItems = [
  Item(
    id: '1',
    name: '오트밀 니트',
    category: '상의',
    code: 'KNT-204',
    hex: '#E4DED4',
    note: '데일리 기본.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '2',
    name: '블랙 롱코트',
    category: '아우터',
    code: 'OUT-318',
    hex: '#26272B',
    note: '겨울 메인 아우터.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '3',
    name: '차콜 와이드 슬랙스',
    category: '하의',
    code: 'PNT-900',
    hex: '#4A4D54',
    note: '어디든 무난.',
    warmth: 2,
    look: '포멀',
  ),
  Item(
    id: '4',
    name: '화이트 셔츠',
    category: '상의',
    code: 'SHT-101',
    hex: '#F4F4F1',
    note: '',
    warmth: 1,
    look: '포멀',
  ),
  Item(
    id: '5',
    name: '버터 니트',
    category: '상의',
    code: 'KNT-507',
    hex: '#ECE2B4',
    note: '은은한 포인트.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '6',
    name: '워싱 데님',
    category: '하의',
    code: 'DNM-221',
    hex: '#9FB1C7',
    note: '봄·가을.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '7',
    name: '블랙 로퍼',
    category: '신발',
    code: 'SHO-330',
    hex: '#2D2D30',
    note: '어디든 깔끔하게.',
    warmth: 2,
    look: '단정',
  ),
  Item(
    id: '8',
    name: '라일락 가디건',
    category: '상의',
    code: 'KNT-414',
    hex: '#CBC3DB',
    note: '포인트 상의.',
    warmth: 2,
    look: '단정',
  ),
  Item(
    id: '9',
    name: '세이지 카고 팬츠',
    category: '하의',
    code: 'PNT-620',
    hex: '#A9B2A1',
    note: '편하고 넉넉한 핏.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '10',
    name: '라이트그레이 코트',
    category: '아우터',
    code: 'OUT-511',
    hex: '#C5C8CD',
    note: '격식 있는 날.',
    warmth: 2,
    look: '포멀',
  ),
  Item(
    id: '11',
    name: '멜란지 맨투맨',
    category: '상의',
    code: 'SWT-115',
    hex: '#B7BABF',
    note: '편한 날.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '12',
    name: '실버 스니커즈',
    category: '신발',
    code: 'SHO-102',
    hex: '#DADDE1',
    note: '',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '13',
    name: '스카이 숏패딩',
    category: '아우터',
    code: 'OUT-720',
    hex: '#B7CADA',
    note: '한파용.',
    warmth: 3,
    look: '캐주얼',
  ),
  Item(
    id: '14',
    name: '네이비 머플러',
    category: '포인트',
    code: 'ACC-041',
    hex: '#3B4660',
    note: '목이 추운 날.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '15',
    name: '버건디 니트',
    category: '상의',
    code: '',
    hex: '#7A3B45',
    note: '살까 고민 중.',
    warmth: 3,
    look: '단정',
    owned: false,
  ),
];

final owned = sampleItems.where((i) => i.owned).toList();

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
      // 조금 갖춰 보여도 비 오는 날엔 얇은 코트를 걸친다. 패딩뿐이면 안 입고 알린다
      expect(names(casual).first, '라이트그레이 코트');
      final padded = [
        for (final i in owned)
          if (i.name != '라이트그레이 코트') i,
      ];
      expect(
        ask('캐주얼', sky(17, 11, code: 61), closet: padded).first.cautions,
        contains('쌀쌀할 수 있으니 얇은 겉옷을 챙기세요'),
      );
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
        // 쌀쌀한 날의 긴바지는 덥다고 하지 않는다
        expect(
          best.cautions.contains('세이지 카고 팬츠는 움직이면 조금 더울 수 있어요'),
          w == warm,
        );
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
          // 날씨 · 자리에 덜 어긋난 것이 먼저, 그다음이 점수
          expect(o.rank, lessThanOrEqualTo(all.first.rank));
          expect(o.off, greaterThanOrEqualTo(all.first.off));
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
      final burgundy = sampleItems.last;
      expect(burgundy.owned, isFalse);
      for (final look in itemLooks) {
        for (final o in ask(look, cold, closet: sampleItems)) {
          expect(names(o), isNot(contains('버건디 니트')));
        }
      }
      expect(
        names(ask('단정', cold, closet: sampleItems, must: burgundy).first),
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

    test('이유를 빼고 세어도 같은 코디를 같은 순서로 준다', () {
      for (final look in itemLooks) {
        for (final w in [freezing, cold, mild, hot]) {
          final full = ask(look, w, count: 50);
          final quick = recommendOutfits(
            OutfitRequest(closet: owned, weather: w, look: look),
            count: 50,
            explain: false,
          );
          expect(quick.map(names), full.map(names));
          expect(quick.map((o) => o.score), full.map((o) => o.score));
          expect(quick.map((o) => o.missing), full.map((o) => o.missing));
          expect(quick.expand((o) => [...o.reasons, ...o.cautions]), isEmpty);
        }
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
      expect(o.reasons, contains('최애 옷을 넣었어요'));
      expect(ask('단정', cold).first.reasons.join(), isNot(contains('최애')));
    });
  });

  group('날씨가 먼저다', () {
    Item outer(String name, {int warmth = 1, String look = '캐주얼'}) =>
        item(name, '아우터', warmth: warmth, look: look).copyWith(name: name);
    Item named(String name, String category, {int warmth = 2}) =>
        item(name, category, warmth: warmth).copyWith(name: name);
    final base = [
      item('t', '상의', warmth: 1),
      item('t2', '상의', warmth: 2),
      item('b', '하의'),
      item('s', '신발'),
    ];
    final breezy = sky(22, 14, wind: 32);

    test('같은 19°라도 바람이 불면 바람을 막는 겉옷을 입는다', () {
      final closet = [
        ...base,
        outer('베이지 가디건'),
        outer('네이비 바람막이'),
        outer('크림 플리스'),
      ];
      final calm = ask('캐주얼', warm, closet: closet).first;
      expect(names(calm), isNot(contains(contains('바람막이'))));
      expect([...calm.reasons, ...calm.cautions].join(), isNot(contains('바람')));

      // 가디건에 하트를 눌렀어도 바람이 먼저다
      final o = ask('캐주얼', breezy, closet: closet, liked: {'베이지 가디건'}).first;
      expect(names(o).first, '네이비 바람막이');
      expect(o.off, 0);
      expect(o.reasons.first, '바람이 세요(최대 9m/s) — 바람을 막는 바람막이를 골랐어요');
      expect(dressAdvice(breezy), '바람이 세요. 얇은 겉옷을 하나 걸치세요.');
      final light = sky(24, 16, wind: 26); // 기온만 보면 겉옷이 필요 없는 날
      expect(dressAdvice(light), '바람이 조금 세요. 바람을 막을 얇은 겉옷을 하나 걸치세요.');
      expect(names(ask('캐주얼', light, closet: closet).first).first, '네이비 바람막이');

      // 가디건뿐이면 입되, 바람이 든다고 말한다
      final only = ask('캐주얼', breezy, closet: [...base, outer('베이지 가디건')]);
      expect(
        only.first.cautions,
        contains('바람이 세요(최대 9m/s) — 가디건은 바람이 스며들 수 있어요'),
      );
      expect(only.first.reasons.join(), isNot(contains('바람')));

      // 겉옷이 없으면 챙기라고 한다
      final none = ask('캐주얼', breezy, closet: base).first;
      expect(none.missing, ['아우터']);
      expect(none.cautions.join(), contains('바람을 막을 얇은 겉옷을 챙기세요'));
    });

    test('더운 날은 바람이 불어도 겉옷을 뺀다', () {
      final closet = [...base, outer('네이비 바람막이')];
      final o = ask('캐주얼', sky(31, 24, wind: 40), closet: closet).first;
      expect(names(o), isNot(contains('네이비 바람막이')));
      expect(o.reasons, contains('더운 날이라 겉옷은 뺐어요'));
      expect([...o.reasons, ...o.cautions].join(), isNot(contains('바람')));
      // 가진 겉옷이 없으면 뺐다고 하지 않는다
      expect(
        ask('캐주얼', hot, closet: base).first.reasons.join(),
        isNot(contains('뺐어요')),
      );
    });

    test('예보가 없으면 바람 이야기를 하지 않는다', () {
      final w = sky(22, 14, wind: 40, forecast: false);
      expect(w.isWindy, isFalse);
      final o = ask('캐주얼', w, closet: [...base, outer('네이비 바람막이')]).first;
      expect(names(o), isNot(contains('네이비 바람막이')));
      expect([...o.reasons, ...o.cautions].join(), isNot(contains('바람')));
    });

    test('패딩 조끼 · 이름 모를 겉옷은 바람을 막는다고 하지 않는다', () {
      expect(blocksWind(outer('숏패딩')), isTrue);
      expect(blocksWind(outer('트렌치코트')), isTrue);
      expect(blocksWind(outer('블랙 라이더 자켓')), isTrue);
      expect(blocksWind(outer('패딩 조끼')), isFalse);
      expect(blocksWind(outer('블랙 자켓')), isFalse);
      expect(letsWindIn(outer('블랙 자켓')), isFalse);
      expect(blocksWind(named('데님 코트 셔츠', '상의')), isFalse);
    });

    test('비 · 눈 · 추위에 곤란한 신발은 뒤로, 부츠는 앞으로', () {
      final shoes = [
        named('베이지 스웨이드 로퍼', '신발'),
        named('네이비 캔버스 스니커즈', '신발'),
        named('브라운 샌들', '신발', warmth: 1),
        named('그레이 스니커즈', '신발'),
        named('블랙 첼시부츠', '신발'),
      ];
      List<Item> without(int n) => [
        ...base.take(3),
        outer('패딩', warmth: 3),
        ...shoes.take(n),
      ];
      final rain = sky(12, 5, code: 61);
      for (final w in [rain, sky(1, -6, code: 73)]) {
        final o = ask('캐주얼', w, closet: without(5), liked: {shoes[0].id}).first;
        expect(names(o), contains('블랙 첼시부츠'));
        expect(o.reasons, contains('젖어도 걱정이 적은 첼시부츠를 골랐어요'));
        expect(
          names(ask('캐주얼', w, closet: without(4)).first),
          contains('그레이 스니커즈'),
        );
      }
      final suede = ask('캐주얼', rain, closet: without(1)).first;
      expect(suede.cautions.join(), contains('베이지 스웨이드 로퍼는 젖기 쉬워요'));
      final sandal = ask(
        '캐주얼',
        cold,
        closet: [...base.take(3), shoes[2]],
      ).first;
      expect(sandal.cautions.join(), contains('브라운 샌들은 이 기온엔 발이 시릴 수 있어요'));
      // 맑은 여름에는 샌들도 좋다
      expect(
        names(ask('캐주얼', hot, closet: [...base.take(3), ...shoes]).first),
        contains('브라운 샌들'),
      );
    });

    test('바람 부는 날 짧은 치마는 조금 뒤로, 입으면 알린다', () {
      final skirt = named('핑크 미니 치마', '하의');
      final closet = [...base, outer('네이비 바람막이')];
      final both = ask('캐주얼', breezy, closet: [...closet, skirt]).first;
      expect(names(both), isNot(contains('핑크 미니 치마')));
      final only = ask('캐주얼', breezy, closet: closet, must: skirt).first;
      expect(
        only.cautions,
        contains('바람이 세요(최대 9m/s) — 핑크 미니 치마는 바람에 날릴 수 있어요'),
      );
    });

    test('추운 날의 반바지 · 격식 있는 날의 반바지는 뒤로', () {
      final shorts = named('그레이 반바지', '하의', warmth: 1);
      for (final look in ['캐주얼', '운동']) {
        final closet = [...base, outer('숏패딩', warmth: 3), shorts];
        expect(
          names(ask(look, sky(9, 2), closet: closet).first),
          isNot(contains('그레이 반바지')),
        );
      }
      final formal = [...owned, shorts.copyWith(look: '단정')];
      expect(
        names(ask('포멀', hot, closet: formal).first),
        contains('차콜 와이드 슬랙스'),
      );
    });

    test('날씨에 맞는 옷이 있으면, 하트 · 색이 좋아도 어긋난 옷이 앞서지 않는다', () {
      final rnd = Random(3);
      T pick<T>(List<T> l) => l[rnd.nextInt(l.length)];
      const kinds = ['상의', '하의', '신발', '아우터'];
      for (var n = 0; n < 300; n++) {
        final low = rnd.nextInt(40) - 12.0;
        final w = sky(
          low + 8,
          low,
          wind: pick(const [0, 30]),
          code: pick(const [0, 61]),
        );
        final t = targetFor(w, '캐주얼');
        // 딱 맞는 한 벌은 색이 제각각, 어긋난 옷에는 모두 하트
        final right = [
          for (final c in kinds)
            if (c != '아우터' || t.outer > 0)
              item(
                '맞음$c',
                c,
                warmth: warmthFor(c, t),
                hex: pick(const ['#D02020', '#20A040', '#2050D0']),
              ),
        ];
        final wrong = [
          for (final c in kinds)
            for (final d in const [-1, 1, 2])
              if (warmthFor(c, t) + d case final v when v >= 1 && v <= 3)
                item('틀림$c$d', c, warmth: v),
        ];
        final best = ask(
          '캐주얼',
          w,
          closet: [...wrong, ...right],
          liked: {for (final i in wrong) i.id},
        ).first;
        for (final i in best.items) {
          final gap = warmthGap(i, t);
          // 영하의 보통 바지는 내복을 받쳐 입으면 된다
          final layered = i.category == '하의' && w.feels < 0 && gap == -1;
          expect(
            gap == 0 || layered,
            isTrue,
            reason: '${w.feels} ${names(best)}',
          );
        }
        expect(best.off, 0);
      }
    });

    test('겉옷 · 신발까지 돌려도 첫 추천은 같고, 같은 조합은 두 번 없다', () {
      for (final look in itemLooks) {
        for (final w in [freezing, cold, mild, breezy, hot]) {
          final r = OutfitRequest(closet: owned, weather: w, look: look);
          final all = recommendOutfits(r, count: 12, vary: true);
          expect(names(all.first), names(recommendOutfits(r).first));
          expect({for (final o in all) names(o).join()}.length, all.length);
          for (final (n, o) in all.indexed.skip(1)) {
            expect(o.off, greaterThanOrEqualTo(all[n - 1].off));
          }
        }
      }
    });

    test('여러 벌을 고정하면 모두 그대로 들어간다', () {
      final r = OutfitRequest(
        closet: owned,
        weather: hot,
        look: '캐주얼',
        fixed: [owned[1], owned[4]],
        mustInclude: owned[2],
      );
      final o = recommendOutfits(r).first;
      expect(names(o).take(3), ['블랙 롱코트', '버터 니트', '차콜 와이드 슬랙스']);
      expect(o.cautions.first, contains('블랙 롱코트는 더울 수 있어요'));
    });

    test('체감 온도를 아는 날은 이유에도 적는다', () {
      final w = DayWeather(
        date: DateTime(2026, 12, 23),
        code: 0,
        high: 1,
        low: -6,
        feelsHigh: -4,
        feelsLow: -11,
      );
      expect(ask('단정', w).first.reasons, contains('낮 체감 -4° — 두꺼운 롱코트에 니트'));
    });

    test('옷 종류 부르기: 자켓은 앞말까지', () {
      expect(kindOf(outer('네이비 봄버 자켓')), '봄버 자켓');
      expect(kindOf(outer('플럼 패딩 조끼')), '패딩 조끼');
      expect(kindOf(outer('블랙 자켓')), '자켓');
      expect(kindOf(outer('블랙 롱코트')), '롱코트');
      expect(kindOf(outer('엄마가준제일좋아하는옷')), '아우터');
      expect(kindOf(outer(' ')), '아우터');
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
