// 여성복 · 남성복 · 공용 — 한 벌에 섞이지 않는지, 다시 추천할 때 신발도 바뀌는지
import 'dart:convert';
import 'dart:io';

import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/logic/buy_look.dart';
import 'package:codi_palette/logic/dress.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/wearer.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/my_style.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:flutter_test/flutter_test.dart';

final _closet = [
  for (final i
      in (jsonDecode(File('server/db.seed.json').readAsStringSync())
              as Map)['items']
          as List)
    Item.fromJson(i)!,
];

DayWeather _sky(double high, double low) => DayWeather(
  date: DateTime(2026, 12, 23),
  code: 3,
  high: high,
  low: low,
  rainChance: 10,
);

OutfitRequest _ask(
  List<Item> closet, {
  String wear = '',
  String look = '단정',
  DayWeather? weather,
}) => OutfitRequest(
  closet: closet,
  weather: weather ?? _sky(13, 7),
  look: look,
  taste: MyStyle(wear: wear),
);

void main() {
  test('이름과 사진으로 정하고, 직접 고른 값이 먼저다', () {
    String of(String name, String category) =>
        wearerOf(Item(id: '1', name: name, category: category));
    expect(of('블랙 미니 치마', '하의'), '여성');
    expect(of('핑크 리본 플랫슈즈', '신발'), '여성');
    expect(of('그레이 맨투맨', '상의'), '공용');
    expect(
      wearerOf(const Item(id: '1', name: '치마', category: '하의', wearer: '공용')),
      '공용',
    );
    final men = catalogItems.where((i) => wearerOf(i) == '남성');
    expect(men, isNotEmpty);
    expect(
      catalogItems.where((i) => i.name.contains('치마')).map(wearerOf),
      everyElement('여성'),
    );
  });

  test('고른 쪽과 공용만 권한다 — 날씨와 자리가 달라도', () {
    final all = [
      ..._closet.map((i) => i.copyWith(owned: true)),
      for (final i in catalogItems) i.copyWith(owned: true),
    ];
    for (final (wear, other) in const [('여성', '남성'), ('남성', '여성')]) {
      for (final look in itemLooks) {
        for (final w in [_sky(30, 23), _sky(13, 7), _sky(-2, -9)]) {
          final r = _ask(all, wear: wear, look: look, weather: w);
          final looks = recommendOutfits(r, count: 6, vary: true);
          expect(looks, isNotEmpty);
          for (final o in looks) {
            expect(o.items.map(wearerOf), isNot(contains(other)));
          }
        }
      }
    }
  });

  test('고르지 않으면 옷장에 많은 쪽을 따르고, 사는 옷도 같은 쪽이다', () {
    expect(wearFor(const MyStyle(), _closet), '여성');
    expect(wearFor(const MyStyle(wear: '모두'), _closet), '');
    expect(wearFor(const MyStyle(), const []), '');
    for (final wear in ['', '남성']) {
      final no = wear == '남성' ? '여성' : '남성';
      final buys = outfitsToBuy(_ask(_closet, wear: wear), catalogItems);
      expect(buys, isNotEmpty);
      for (final o in buys) {
        expect(o.items.map(wearerOf), isNot(contains(no)));
      }
      expect(
        catalogFor(MyStyle(wear: wear), _closet).map(wearerOf),
        isNot(contains(no)),
      );
    }
  });

  test('다시 추천하면 신발도 바뀐다', () {
    Set<String> shoes(List<Outfit> looks) => {
      for (final o in looks)
        for (final i in o.items)
          if (i.category == '신발') i.image,
    };
    for (final wear in ['여성', '남성']) {
      for (final look in ['캐주얼', '단정']) {
        final r = _ask(_closet, wear: wear, look: look);
        final looks = recommendOutfits(r, count: 6, vary: true);
        expect(
          shoes(looks).length,
          greaterThanOrEqualTo(3),
          reason: '$wear $look',
        );
        for (var n = 1; n < 3; n++) {
          expect(shoes([looks[n]]), isNot(shoes([looks[n - 1]])));
        }
        final buys = outfitsToBuy(r, catalogItems);
        expect(
          shoes(buys).length,
          greaterThanOrEqualTo(3),
          reason: '사기 $wear $look',
        );
      }
    }
  });

  test('입을 수 있는 빨간 옷이 없으면 겉옷을 빼지 않고 비슷하게 고른다', () {
    final r = _ask(
      dressCloset(_closet, '레드 포인트', wear: '남성'),
      wear: '남성',
      look: '단정',
      weather: _sky(14, 12),
    );
    final looks = recommendOutfits(r, count: 3);
    expect(looks, isNotEmpty);
    for (final o in looks) {
      expect(o.items.map((i) => i.category), contains('아우터'));
    }
  });

  test('드레스코드가 빨강이면 어느 날씨 · 자리에도 빨간 옷이 들어간다', () {
    for (final look in ['캐주얼', '단정', '포멀']) {
      for (final w in [_sky(14, 12), _sky(4, -2), _sky(22, 15)]) {
        for (final code in ['레드 포인트', '니트', '데님']) {
          if (code == '레드 포인트' && w.feels >= 18) continue; // 빨간 옷이 겉옷뿐이다
          final r = _ask(
            dressCloset(_closet, code),
            wear: '여성',
            look: look,
            weather: w,
          );
          for (final o in recommendOutfits(r, count: 5)) {
            expect(
              outfitFitsDress(o.items, code),
              isTrue,
              reason: '$code $look',
            );
          }
        }
      }
    }
  });

  test('저장하고 다시 읽어도 남는다. 모르는 값은 버린다', () {
    expect(MyStyle.fromJson(const MyStyle(wear: '남성').toJson()).wear, '남성');
    expect(MyStyle.fromJson({'wear': '?'}).wear, '');
    expect(
      Item.fromJson({
        'id': 1,
        'name': 'a',
        'category': '상의',
        'wearer': '?',
      })!.wearer,
      '',
    );
  });
}
