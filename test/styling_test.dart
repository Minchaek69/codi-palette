// 옷차림 규칙 — 어수선한 한 벌은 감점하고, 추천에 나오지 않는지
import 'dart:convert';
import 'dart:io';

import 'package:codi_palette/logic/dress.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/styling.dart';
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

List<Item> _wear(List<String> names) => [
  for (final n in names) _closet.firstWhere((i) => i.name == n),
];

void main() {
  test('튀는 색에 베이지 겉옷 · 파란 바지 · 베이지 운동화를 겹치면 크게 깎는다', () {
    const pink = Item(id: 'p', name: '체리핑크 니트', category: '상의', hex: '#EA294B');
    int cost(List<String> rest) => stylingCostOf([pink, ..._wear(rest)]);
    final loud = cost(['베이지 항공점퍼 자켓', '인디고 와이드 데님', '크림 검솔 스니커즈']);
    final calm = cost(['블랙 라이더 자켓', '블랙 미니 치마', '다크브라운 첼시부츠']);
    expect(loud, greaterThanOrEqualTo(24));
    expect(calm, lessThanOrEqualTo(0));
    expect(fitsDress(pink, '레드 포인트'), isFalse); // 분홍은 빨강이 아니다
    final party = _wear(['레드 라이더 자켓', '블랙 폴라 니트', '블랙 미니 치마', '다크브라운 첼시부츠']);
    expect(fitsDress(party.first, '레드 포인트'), isTrue);
    expect(stylingCostOf(party), lessThanOrEqualTo(0));
    final flats = [
      ...party.take(3),
      ..._wear(['핑크 리본 플랫슈즈']),
    ];
    expect(stylingCostOf(flats), greaterThan(0));
    expect(accentOf(party)?.name, '레드 라이더 자켓');
  });

  test('갖춘 정도가 많이 다르거나 치마에 러닝화면 깎는다', () {
    Item i(String name, String category) =>
        Item(id: name, name: name, category: category, hex: '#222222');
    final knit = i('블랙 니트', '상의');
    expect(
      stylingCostOf([knit, i('그레이 조거 팬츠', '하의'), i('블랙 키튼힐 펌프스', '신발')]),
      greaterThanOrEqualTo(20),
    );
    expect(
      stylingCostOf([knit, i('블랙 플리츠 치마', '하의'), i('블랙 러닝화', '신발')]),
      greaterThanOrEqualTo(10),
    );
    expect(stylingCostOf([knit, i('블랙 슬랙스', '하의'), i('블랙 로퍼', '신발')]), 0);
  });

  test('어느 날씨 · 자리에도 어수선한 한 벌은 권하지 않는다', () {
    for (final look in ['캐주얼', '단정', '포멀']) {
      for (final (high, low) in [
        (26.0, 20.0),
        (14.0, 12.0),
        (13.0, 7.0),
        (4.0, -1.0),
      ]) {
        for (final code in ['', '레드 포인트']) {
          for (final wear in ['여성', '남성']) {
            for (final vary in [false, true]) {
              final looks = recommendOutfits(
                OutfitRequest(
                  closet: dressCloset(_closet, wear == '여성' ? code : ''),
                  look: look,
                  taste: MyStyle(wear: wear),
                  weather: DayWeather(
                    date: DateTime(2026, 12, 24),
                    code: 3,
                    high: high,
                    low: low,
                    rainChance: 20,
                  ),
                ),
                count: 5,
                vary: vary,
              );
              expect(looks, isNotEmpty);
              for (final o in looks) {
                expect(
                  stylingCostOf(o.items),
                  lessThanOrEqualTo(16),
                  reason:
                      '$look $high° $code $wear ${o.items.map((i) => i.name)}',
                );
              }
            }
          }
        }
      }
    }
  });
}
