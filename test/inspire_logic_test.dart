// 영감 의견(remarksOn)과 세 화면의 판단이 서로 어긋나지 않는지 — 화면 없이 계산만 본다.
import 'dart:math';

import 'package:codi_palette/logic/inspire.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/recommend_blocks.dart';
import 'package:codi_palette/logic/shopping.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter_test/flutter_test.dart';

DayWeather sky(double high, double low, {int code = 0}) =>
    DayWeather(date: DateTime(2026, 12, 23), code: code, high: high, low: low);

Item item(
  String name,
  String category, {
  int warmth = 2,
  String look = '단정',
  String hex = '#888888',
  bool owned = true,
}) => Item(
  id: name,
  name: name,
  category: category,
  warmth: warmth,
  look: look,
  hex: hex,
  owned: owned,
);

List<String> says(List<Item> items, DayWeather w, {String? usual}) => [
  for (final r in remarksOn(items, w, usualLook: usual)) r.text,
];

void main() {
  test('원피스 두께를 오늘 추천과 똑같이 본다', () {
    final shoes = item('로퍼', '신발');
    final knit = [item('니트 원피스', '원피스'), shoes];
    final thin = [item('플라워 원피스', '원피스', warmth: 1), shoes];
    final w = sky(22, 14);
    expect(says(knit, w), contains('오늘 기온에 맞는 두께예요'));
    expect(says(thin, w), contains('오늘 기온에 맞는 두께예요')); // 한 겹이 딱 좋은 날
    expect(says(thin, sky(17, 10)), contains('오늘 기온에는 얇아요: 플라워 원피스'));
  });

  test('평소 분위기는 그 분위기의 옷이 하나라도 있을 때만 이어진다고 한다', () {
    final casual = [
      item('후드티', '상의', look: '캐주얼'),
      item('데님', '하의', look: '캐주얼'),
    ];
    final w = sky(12, 4);
    for (final usual in ['단정', '운동']) {
      expect(
        says(casual, w, usual: usual),
        contains('평소 자주 고른 $usual 분위기와는 조금 달라요'),
      );
    }
    expect(
      says([...casual, item('로퍼', '신발')], w, usual: '단정'),
      contains('평소 자주 고른 단정 분위기와 이어져요'),
    );
  });

  test('한겨울 샌들 · 한여름 털부츠는 신발도 짚어 준다', () {
    List<Item> on(int body, int shoes) => [
      item('윗옷', '상의', warmth: body),
      item('아래옷', '하의', warmth: body),
      item('신발', '신발', warmth: shoes),
    ];
    expect(says(on(3, 1), sky(-4, -11)), contains('오늘 기온에는 얇아요: 신발'));
    expect(says(on(1, 3), sky(33, 25)), contains('오늘 기온에는 더울 수 있어요: 신발'));
    expect(says(on(1, 2), sky(33, 25)), contains('오늘 기온에 맞는 두께예요'));
  });

  group('없는 옷도 추천', () {
    Item fresh(String name, String category, {int warmth = 2}) =>
        item(name, category, warmth: warmth, owned: false);
    final mine = [
      item('코트', '아우터', warmth: 3),
      item('니트', '상의', warmth: 3),
      item('셔츠', '상의', warmth: 1),
      item('슬랙스', '하의'),
      item('로퍼', '신발'),
    ];
    final others = [
      for (final c in ['아우터', '상의', '하의', '원피스', '신발'])
        for (var n = 0; n < 4; n++) fresh('새 $c $n', c, warmth: 1 + n % 3),
    ];

    test('무작위 옷장 200개: 새 옷은 한 벌, 또는 내 옷이 없는 자리에만', () {
      final rnd = Random(3);
      for (var n = 0; n < 200; n++) {
        final closet = [
          for (final i in mine)
            if (rnd.nextBool()) i,
          if (rnd.nextInt(4) == 0) item('내 원피스', '원피스'),
        ];
        if (closet.isEmpty) continue;
        final options = blockOptions([...closet, ...others]);
        final bare = [
          for (final s in BlockSlot.values)
            if (!options[s]!.any((i) => i?.owned ?? false)) s,
        ];
        final low = rnd.nextInt(40) - 12.0;
        final ideas = recommendBlocks(
          options: options,
          current: const {},
          locked: const {},
          weather: sky(low + 8, low),
          look: '단정',
        );
        expect(ideas, isNotEmpty, reason: '$n');
        for (final i in ideas) {
          final fresh = outfitOf(i.blocks).where((i) => !i.owned).length;
          expect(fresh, lessThanOrEqualTo(max(1, bare.length)), reason: '$n');
        }
      }
    });

    test('이미 위시로 담은 도감 옷은 두 번 나오지 않는다', () {
      const dream = Item(
        id: 'catalog-a',
        name: '카키 블루종',
        category: '아우터',
        image: 'asset:a',
        owned: false,
      );
      List<Item> pool(IdeaSource s, List<Item> wishes) =>
          ideaItems(s, closet: mine, wishes: wishes, catalog: const [dream]);
      expect(pool(IdeaSource.mine, [others.first]), mine);
      expect(pool(IdeaSource.wishes, [others.first]), hasLength(6));
      expect(pool(IdeaSource.catalog, const []), contains(dream));
      final saved = dream.copyWith(id: '9');
      expect(pool(IdeaSource.catalog, [saved]), isNot(contains(dream)));
      expect(pool(IdeaSource.catalog, [saved]), contains(saved));
    });

    test('평소 스타일은 가진 옷만 센다', () {
      final day = DateTime(2026, 12, 20);
      final p = recentStyle(
        [
          Plan(id: '1', title: '', date: day, outfit: const ['로퍼', '새것']),
        ],
        [item('로퍼', '신발'), item('새것', '신발', look: '운동', owned: false)],
        day,
      );
      expect(p.counts.keys, ['로퍼']);
    });
  });

  group('블록에 놓기', () {
    final shirt = item('셔츠', '상의'), knit = item('니트', '상의');
    final dress = item('원피스', '원피스'), coat = item('코트', '아우터');
    final denim = item('데님', '하의'), slacks = item('슬랙스', '하의');
    final options = blockOptions([shirt, knit, dress, coat, denim, slacks]);
    final ideas = <Blocks>[
      {BlockSlot.outer: null, BlockSlot.top: dress, BlockSlot.bottom: null},
      {BlockSlot.outer: coat, BlockSlot.top: knit, BlockSlot.bottom: slacks},
    ];

    test('고르지 않은 자리는 가장 좋은 추천을 따르고, 빼기로 한 겉옷은 비운다', () {
      final b = placeBlocks(options, {}, ideas: ideas);
      expect(b[BlockSlot.outer], isNull);
      expect(b[BlockSlot.top], dress);
      expect(b[BlockSlot.bottom], slacks); // 원피스에 가려진 자리도 다음 추천의 옷으로
    });

    test('손으로 고른 자리는 그대로 두고, 지워진 옷이면 추천을 따른다', () {
      final b = placeBlocks(options, {
        BlockSlot.top: shirt,
        BlockSlot.bottom: item('지운 바지', '하의'),
      }, ideas: ideas);
      expect(b[BlockSlot.top], shirt);
      expect(b[BlockSlot.bottom], slacks);
    });
  });

  test('얇은 운동복 차림은 움직일 때를 기준으로 본다', () {
    final run = [
      item('러닝 티셔츠', '상의', look: '운동'),
      item('조거', '하의', warmth: 1, look: '운동'),
    ];
    final padding = item('패딩', '아우터', warmth: 3, look: '캐주얼');
    expect(says([padding, ...run], sky(4, -4)), contains('움직이면 더울 수 있어요: 패딩'));
    final light = item('바람막이', '아우터', look: '운동');
    // 그냥 입어도 맞는 운동복이면 움직일 때를 따지지 않는다
    final track = item('트레이닝 바지', '하의', look: '운동');
    expect(
      says([light, run.first, track], sky(12, 4)),
      contains('오늘 기온에 맞는 두께예요'),
    );
    final thin = item('반팔', '상의', warmth: 1, look: '운동');
    expect(
      says([light, thin, run.last], sky(12, 4)),
      contains('오늘 기온에 움직이기 알맞은 두께예요'),
    );
  });

  test('무작위 옷장 1500개: 오늘 · 쇼핑 · 영감이 같은 옷을 두고 다른 말을 하지 않는다', () {
    final rnd = Random(11);
    T pick<T>(List<T> l) => l[rnd.nextInt(l.length)];
    String hex() =>
        '#${rnd.nextInt(0x1000000).toRadixString(16).padLeft(6, '0')}';
    const fits = ['날씨에 맞는 두께예요', '움직이기 좋은 두께예요'];
    var compared = 0;
    for (var n = 0; n < 1500; n++) {
      final closet = [
        for (var k = 0; k < 4 + rnd.nextInt(14); k++)
          item(
            '옷$k',
            pick(itemCategories),
            warmth: 1 + rnd.nextInt(3),
            look: pick(itemLooks),
            hex: rnd.nextBool() ? hex() : '#888888',
          ),
      ];
      final low = rnd.nextInt(45) - 15.0;
      final w = sky(low + rnd.nextInt(14), low, code: pick(const [0, 61, 73]));
      final look = pick(itemLooks);
      final day = (title: '일정', look: look, weather: w);
      final gaps = findGaps(closet, [day]);
      final why = '$n: ${w.high}/${w.low} $look';

      for (final o in recommendOutfits(
        OutfitRequest(closet: closet, weather: w, look: look),
      )) {
        final cautions = o.cautions.join('/');
        final praised = o.reasons.any((r) => fits.any(r.endsWith));
        final lookOk = o.reasons.any((r) => r.contains('$look 분위기'));

        // 오늘 ↔ 영감: 같은 기준(운동이면 운동복 차림)일 때 두께 판단이 같다
        final body = o.items.where(
          (i) => const {'상의', '하의', '원피스'}.contains(i.category),
        );
        if (o.missing.isEmpty &&
            (look == '운동') == body.every((i) => i.look == '운동')) {
          final said = says([
            for (final i in o.items)
              if (i.category != '포인트') i,
          ], w);
          final good = said.any((t) => t.endsWith('두께예요'));
          if (praised) expect(good, isTrue, reason: '$why $said');
          // 운동하는 날은 '움직이면 덥다'고 할 수 있다 (기온에는 맞아도)
          if (good && !praised) {
            expect(cautions, contains('움직이면'), reason: '$why $said');
          }
          expect(
            said.any((t) => t.startsWith('색이 부딪힐')),
            _bodyClash(o),
            reason: why,
          );
        }

        // 오늘 ↔ 쇼핑: 두께와 분위기를 모두 칭찬한 옷을 안 맞는다거나 모자란다고 하지 않는다
        if (!praised || !lookOk) continue;
        compared++;
        for (final i in o.items) {
          final advice = adviseOn(
            i.copyWith(owned: false),
            [
              for (final c in closet)
                if (c.id != i.id) c,
            ],
            [day],
          );
          expect(
            advice.reasons,
            isNot(contains('다가오는 날씨나 일정에는 맞지 않아요')),
            reason: '$why ${i.category} ${i.warmth} ${i.look}',
          );
        }
        if (o.missing.isEmpty) {
          expect(
            gaps.map((g) => g.reason).where((r) => r.contains('일정 ·')),
            [],
            reason: why,
          );
        }
      }

      // 쇼핑 안에서: 모자란 옷이 없다면서 '한 벌이 안 되는 날'을 채운다고 하지 않는다
      final wish = item(
        '후보',
        pick(itemCategories),
        warmth: 1 + rnd.nextInt(3),
        look: pick(itemLooks),
        owned: false,
      );
      final advice = adviseOn(wish, closet, [day]);
      if (gaps.isEmpty) {
        expect(
          advice.reasons.join(),
          isNot(contains('한 벌이 안 되는')),
          reason: why,
        );
      }
      // 쇼핑 → 오늘: 어울린다던 날에 입으면 '더워요'라고 하지 않는다
      if (advice.usefulDays.isNotEmpty) {
        for (final o in recommendOutfits(
          OutfitRequest(
            closet: closet,
            weather: w,
            look: look,
            mustInclude: wish,
          ),
        )) {
          for (final c in o.cautions.where((c) => c.startsWith('후보'))) {
            expect(c, isNot(endsWith('더워요')), reason: why);
            expect(c, isNot(contains('분위기와 조금 달라요')), reason: why);
          }
        }
      }
    }
    expect(compared, greaterThan(100)); // 비교할 것이 충분히 나왔다
  });
}

bool _bodyClash(Outfit o) {
  final worn = [
    for (final i in o.items)
      if (i.category != '포인트') i,
  ];
  return [
    for (var i = 1; i < worn.length; i++)
      colorHarmony(worn[i - 1].swatch, worn[i].swatch),
  ].any((h) => h < 0);
}
