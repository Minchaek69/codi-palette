// 영감의 추천 테스트 — 무작위가 아니라 날씨에 맞는 순서인지, 고정한 블록과 '새 옷 하나' 규칙을 지키는지 본다.
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/logic/inspire.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/recommend_blocks.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter_test/flutter_test.dart';
import 'small_closet.dart';

DayWeather sky(
  double high,
  double low, {
  int code = 0,
  double wind = 8,
  double? feelsHigh,
  double? feelsLow,
  bool forecast = true,
}) => DayWeather(
  date: DateTime(2026, 12, 23),
  code: code,
  high: high,
  low: low,
  wind: wind,
  feelsHigh: feelsHigh,
  feelsLow: feelsLow,
  isForecast: forecast,
);

final skies = {
  '더위 31°': sky(31, 24, feelsHigh: 34, feelsLow: 26),
  '따뜻 24°': sky(27, 19),
  '19°': sky(22, 14),
  '19° 바람': sky(23, 16, wind: 27),
  '14°': sky(17, 10),
  '8°': sky(11, 3),
  '8° 바람': sky(14, 7, wind: 32),
  '2°': sky(5, -3),
  '-6° 바람': sky(-2, -9, wind: 33, feelsHigh: -8, feelsLow: -16),
  '비 15°': sky(17, 12, code: 61),
  '눈': sky(1, -4, code: 73, feelsHigh: -3, feelsLow: -9),
};

/// 데모의 옷 14벌 · 사진이 있는 큰 옷장
final small = smallCloset.where((i) => i.owned).toList();
final big = [
  for (final i in catalogItems) i.copyWith(id: 'my-${i.id}', owned: true),
];
final wish = smallCloset.last;

