// 색 닮음 단위 테스트 — 어두운 색끼리도 색조가 다르면 닮았다고 하지 않는다.
import 'dart:ui' show Color;

import 'package:codi_palette/logic/color_kin.dart';
import 'package:codi_palette/models/item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const navy = Color(0xFF2A3849);
  const brown = Color(0xFF3D2E29);
  const denim = Color(0xFF253043);

  test('남색에는 갈색보다 짙은 데님이 가깝고, 갈색은 비슷하다고 하지 않는다', () {
    expect(colorGap(navy, navy), 0);
    expect(colorGap(navy, denim), lessThan(colorGap(navy, brown)));
    expect(kinWord(colorGap(navy, denim)), '거의 같은 색');
    expect(kinWord(colorGap(navy, brown)), isNull);
    expect(kinPercent(colorGap(navy, brown)), lessThan(60));
    expect(kinPercent(0), 100);
  });

  test('가까운 순서로 주고, 자신과 먼 옷은 뺀다', () {
    const items = [
      Item(id: '1', name: '브라운 구두', category: '신발', hex: '#3D2E29'),
      Item(id: '2', name: '진청 데님', category: '하의', hex: '#253043'),
      Item(id: '3', name: '네이비 자켓', category: '아우터', hex: '#2A3849'),
    ];
    List<String> ids(double within) => [
      for (final m in closestColors(navy, items, within: within, except: {'3'}))
        m.item.id,
    ];
    expect(ids(double.infinity), ['2', '1']);
    expect(ids(closeGap), ['2']);
  });

  test('색 이름: 옷 이름에 적은 색을 먼저 쓰고, 없으면 가장 가까운 이름', () {
    expect(colorNameOf(const Color(0xFFE8DCC8)), '크림 베이지');
    expect(colorNameOf(navy), '네이비');
    String of(String name) => colorNameOfItem(
      Item(id: '', name: name, category: '아우터', hex: '#9D5841'),
    );
    expect(of('카멜 가죽 자켓'), '카멜');
    expect(of('할머니 자켓'), isNot('할머니'));
  });
}
