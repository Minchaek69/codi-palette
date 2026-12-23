// 쇼핑 판단 테스트 — 순수 계산이라 화면 없이 확인한다.
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/logic/shopping.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter_test/flutter_test.dart';

import 'outfit_test.dart' show sampleItems;

UpcomingDay day(
  String title,
  String look, {
  double high = 3,
  double? low,
  int code = 0,
  int date = 23,
  bool forecast = true,
  double wind = 0,
}) => (
  title: title,
  look: look,
  weather: DayWeather(
    date: DateTime(2026, 12, date),
    code: code,
    high: high,
    low: low ?? high - 8,
    isForecast: forecast,
    wind: wind,
  ),
);

Item item(
  String id,
  String category, {
  String hex = '#2B3A55',
  int warmth = 3,
  String look = '단정',
  String? name,
}) => Item(
  id: id,
  name: name ?? '$category $id',
  category: category,
  hex: hex,
  warmth: warmth,
  look: look,
);

final closet = sampleItems.where((i) => i.owned).toList();
final today = day('오늘', '캐주얼');
final talk = day('기말 발표', '포멀', date: 24);

void main() {
  group('adviseOn', () {
    test('색 · 두께 · 분위기가 같은 옷이 있으면 말린다', () {
      final a = adviseOn(item('w', '상의', hex: '#EAE0B0'), closet, [today]);
      expect(a.verdict, Verdict.skip);
      expect(a.similar.first.name, '버터 니트');
      expect(a.reasons.first, contains('버터 니트'));
    });

    test('색이 달라 코디가 여럿 나오면 권하고, 그 코디는 모두 완성된 한 벌이다', () {
      final wish = sampleItems.firstWhere((i) => !i.owned);
      final a = adviseOn(wish, closet, [today, talk]);
      expect(a.verdict, Verdict.buy);
      expect(a.similar, isEmpty);
      expect(a.outfits.length, greaterThanOrEqualTo(3));
      for (final o in a.outfits) {
        expect(o.missing, isEmpty);
        expect(o.items.map((i) => i.id), contains(wish.id));
      }
      expect(a.usefulDays, isNotEmpty);
    });

    test('빠진 자리를 채우면 코디가 한 벌뿐이어도 권한다', () {
      final few = [
        item('1', '상의', look: '포멀'),
        item('2', '하의', look: '포멀'),
        item('3', '아우터', look: '포멀'),
        item('4', '신발', look: '캐주얼'),
      ];
      final a = adviseOn(item('w', '신발', look: '포멀'), few, [today, talk]);
      expect(a.verdict, Verdict.buy);
      expect(a.reasons.first, contains('기말 발표'));
      expect(a.outfits, hasLength(1));
    });

    test('겨울에 얇은 반팔은 어울리는 날이 없다고 말한다', () {
      final a = adviseOn(
        item('w', '상의', hex: '#C04040', warmth: 1, look: '캐주얼'),
        closet,
        [today],
      );
      expect(a.verdict, Verdict.think);
      expect(a.usefulDays, isEmpty);
      expect(a.outfits, isEmpty);
    });

    test('머플러가 있어도 같은 색 가방은 비슷한 옷이 아니다', () {
      final bag = item('w', '포인트', hex: '#8A6A55', name: '브라운 가방');
      expect(adviseOn(bag, closet, [today]).similar, isEmpty);
    });

    test('옷장이 비었거나 몇 벌뿐이면 아는 척하지 않는다', () {
      final wish = item('w', '상의');
      final none = adviseOn(wish, const [], [today]);
      expect(none.verdict, Verdict.think);
      expect(none.outfits, isEmpty);
      expect(none.reasons.first, contains('넣어 둔 옷이 없어'));

      final tiny = adviseOn(wish, [item('1', '하의')], [today]);
      expect(tiny.verdict, Verdict.think);
      expect(tiny.reasons.first, contains('아우터, 신발'));
      expect(adviseOn(wish, const [], const []).usefulDays, isEmpty);
    });

    test('눈 오는 날 샌들 · 한여름 털부츠는 권하지 않는다', () {
      final sandals = item('w', '신발', hex: '#C9A97E', warmth: 1, look: '캐주얼');
      final snow = day('오늘', '캐주얼', high: -4, low: -11, code: 73);
      final a = adviseOn(sandals, closet, [snow]);
      expect(a.verdict, Verdict.think);
      expect(a.usefulDays, isEmpty);
      expect(a.reasons.first, '다가오는 날씨나 일정에는 맞지 않아요');

      final summer = [
        for (var i = 0; i < 3; i++)
          item('t$i', '상의', warmth: 1, look: '캐주얼', hex: '#EEEEEE'),
        item('b', '하의', warmth: 1, look: '캐주얼'),
        item('s', '신발', look: '캐주얼', warmth: 2, hex: '#EEEEEE'),
      ];
      final boots = item('w', '신발', hex: '#6F5542', look: '캐주얼');
      final b = adviseOn(boots, summer, [day('오늘', '캐주얼', high: 33, low: 25)]);
      expect(b.verdict, Verdict.think);
      expect(b.usefulDays, isEmpty);
    });

    test('운동하는 날은 오늘 추천처럼 한 단계 얇게, 얇은 운동화도 괜찮다', () {
      final run = day('아침 러닝', '운동', high: 4);
      for (final (category, warmth) in [('상의', 1), ('신발', 1)]) {
        final wish = item('w', category, warmth: warmth, look: '운동');
        final a = adviseOn(wish, closet, [run]);
        expect(a.usefulDays, [run], reason: category);
      }
      final gym = [
        item('1', '상의', warmth: 1, look: '운동'),
        item('2', '하의', warmth: 2, look: '운동'),
        item('3', '아우터', look: '캐주얼'),
        item('4', '신발', warmth: 1, look: '운동'),
      ];
      expect(findGaps(gym, [run]), isEmpty);
    });

    test('색만 부딪히는 옷장은 한 벌이 안 된다고 하지 않는다', () {
      final clashing = [
        item('1', '상의', hex: '#B23A3A', look: '캐주얼'),
        item('2', '하의', hex: '#3F7A4F', warmth: 2, look: '캐주얼'),
        item('3', '아우터', hex: '#2A2C2F', look: '캐주얼'),
        item('4', '신발', hex: '#ECEBE6', warmth: 2, look: '캐주얼'),
      ];
      final days = [day('오늘', '캐주얼', high: 5)];
      expect(findGaps(clashing, days), isEmpty);
      final wish = item('w', '상의', hex: '#A7A9AB', warmth: 2, look: '캐주얼');
      final a = adviseOn(wish, clashing, days);
      expect(a.verdict, Verdict.think);
      expect(a.reasons.join(), isNot(contains('한 벌이 안 되는')));
      expect(a.reasons.first, '가진 옷과 맞는 코디는 1벌이에요');
      expect(a.reasons, contains('색이 부딪히지 않는 코디가 생겨요'));
    });

    test('어두워도 색이 다르면 비슷하다고 하지 않고, 두께가 다른 신발은 거의 같은 옷이 아니다', () {
      for (final (have, want) in [
        ('#4A4D50', '#4B4F3A'), // 차콜 · 카키
        ('#36393B', '#2D4A35'), // 차콜 · 포레스트그린
        ('#2A2C2F', '#1F2A44'), // 블랙 · 다크네이비
        ('#1E1E20', '#41191D'), // 블랙 · 버건디
      ]) {
        final a = adviseOn(
          item('w', '상의', hex: want),
          [item('1', '상의', hex: have)],
          [today],
        );
        expect(a.verdict, isNot(Verdict.skip), reason: want);
        expect(a.reasons.join(), isNot(contains('색이 비슷한')), reason: want);
      }
      final boots = adviseOn(
        item('w', '신발'),
        [item('1', '신발', warmth: 1)],
        [today],
      );
      expect(boots.verdict, isNot(Verdict.skip));
    });

    test('말리는 까닭이 코디 수보다 앞에 온다', () {
      final shorts = item('w', '하의', hex: '#F4F4F1', warmth: 1);
      final a = adviseOn(shorts, closet, [day('오늘', '캐주얼', high: 4)]);
      expect(a.verdict, Verdict.think);
      expect(a.reasons.first, '다가오는 날에는 가진 옷이 더 잘 맞아요');
      expect(a.reasons[1], startsWith('가진 옷과 코디'));
    });
  });

  group('findGaps', () {
    test('격식 있는 일정에 신을 신발이 없으면 알려 준다', () {
      final noFormal = [
        for (final i in closet)
          if (i.category != '신발' || i.look == '캐주얼') i,
      ];
      final gaps = findGaps(noFormal, [today, talk]);
      expect(gaps.single.category, '신발');
      expect(gaps.single.look, '포멀');
      expect(gaps.single.reason, contains('기말 발표'));
      expect(gaps.single.query, endsWith('구두'));
    });

    test('모자란 것이 없으면 권하지 않는다', () {
      expect(findGaps(closet, [today, talk]), isEmpty);
    });

    test('같은 옷은 한 번만, 최대 4가지', () {
      final gaps = findGaps(const [], [today, today, talk]);
      expect(gaps.map((g) => g.category), ['상의', '하의', '아우터', '신발']);
    });

    test('추운 날 겉옷이 얇으면 두꺼운 것을, 평년 기온이면 그렇다고 적는다', () {
      final thin = [
        for (final i in closet)
          if (i.category != '아우터' || i.warmth < 3) i,
      ];
      final gap = findGaps(thin, [day('출근', '단정', forecast: false)]).single;
      expect((gap.category, gap.warmth), ('아우터', 3));
      expect(gap.reason, allOf(contains('평년'), contains('얇아요')));
      expect(gap.query, endsWith('두꺼운 코트'));
      expect(gap.draft.owned, isFalse);
    });

    test('원피스가 상의와 하의를 대신한다. 운동하는 날은 빼고', () {
      final dress = [
        item('1', '원피스'),
        item('2', '아우터', look: '캐주얼'),
        item('3', '신발', look: '캐주얼'),
      ];
      expect(findGaps(dress, [today]), isEmpty);
      final gym = findGaps(dress, [day('헬스', '운동')]);
      expect(gym.map((g) => g.category), ['상의', '하의']);
    });

    test('격식 있는 날에는 셔츠와 재킷을 권하고, 코트 안의 얇은 셔츠는 그대로 둔다', () {
      final casual = [
        for (final c in const ['상의', '하의', '아우터', '신발'])
          item(c, c, warmth: 2, look: '캐주얼'),
      ];
      List<String> queries(double high, double low) => [
        for (final g in findGaps(casual, [
          day('면접', '포멀', high: high, low: low),
        ]))
          g.query,
      ];
      final mild = queries(18, 9), cold = queries(4, -4);
      expect(mild[0], endsWith('셔츠'));
      expect(mild[2], endsWith('얇은 재킷'));
      expect(cold[0], allOf(endsWith('셔츠'), isNot(contains('두꺼운'))));
      expect(cold[2], endsWith('두꺼운 코트'));

      final ready = [
        item('1', '상의', warmth: 1, look: '포멀'),
        item('2', '하의', warmth: 2, look: '포멀'),
        item('3', '아우터', look: '포멀'),
        item('4', '신발', warmth: 2, look: '포멀'),
      ];
      expect(findGaps(ready, [day('면접', '포멀', high: 4)]), isEmpty);
    });
  });

  group('도감에서 고르기', () {
    Item photo(
      String id,
      String category, {
      String? name,
      String hex = '#6A5E7A',
      int warmth = 3,
      String look = '단정',
    }) => item(
      'catalog-$id',
      category,
      name: name,
      hex: hex,
      warmth: warmth,
      look: look,
    ).copyWith(owned: false);

    test('사도 좋은 옷만, 종류를 번갈아, 코디가 많은 순으로 6벌까지', () {
      final all = suggestFromCatalog(catalogItems, closet, [today, talk]);
      expect(all, isNotEmpty);
      expect(all.length, lessThanOrEqualTo(6));
      final kinds = all.map((s) => s.item.category).toList();
      final first = kinds.toSet().length; // 첫 바퀴는 종류가 겹치지 않는다
      expect(kinds.take(first).toSet(), hasLength(first));
      for (final s in all) {
        expect(s.advice.verdict, Verdict.buy);
        expect(s.advice.similar, isEmpty);
        expect(s.item.owned, isFalse);
        // 화면을 눌렀을 때 보이는 의견과 같다
        final again = adviseOn(s.item, closet, [today, talk]);
        expect(again.reasons, s.advice.reasons);
        expect(again.outfitCount, s.advice.outfitCount);
      }
      final counts = [
        for (final s in all.take(first))
          if (s.item.category != '포인트') s.advice.outfitCount,
      ];
      expect(counts, [...counts]..sort((a, b) => b.compareTo(a)));
    });

    test('가진 옷 · 위시와 비슷하거나, 입을 날이 없으면 뺀다', () {
      final knit = photo('1', '상의', name: '플럼 니트');
      List<String> ids(
        List<Item> catalog, {
        List<Item> mine = const [],
        List<Item> wishes = const [],
      }) => [
        for (final s in suggestFromCatalog(
          catalog,
          [...closet, ...mine],
          [today, talk],
          wishes: wishes,
        ))
          s.item.id,
      ];
      expect(ids([knit]), ['catalog-1']);
      expect(ids([knit], mine: [knit.copyWith(id: 'm', owned: true)]), isEmpty);
      expect(ids([knit], wishes: [knit.copyWith(id: 'w')]), isEmpty);
      // 색이 조금 달라도 이름이 같은 말로 시작하는 같은 종류는 같은 옷으로 보인다
      final darker = knit.copyWith(id: 'w', hex: '#2A1030');
      expect(ids([knit], wishes: [darker]), isEmpty);
      // 도감 안에서 서로 비슷한 옷도 하나만
      expect(ids([knit, knit.copyWith(id: 'catalog-2')]), ['catalog-1']);
      expect(ids([photo('3', '상의', warmth: 1, look: '캐주얼')]), isEmpty);
      expect(ids([photo('4', '신발', warmth: 1)]), isEmpty);
    });

    test('이미 낸 의견을 다시 써도 결과가 같다', () {
      final known = <String, ShoppingAdvice>{};
      List<String> ids(List<Suggestion> all) => [
        for (final s in all) s.item.id,
      ];
      final first = suggestFromCatalog(catalogItems, closet, [
        today,
        talk,
      ], known: known);
      final wish = first.first.item.copyWith(id: 'w', owned: false);
      expect(known, isNotEmpty);
      expect(
        ids(
          suggestFromCatalog(
            catalogItems,
            closet,
            [today, talk],
            wishes: [wish],
            known: known,
          ),
        ),
        ids(
          suggestFromCatalog(
            catalogItems,
            closet,
            [today, talk],
            wishes: [wish],
          ),
        ),
      );
    });

    test('포인트는 코디 수가 많아도 맨 뒤에', () {
      final all = suggestFromCatalog(
        [
          photo('1', '포인트', name: '플럼 비니', look: '캐주얼'),
          photo('2', '상의', name: '플럼 니트'),
        ],
        closet,
        [today, talk],
      );
      expect(all.map((s) => s.item.category), ['상의', '포인트']);
      expect(
        all.last.advice.outfitCount,
        greaterThan(all.first.advice.outfitCount),
      );
      expect(suggestFromCatalog(catalogItems, const [], [today]), isEmpty);
      expect(suggestFromCatalog(catalogItems, closet, const []), isEmpty);
    });

    test('모자란 옷의 사진: 종류 · 두께 · 색이 맞는 것만, 없으면 추천 색의 도안', () {
      final thin = [
        for (final i in closet)
          if (i.category != '아우터' || i.warmth < 3) i,
      ];
      final work = day('출근', '단정');
      ClosetGap gapWith(List<Item> catalog) =>
          findGaps(thin, [work], catalog: catalog).single; // 두꺼운 코트
      final drawn = gapWith(const []);
      expect((drawn.photo, drawn.title), (null, '두꺼운 코트'));
      expect(drawn.query, '${drawn.color} ${drawn.title}');
      expect(drawn.draft.image, isEmpty);
      expect(drawn.draft.hex, drawn.hex);
      expect(drawn.headline, '${drawn.color} 코트가\n잘 맞아요');

      final near = photo(
        '1',
        '아우터',
        name: '실버 롱 코트',
        hex: '#9D9A92',
      ).copyWith(image: 'asset:x');
      for (final wrong in [
        near.copyWith(name: '실버 라이더 자켓'), // 다른 모양
        near.copyWith(warmth: 2), // 그날엔 춥다
        near.copyWith(look: '운동'),
        near.copyWith(category: '상의'),
        near.copyWith(name: '체리레드 코트', hex: '#EA294B'), // 두루 맞는 색이 아니다
        near.copyWith(name: '블랙 코트', hex: '#B6B7B6'), // 이름과 사진의 색이 다르다
        near.copyWith(name: '그레이 체크 코트'), // 무늬
      ]) {
        expect(gapWith([wrong]).photo, isNull, reason: wrong.name);
      }

      // 글 · 그림 · 담기는 옷이 모두 그 사진의 옷이다
      final gap = gapWith([near.copyWith(warmth: 2), near]);
      expect(gap.photo, near);
      expect((gap.color, gap.hex), ('실버', near.hex));
      expect(gap.headline, '실버 코트가\n잘 맞아요');
      expect(
        (gap.draft.name, gap.draft.hex, gap.draft.image),
        (near.name, near.hex, near.image),
      );
      expect((gap.draft.id, gap.draft.owned), ('', false));
      // 그 옷이 생기면 정말 모자라지 않다
      final bought = near.copyWith(id: 'n', owned: true);
      expect(findGaps([...thin, bought], [work]), isEmpty);
      expect(fillsGap(gap.draft, gap), isTrue);
      expect(fillsGap(drawn.draft, drawn), isTrue);
    });

    test('실제 도감: 글이 말하는 색과 사진의 색이 늘 같고, 색을 맞춰 볼 옷이 없으면 맞는다고 하지 않는다', () {
      const dark = {'네이비', '다크네이비', '블랙', '차콜', '브라운', '다크브라운'};
      for (final look in itemLooks) {
        for (final high in const [3.0, 14.0, 20.0, 30.0]) {
          for (final own in [
            closet.take(1).toList(),
            [closet.first, closet[8]],
          ]) {
            for (final g in findGaps(own, [day('일정', look, high: high)])) {
              expect(g.color, isNotEmpty);
              expect(g.headline, startsWith(g.color));
              expect(g.draft.name, startsWith(g.color));
              expect(g.draft.hex, g.hex);
              expect(fillsGap(g.draft, g), isTrue, reason: g.draft.name);
              if (g.look == '포멀') expect(dark, contains(g.color));
            }
          }
        }
      }
      final alone = findGaps([item('1', '신발')], [today]);
      final top = alone.firstWhere((g) => g.category == '상의');
      final bottom = alone.firstWhere((g) => g.category == '하의');
      expect(top.headline, isNot(contains('맞아요')));
      expect(bottom.headline, contains('잘 맞아요'));
    });
  });

  test('바람 · 눈이 다른 날은 두께가 같아도 따로 본다', () {
    final calm = day('잔잔한 날', '캐주얼', high: 13, low: 7);
    final windy = day('바람 부는 날', '캐주얼', high: 15, low: 9, date: 24, wind: 30);
    final rain = day('비 오는 날', '포멀', high: 5, low: 1, code: 61);
    final snow = day('눈 오는 날', '포멀', high: 5, low: 1, code: 71, date: 24);
    expect((calm.weather.isWindy, windy.weather.isWindy), (false, true));
    for (final (a, b) in [(calm, windy), (rain, snow)]) {
      for (final i in catalogItems) {
        // 함께 물어도 하루씩 물은 답을 모은 것과 같다
        expect(adviseOn(i, closet, [a, b]).usefulDays, [
          ...adviseOn(i, closet, [a]).usefulDays,
          ...adviseOn(i, closet, [b]).usefulDays,
        ], reason: i.name);
      }
    }
  });

  test('옷 100벌 · 위시 20벌 · 일정 15개도 금방 끝난다', () {
    const looks = ['캐주얼', '단정', '포멀', '운동'];
    List<Item> many(int n, String p) => [
      for (var i = 0; i < n; i++)
        item(
          '$p$i',
          itemCategories[i % 6],
          hex:
              '#${(i * 7919 * 97 % 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
          warmth: i ~/ 6 % 3 + 1,
          look: looks[i ~/ 3 % 4],
        ),
    ];
    final days = [
      for (var i = 0; i < 15; i++)
        day('일정 $i', looks[i % 4], high: i * 2, date: i + 1),
    ];
    final big = many(100, 'c'), wishes = many(20, 'w');
    final watch = Stopwatch()..start();
    adviseAll(wishes, big, days);
    findGaps(big, days);
    printOnFailure('${watch.elapsedMilliseconds}ms');
    expect(watch.elapsedMilliseconds, lessThan(1000));

    // 도감 150벌에서 고르기 (내 옷 50벌 · 2주) — 화면은 옷장이 바뀔 때 한 번만 부른다
    final mine = many(50, 'c'), catalog = many(150, 'p');
    suggestFromCatalog(catalog, mine, days); // 첫 실행은 준비 시간
    watch.reset();
    suggestFromCatalog(catalog, mine, days);
    printOnFailure('도감 ${watch.elapsedMilliseconds}ms');
    expect(watch.elapsedMilliseconds, lessThan(500));
  });
}