/// 사진 옷장 53벌 — 플리스 · 털부츠 · 플랫슈즈 · 얇은 치마 · 데님 셔츠가 모두 있어 어긋나기 쉽다
const _photoRows = [
  ('베이지 항공점퍼 자켓', '아우터', 2, '캐주얼', '#AFA194'),
  ('카키 케이블 폴라니트', '상의', 3, '캐주얼', '#655D51'),
  ('차콜 핀턱 슬랙스', '하의', 2, '단정', '#353635'),
  ('브라운 메리제인 플랫슈즈', '신발', 2, '단정', '#3A2414'),
  ('크림 케이블 가디건', '상의', 3, '캐주얼', '#D2C7B8'),
  ('그레이지 골지 비니', '포인트', 3, '캐주얼', '#878178'),
  ('다크네이비 와이드 슬랙스', '하의', 2, '포멀', '#15181F'),
  ('블랙 폴라 니트', '상의', 2, '포멀', '#171717'),
  ('블랙 퍼프 원피스', '원피스', 1, '단정', '#292A2C'),
  ('블랙 라이더 자켓', '아우터', 2, '캐주얼', '#272F36'),
  ('라이트그레이 니트', '상의', 3, '캐주얼', '#B2ACAE'),
  ('크림 레트로 스니커즈', '신발', 2, '캐주얼', '#A4947F'),
  ('네이비 울 코트', '아우터', 3, '포멀', '#1A1D28'),
  ('차콜 가디건', '상의', 2, '단정', '#404142'),
  ('빈티지 블루 와이드 데님', '하의', 2, '캐주얼', '#598096'),
  ('차콜 스웨이드 부츠', '신발', 3, '단정', '#211D1C'),
  ('네이비 맨투맨', '상의', 2, '캐주얼', '#373548'),
  ('딥그린 숏 비니', '포인트', 3, '캐주얼', '#333837'),
  ('인디고 와이드 데님', '하의', 2, '캐주얼', '#1B2C41'),
  ('크림 후드 집업', '상의', 2, '캐주얼', '#D6D0C3'),
  ('스트라이프 끈 원피스', '원피스', 1, '캐주얼', '#82817E'),
  ('글렌체크 더블 자켓', '아우터', 2, '단정', '#5C5F64'),
  ('세이지 후드티', '상의', 2, '캐주얼', '#ACBEAF'),
  ('카멜 퍼 부츠', '신발', 3, '캐주얼', '#593C27'),
  ('인디고 데님 자켓', '아우터', 2, '캐주얼', '#283443'),
  ('연청 데님 셔츠', '상의', 2, '캐주얼', '#CBCAC4'),
  ('카키 카고 조거 팬츠', '하의', 2, '캐주얼', '#7F6B4C'),
  ('탄 브라운 샌들', '신발', 1, '캐주얼', '#5F3D24'),
  ('블루 스트라이프 반팔셔츠', '상의', 1, '캐주얼', '#AFB8CE'),
  ('차콜 볼캡', '포인트', 2, '캐주얼', '#483F46'),
  ('네이비 트랙 팬츠', '하의', 2, '운동', '#454C62'),
  ('화이트 옥스포드 셔츠', '상의', 2, '포멀', '#D9D8D5'),
  ('블랙 멜빵 원피스', '원피스', 2, '캐주얼', '#403F45'),
  ('카키베이지 트렌치코트', '아우터', 2, '단정', '#756C60'),
  ('그레이 래글런 티셔츠', '상의', 1, '운동', '#A6A8AB'),
  ('블랙 통굽 스니커즈', '신발', 2, '캐주얼', '#292928'),
  ('블랙 후드 숏패딩', '아우터', 3, '캐주얼', '#2C2727'),
  ('라이트그레이 티셔츠', '상의', 1, '캐주얼', '#C2C4C5'),
  ('컷오프 데님 반바지', '하의', 1, '캐주얼', '#6E7885'),
  ('블랙 청키 러닝화', '신발', 2, '운동', '#464743'),
  ('크림 루즈핏 티셔츠', '상의', 1, '캐주얼', '#E0D8CA'),
  ('블랙 레더 뉴스보이캡', '포인트', 2, '단정', '#2B292B'),
  ('블랙 스웨트 버뮤다 반바지', '하의', 1, '운동', '#161617'),
  ('네이비 줄무늬 티셔츠', '상의', 1, '캐주얼', '#9DA3AE'),
  ('하늘색 바람막이 자켓', '아우터', 1, '운동', '#AFBED5'),
  ('초코 브라운 티셔츠', '상의', 1, '캐주얼', '#442F30'),
  ('블랙 옥스퍼드 구두', '신발', 2, '포멀', '#242627'),
  ('화이트 플리스 자켓', '아우터', 3, '캐주얼', '#D3D2D0'),
  ('라이트그레이 크롭 가디건', '상의', 2, '캐주얼', '#BEC0C0'),
  ('워싱 그레이 데님 롱치마', '하의', 2, '캐주얼', '#73787E'),
  ('블랙 레더 장갑', '포인트', 3, '단정', '#2C2D2F'),
  ('블랙 미니 치마', '하의', 2, '단정', '#2B2C33'),
  ('그레이지 플리츠 치마', '하의', 2, '단정', '#847C73'),
];
final photo = [
  for (final (n, (name, category, warmth, look, hex)) in _photoRows.indexed)
    Item(
      id: 'p$n',
      name: name,
      category: category,
      warmth: warmth,
      look: look,
      hex: hex,
    ),
];

List<BlockIdea> ideas(
  List<Item> items,
  DayWeather w, {
  String look = '캐주얼',
  Blocks current = const {},
  Set<BlockSlot> locked = const {},
  Set<String> liked = const {},
  Set<String> worn = const {},
  int count = 12,
}) => recommendBlocks(
  options: blockOptions(items),
  current: current,
  locked: locked,
  weather: w,
  look: look,
  liked: liked,
  recentlyWorn: worn,
  count: count,
);

Item named(List<Item> items, String name) =>
    items.firstWhere((i) => i.name == name);
List<String> names(BlockIdea i) => [for (final x in outfitOf(i.blocks)) x.name];
String said(BlockIdea i) => [...i.reasons, ...i.cautions].join('/');

void main() {
  /// 날씨 × 분위기마다 한 번씩
  void everyDay(void Function(DayWeather w, String look, String why) check) {
    for (final look in itemLooks) {
      skies.forEach((name, w) => check(w, look, '$name $look'));
    }
  }

  group('날씨에 맞는 추천', () {
    for (final (title, closet) in [('작은 옷장', small), ('큰 옷장', big)]) {
      test('$title: 겉옷은 필요한 날에만, 필요한 날에는 꼭', () {
        everyDay((w, look, why) {
          final all = ideas(closet, w, look: look);
          expect(all, isNotEmpty, reason: why);
          final need = targetFor(w, look).outer;
          for (final i in all) {
            final outer = i.blocks[BlockSlot.outer];
            final reason = '$why ${names(i)}';
            if (need == 0) {
              expect(outer, isNull, reason: reason);
            } else if (outer == null) {
              // 알맞은 겉옷이 옷장에 정말 없을 때만 비운다 (운동복으로 입을 만한 것이 없는 작은 옷장)
              expect((title, look), ('작은 옷장', '운동'), reason: reason);
              expect(need, lessThan(3), reason: reason);
              expect(said(i), contains('겉옷을 챙기세요'), reason: reason);
            } else if (need == 3) {
              expect(outer.warmth, 3, reason: reason);
            }
          }
        });
      });

      test('$title: 첫 추천은 오늘 탭의 첫 추천과 같다', () {
        everyDay((w, look, why) {
          for (final liked in [
            const <String>{},
            {closet[2].id, closet[5].id},
          ]) {
            final today = recommendOutfits(
              OutfitRequest(
                closet: closet,
                weather: w,
                look: look,
                liked: liked,
                recentlyWorn: {closet.first.id},
              ),
            ).first;
            final first = ideas(
              closet,
              w,
              look: look,
              liked: liked,
              worn: {closet.first.id},
            ).first;
            expect(names(first), [
              for (final i in today.items)
                if (i.category != '포인트') i.name,
            ], reason: why);
          }
        });
      });

      test('$title: 같은 조건이면 순서까지 같고, 같은 조합은 없다', () {
        everyDay((w, look, why) {
          final a = ideas(closet, w, look: look);
          final b = ideas(closet.reversed.toList(), w, look: look);
          final keys = [for (final i in a) ideaKey(i.blocks)];
          expect([for (final i in b) ideaKey(i.blocks)], keys, reason: why);
          expect(keys.toSet().length, keys.length, reason: why);
          expect(a.first.score, greaterThanOrEqualTo(a.last.score));
        });
      });
    }

    test('큰 옷장: 두께 · 바람 · 신발이 모두 날씨에 맞는다', () {
      everyDay((w, look, why) {
        for (final i in ideas(big, w, look: look)) {
          final worn = outfitOf(i.blocks);
          final reason = '$why ${names(i)}';
          final t = targetFor(w, look);
          // 이 옷장에는 포멀한 얇은 겉옷 · 운동하는 날의 두꺼운 바지 등이 없어 두 분위기는 넉넉히 본다
          if (look == '캐주얼' || look == '단정') {
            for (final x in worn) {
              // 영하의 보통 바지는 내복을 받쳐 입으면 된다
              final layered = x.category == '하의' && w.feels < 0;
              expect(
                warmthGap(x, t),
                layered ? inInclusiveRange(-1, 0) : 0,
                reason: '$reason ${x.name}',
              );
            }
          }
          if (w.isWindy && w.feels < 23) {
            expect(
              letsWindIn(i.blocks[BlockSlot.outer]!),
              isFalse,
              reason: reason,
            );
          }
          final shoes = i.blocks[BlockSlot.shoes]!.name;
          if (w.feels < 18 || w.isWet) {
            expect(shoes, isNot(contains('샌들')), reason: reason);
            expect(shoes, isNot(contains('뮬')), reason: reason);
          }
          if (w.isWet) {
            expect(shoes, isNot(contains('에스파드리유')), reason: reason);
          }
          if (w.feels < 13) {
            for (final x in worn) {
              expect(x.name, isNot(contains('반바지')), reason: reason);
            }
          }
        }
      });
    });

    test('큰 옷장: 상의 · 겉옷이 돌아가며 나온다', () {
      for (final w in skies.values) {
        final all = ideas(big, w);
        expect(all.length, 12);
        final tops = [for (final i in all) i.blocks[BlockSlot.top]!.id];
        expect(tops.toSet().length, greaterThanOrEqualTo(6));
        for (final (n, t) in tops.indexed.skip(1)) {
          expect(t, isNot(tops[n - 1])); // 연달아 같은 상의는 없다
        }
      }
      final coats = {
        for (final i in ideas(big, skies['2°']!)) i.blocks[BlockSlot.outer]!.id,
      };
      expect(coats.length, greaterThanOrEqualTo(3));
    });

    test('이유는 날씨를 사실대로 말한다', () {
      final windy = ideas(big, skies['19° 바람']!).first;
      expect(names(windy).first, '블루 후드 바람막이');
      expect(windy.reasons.first, '바람이 조금 세요(최대 8m/s) — 바람을 막는 바람막이를 골랐어요');
      final hot = ideas(big, skies['더위 31°']!).first;
      expect(hot.reasons, contains('더운 날이라 겉옷은 뺐어요'));
      final cold = ideas(big, skies['-6° 바람']!).first;
      expect(cold.reasons, contains('낮 체감 -8° — 두꺼운 롱패딩에 니트'));
      for (final name in ['더위 31°', '19°', '8°', '2°', '비 15°']) {
        for (final i in ideas(big, skies[name]!)) {
          expect(said(i), isNot(contains('바람이')), reason: name);
        }
      }
      // 예보가 없는 날: 평년 기온이라고 밝히고 바람 말은 없다
      final far = ideas(big, DayWeather.typical(DateTime(2027, 1, 20))).first;
      expect(said(far), contains('서울 평년 기온'));
      expect(said(far), isNot(contains('바람이')));
    });
  });

  group('고정', () {
    Blocks start(List<Item> items) => placeBlocks(blockOptions(items), {});

    test('고정한 블록은 어떤 날씨에도 그대로', () {
      for (final items in [
        small,
        big,
        [...small, wish, ...catalogItems],
      ]) {
        final current = start(items);
        everyDay((w, look, why) {
          for (final s in BlockSlot.values) {
            for (final i in ideas(
              items,
              w,
              look: look,
              current: current,
              locked: {s},
            )) {
              expect(i.blocks[s], same(current[s]), reason: '$why $s');
            }
          }
          final three = {BlockSlot.outer, BlockSlot.top, BlockSlot.bottom};
          final all = ideas(
            items,
            w,
            look: look,
            current: current,
            locked: three,
          );
          expect(all, isNotEmpty, reason: why);
          for (final i in all) {
            expect(three.every((s) => i.blocks[s] == current[s]), isTrue);
          }
        });
      }
    });

    test('날씨에 안 맞는 옷을 고정하면 그대로 두고 알린다', () {
      final coat = named(small, '블랙 롱코트'), knit = named(small, '버터 니트');
      final hot = ideas(
        small,
        skies['더위 31°']!,
        current: {BlockSlot.outer: coat, BlockSlot.top: knit},
        locked: {BlockSlot.outer, BlockSlot.top},
      );
      for (final i in hot) {
        expect(i.blocks[BlockSlot.outer], coat);
        expect(i.cautions.join(), contains('블랙 롱코트는 더울 수 있어요'));
        expect(i.cautions.join(), contains('버터 니트는'));
      }
      expect(headline(hot.first, skies['더위 31°']!), '낮 체감 34° — 롱코트는 두고 나가세요');
    });

    test("'겉옷 없음'을 고정하면 추운 날에도 비워 두고 알린다", () {
      for (final items in [
        small,
        [...small, ...catalogItems],
      ]) {
        for (final i in ideas(
          items,
          skies['2°']!,
          current: {BlockSlot.outer: null},
          locked: {BlockSlot.outer},
        )) {
          expect(i.blocks[BlockSlot.outer], isNull);
          expect(i.cautions, contains('겉옷 없이는 추운 기온이에요'));
          expect(headline(i, skies['2°']!), endsWith('겉옷이 꼭 필요해요'));
        }
      }
    });

    test('아래옷을 고정하면 원피스는 나오지 않고, 원피스를 고정하면 아래옷을 덮는다', () {
      final pants = named(big, '다크브라운 슬랙스');
      final dress = named(big, '블루 베스트 원피스');
      for (final w in skies.values) {
        for (final i in ideas(
          big,
          w,
          look: '단정',
          current: {BlockSlot.bottom: pants},
          locked: {BlockSlot.bottom},
        )) {
          expect(isDress(i.blocks[BlockSlot.top]), isFalse);
        }
        for (final locked in [
          {BlockSlot.top},
          {BlockSlot.top, BlockSlot.bottom},
        ]) {
          final all = ideas(
            big,
            w,
            look: '단정',
            current: {BlockSlot.top: dress, BlockSlot.bottom: pants},
            locked: locked,
          );
          expect(all, isNotEmpty);
          for (final i in all) {
            expect(i.blocks[BlockSlot.top], dress);
            expect(i.blocks[BlockSlot.bottom], pants); // 가려져 있을 뿐이다
            expect(names(i), isNot(contains(pants.name)));
          }
        }
      }
    });
  });

  group('새 옷은 하나만', () {
    final mixed = [...small, wish, ...catalogItems];

    test('내 옷에 날씨에 맞는 새 옷을 딱 하나 끼운다', () {
      everyDay((w, look, why) {
        final all = ideas(mixed, w, look: look);
        expect(all, isNotEmpty, reason: why);
        for (final i in all) {
          final worn = outfitOf(i.blocks);
          final fresh = worn.where((x) => !x.owned).toList();
          expect(fresh.length, 1, reason: '$why ${names(i)}');
          expect(
            warmthGap(fresh.single, targetFor(w, look)).abs(),
            lessThan(2),
          );
          expect(said(i), contains('새 옷은 ${fresh.single.name} 하나예요'));
        }
        // 새 옷도 돌아가며 나온다
        final news = {
          for (final i in all)
            outfitOf(i.blocks).firstWhere((x) => !x.owned).id,
        };
        expect(news.length, greaterThanOrEqualTo(all.length ~/ 4), reason: why);
      });
    });

    test('고정한 옷이 새 옷이면 나머지는 모두 내 옷', () {
      final jacket = named(catalogItems, '네이비 봄버 자켓');
      final all = ideas(
        mixed,
        skies['8° 바람']!,
        current: {BlockSlot.outer: jacket},
        locked: {BlockSlot.outer},
      );
      expect(all, isNotEmpty);
      for (final i in all) {
        expect(outfitOf(i.blocks).where((x) => !x.owned), [jacket]);
      }
    });

    test('후보가 오늘 날씨와 너무 다르면 끼우지 않는다', () {
      final some = [...small, wish]; // 두꺼운 버건디 니트
      for (final i in ideas(some, skies['더위 31°']!)) {
        expect(names(i), isNot(contains(wish.name)));
      }
      final cold = ideas(some, skies['2°']!);
      expect(cold.every((i) => names(i).contains(wish.name)), isTrue);
    });

    test('내 옷이 없는 자리는 새 옷으로 채운다', () {
      final some = [
        for (final i in small)
          if (i.category != '신발' && i.category != '아우터') i,
        ...catalogItems,
      ];
      for (final i in ideas(some, skies['2°']!)) {
        expect(
          [for (final x in outfitOf(i.blocks)) x.owned],
          [false, true, true, false],
        );
      }
      // 겉옷이 필요 없는 날엔 신발만 새 옷이다
      for (final i in ideas(some, skies['19°']!)) {
        expect(i.blocks[BlockSlot.outer], isNull);
        expect(i.blocks[BlockSlot.shoes]!.owned, isFalse);
        expect(i.blocks[BlockSlot.top]!.owned, isTrue);
      }
    });

    test('내 옷이 원피스뿐이면 아래옷을 억지로 채우지 않는다', () {
      final dress = named(big, '블루 베스트 원피스');
      final all = ideas([dress, ...catalogItems], skies['19°']!, look: '단정');
      expect(all, isNotEmpty);
      for (final i in all) {
        expect(outfitOf(i.blocks).any((x) => x.owned), isTrue);
        expect(outfitOf(i.blocks).any((x) => !x.owned), isTrue);
      }
    });

    test('옷장이 비었으면 도감만으로 추천한다', () {
      everyDay((w, look, why) {
        final all = ideas(catalogItems, w, look: look);
        expect(all, isNotEmpty, reason: why);
        for (final i in all) {
          expect(i.blocks[BlockSlot.top], isNotNull);
          expect(i.blocks[BlockSlot.shoes], isNotNull);
          expect(outfitOf(i.blocks).every((x) => !x.owned), isTrue);
          expect(said(i), isNot(contains('나머지는 내 옷')));
        }
      });
    });
  });

  group('사진 옷장', () {
    // 체감 온도까지 있는 진짜 예보 모양
    final freezing = sky(-6, -14, wind: 16, feelsHigh: -12.6, feelsLow: -18.7);
    final storm = sky(-4, -11, wind: 36, feelsHigh: -11, feelsLow: -18);
    final snow = sky(1, -4, code: 73, feelsHigh: -3, feelsLow: -8.5);
    final cool = sky(17, 9, feelsHigh: 15.5, feelsLow: 7.5);
    final mild = sky(21, 8, feelsHigh: 19, feelsLow: 7);
    final breezy = sky(22, 15, wind: 30, feelsHigh: 20, feelsLow: 12.5);
    final drizzle = sky(15, 11, code: 53, feelsHigh: 14, feelsLow: 10);
    final chilly = sky(11, 3, feelsHigh: 9, feelsLow: 0.5);
    String outerOf(BlockIdea i) => i.blocks[BlockSlot.outer]?.name ?? '';
    String shoesOf(BlockIdea i) => i.blocks[BlockSlot.shoes]!.name;

    test('매서운 날 · 눈 오는 날에는 플리스나 가디건을 겉옷으로 권하지 않는다', () {
      for (final w in [freezing, storm, snow]) {
        for (final look in itemLooks) {
          for (final i in ideas(photo, w, look: look)) {
            final outer = i.blocks[BlockSlot.outer]!;
            expect(outer.warmth, 3, reason: '$look ${names(i)}');
            expect(letsWindIn(outer), isFalse, reason: '$look ${names(i)}');
          }
        }
      }
      // 플리스뿐이면 입되, 모자란다고 말한다
      final only = [
        for (final i in photo)
          if (i.category != '아우터' || i.name.contains('플리스')) i,
      ];
      final o = ideas(only, freezing).first;
      expect(outerOf(o), '화이트 플리스 자켓');
      expect(o.cautions, contains('플리스 자켓만으로는 추울 수 있어요. 안에 든든히 입으세요'));
      expect(o.reasons.join(), isNot(contains('두꺼운')));
      expect(o.reasons.join(), isNot(contains('보온')));
    });

    test('털부츠는 추운 날에만, 젖는 날에는 빼고', () {
      for (final w in [cool, mild, breezy, drizzle, chilly, snow]) {
        for (final look in itemLooks) {
          for (final i in ideas(photo, w, look: look)) {
            expect(shoesOf(i), isNot('카멜 퍼 부츠'), reason: '$look ${w.feels}');
          }
        }
      }
      expect(ideas(photo, freezing).map(shoesOf), contains('카멜 퍼 부츠'));
      // 이름에 '퍼'가 있어도 털신이 아니면 그대로 권한다
      const loafer = Item(
        id: 'l',
        name: '블랙 로퍼',
        category: '신발',
        warmth: 3,
        look: '단정',
      );
      expect(warmthGap(loafer, warmthTargetFor(cool)), 0);
      expect(warmthGap(named(photo, '카멜 퍼 부츠'), warmthTargetFor(cool)), 1);
    });

    test('얇은 겉옷이면 되는 날: 재킷 · 트렌치도 돌아가며 나오고 덥다고 하지 않는다', () {
      for (final w in [breezy, mild]) {
        final all = ideas(photo, w);
        expect(all.map(outerOf).toSet().length, greaterThanOrEqualTo(4));
        final neat = ideas(photo, w, look: '단정');
        expect(neat.first.score, greaterThan(0));
        expect(outerOf(neat.first), '카키베이지 트렌치코트');
        for (final i in [...all, ...neat]) {
          expect(said(i), isNot(contains('두꺼운 편')));
        }
        // 갖춰 입는 날에는 새 옷이라도 후드 바람막이 · 조끼를 권하지 않는다
        for (final i in ideas([...photo, ...catalogItems], w, look: '단정')) {
          expect(outerOf(i), isNot(matches('바람막이|조끼|후드')));
        }
      }
    });

    test('영하에도 새 옷이 여러 종류로 나온다', () {
      for (final look in ['캐주얼', '단정']) {
        for (final w in [freezing, storm, snow]) {
          final all = ideas([...photo, ...catalogItems], w, look: look);
          final fresh = {
            for (final i in all)
              outfitOf(i.blocks).singleWhere((x) => !x.owned),
          };
          expect(fresh.length, greaterThanOrEqualTo(5), reason: look);
          expect(
            fresh.map((i) => i.category).toSet().length,
            greaterThanOrEqualTo(3),
            reason: look,
          );
        }
      }
    });

    test('추운 날 얇은 치마 · 플랫슈즈는 바지와 다른 신발이 있으면 권하지 않는다', () {
      for (final w in [freezing, storm, snow]) {
        for (final look in itemLooks) {
          for (final i in ideas(photo, w, look: look)) {
            for (final name in names(i)) {
              expect(name, isNot(matches('플리츠|미니|플랫')), reason: look);
            }
          }
        }
      }
      final skirt = named(photo, '그레이지 플리츠 치마');
      final kept = ideas(
        photo,
        freezing,
        look: '단정',
        current: {BlockSlot.bottom: skirt},
        locked: {BlockSlot.bottom},
      ).first;
      expect(
        kept.cautions,
        contains('그레이지 플리츠 치마는 다리가 추울 수 있어요. 기모 스타킹을 신으면 좋아요'),
      );
      expect(kept.cautions.join(), isNot(contains('치마는 얇으니')));
      // 플랫슈즈뿐인 눈 오는 날에는 사실대로
      final flats = [
        for (final i in photo)
          if (i.category != '신발' || i.name.contains('플랫')) i,
      ];
      expect(
        ideas(flats, snow, look: '단정').first.cautions,
        contains('눈 소식이 있어요. 브라운 메리제인 플랫슈즈는 미끄러울 수 있어요'),
      );
    });

    test('운동하는 날: 운동화만 신고, 쌀쌀하면 긴바지에 바람막이', () {
      for (final w in [...skies.values, freezing, cool, chilly]) {
        for (final i in ideas(photo, w, look: '운동')) {
          expect(shoesOf(i), matches('러닝화|스니커즈'), reason: '${names(i)}');
        }
      }
      for (final w in [cool, chilly]) {
        final o = ideas(photo, w, look: '운동').first;
        expect(names(o), [
          '하늘색 바람막이 자켓',
          '그레이 래글런 티셔츠',
          '네이비 트랙 팬츠',
          '블랙 청키 러닝화',
        ]);
        expect(o.cautions, isEmpty);
      }
      for (final w in [chilly, freezing]) {
        for (final i in ideas(photo, w, look: '운동')) {
          expect(names(i).join(), isNot(contains('반바지')));
        }
      }
      // 작은 옷장: 17°에 패딩, 36°에 맨투맨을 먼저 권하지 않는다
      final jog = ideas(small, cool, look: '운동').first;
      expect(jog.blocks[BlockSlot.outer], isNull);
      expect(names(jog), contains('멜란지 맨투맨'));
      expect(jog.cautions, contains('쌀쌀할 수 있으니 얇은 겉옷을 챙기세요'));
      final heat = sky(33, 25, feelsHigh: 36, feelsLow: 28);
      expect(
        ideas(small, heat, look: '운동').first.blocks[BlockSlot.top]!.warmth,
        1,
      );
    });

    test('긴팔 한 겹이 좋은 날: 보통 두께의 긴팔이 먼저고 덥다고 하지 않는다', () {
      final w = sky(22, 14, feelsHigh: 21, feelsLow: 13);
      expect(dressAdvice(w), '긴팔 한 겹이 딱 좋은 기온이에요.');
      for (final look in ['캐주얼', '단정', '포멀']) {
        final all = ideas(photo, w, look: look);
        expect(all.first.blocks[BlockSlot.top]!.warmth, 2, reason: look);
        expect(all.first.score, greaterThan(0), reason: look);
        for (final i in all) {
          expect(said(i), isNot(contains('더울 수')), reason: '$look ${names(i)}');
          expect(shoesOf(i), isNot(contains('샌들')));
        }
      }
    });

    test('데님 셋을 겹쳐 권하지 않는다', () {
      for (final w in [cool, mild, breezy, chilly]) {
        for (final i in ideas(photo, w)) {
          final denim = names(i).where((n) => n.contains('데님'));
          expect(denim.length, lessThan(3), reason: '${names(i)}');
          expect(
            i.blocks[BlockSlot.top]!.name.contains('데님') && denim.length > 1,
            isFalse,
            reason: '${names(i)}',
          );
        }
      }
    });

    test('잔잔한 11°는 재킷, 5°는 패딩', () {
      expect(ideas(photo, chilly).first.blocks[BlockSlot.outer]!.warmth, 2);
      final cold = sky(5, -3, feelsHigh: 2, feelsLow: -6.5);
      expect(outerOf(ideas(photo, cold).first), '블랙 후드 숏패딩');
    });

    test('확률 낮은 이슬비는 비라고 하지 않고, 높으면 이슬비라고 한다', () {
      DayWeather day(int rain) => DayWeather(
        date: DateTime(2027, 1, 4),
        code: 51,
        high: 7.7,
        low: -5.1,
        rainChance: rain,
        feelsHigh: 3,
        feelsLow: -7,
      );
      final dry = ideas(photo, day(9)).first;
      expect('${said(dry)}${headline(dry, day(9))}', isNot(contains('비 ')));
      expect(said(dry), isNot(contains('젖어도')));
      final wet = ideas(photo, day(70)).first;
      expect(headline(wet, day(70)), startsWith('낮 체감 3° · 이슬비 — '));
      expect(wet.cautions, contains('이슬비 소식이 있어요. 우산을 챙기세요'));
    });

    test('고정한 반바지는 다리가 춥다고 한 번만 말한다', () {
      final shorts = named(photo, '컷오프 데님 반바지');
      final o = ideas(
        photo,
        freezing,
        current: {BlockSlot.bottom: shorts},
        locked: {BlockSlot.bottom},
      ).first;
      expect(o.cautions.where((c) => c.contains(shorts.name)), [
        '컷오프 데님 반바지는 이 기온엔 다리가 추울 수 있어요',
      ]);
    });
  });

  test('없는 종류는 비워 두고, 몸통이 없으면 빈 목록', () {
    final tops = small.where((i) => i.category == '상의').toList();
    final i = ideas(tops, skies['2°']!).first;
    expect(i.blocks[BlockSlot.top], isNotNull);
    expect(
      [
        BlockSlot.outer,
        BlockSlot.bottom,
        BlockSlot.shoes,
      ].map((s) => i.blocks[s]),
      everyElement(isNull),
    );
    expect(ideas(const [], skies['2°']!), isEmpty);
    expect(ideas([named(small, '블랙 로퍼')], skies['2°']!), isEmpty);
    expect(ideas(small, skies['2°']!, count: 0), isEmpty);
    expect(ideas(small, skies['2°']!, count: 1), hasLength(1));
  });

  test("'다른 추천': 순위대로 내려가고, 다 보면 처음부터", () {
    final all = ideas(small, skies['2°']!, count: 5);
    expect(all, hasLength(5));
    final keys = [for (final i in all) ideaKey(i.blocks)];
    final seen = <String>{};
    var now = placeBlocks(blockOptions(small), {});
    final shown = <String>[];
    for (var n = 0; n < 12; n++) {
      final next = nextIdea(all, now, seen)!;
      expect(ideaKey(next), isNot(ideaKey(now)));
      shown.add(ideaKey(now = next));
    }
    expect(shown, [...keys, ...keys, ...keys.take(2)]);

    // 이미 1등이 놓여 있으면 2등부터
    expect(ideaKey(nextIdea(all, all.first.blocks, {})!), keys[1]);
    // 하나뿐이면 그것을, 없으면 null
    expect(
      nextIdea(all.take(1).toList(), all.first.blocks, {}),
      all.first.blocks,
    );
    expect(nextIdea(const [], now, {}), isNull);
  });

  test('한 줄 제목', () {
    String line(String name, [List<Item>? items]) =>
        headline(ideas(items ?? big, skies[name]!).first, skies[name]!);
    expect(line('더위 31°'), '낮 체감 34° — 겉옷 없이 가볍게');
    expect(line('19°'), startsWith('낮 22° — 겉옷 없이 '));
    expect(line('-6° 바람'), '낮 체감 -8° · 바람 9m/s — 롱패딩에 니트');
    expect(line('비 15°'), '낮 17° · 비 — 바람막이에 니트');
    expect(line('2°', small), '낮 5° — 숏패딩에 니트');
    final far = DayWeather.typical(DateTime(2027, 1, 20));
    expect(headline(ideas(small, far).first, far), '평년 낮 3° — 숏패딩에 니트');
    final gust = DayWeather(
      date: DateTime(2026),
      code: 0,
      high: 11,
      low: 3,
      wind: 12,
      gusts: 54,
    );
    expect(headline(ideas(big, gust).first, gust), contains('돌풍 15m/s'));
  });

  test('도감 190벌 + 내 옷 60벌도 0.06초 안에', () {
    final items = [
      for (var n = 0; n < 60; n++) big[n * 2 % big.length].copyWith(id: 'm$n'),
      for (var n = 0; n < 190; n++)
        catalogItems[n % catalogItems.length].copyWith(id: 'c$n'),
    ];
    ideas(items, skies['8°']!); // 첫 실행은 준비 시간
    for (final MapEntry(key: name, value: w) in skies.entries) {
      final watch = Stopwatch()..start();
      expect(ideas(items, w), isNotEmpty);
      expect(watch.elapsedMilliseconds, lessThan(60), reason: name);
    }
  });
}
