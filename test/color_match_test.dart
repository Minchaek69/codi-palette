// 색 매칭·배색 로직 단위 테스트 (순수 Dart, 위젯 없음)
import 'dart:ui' show Color;

import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/color_match.dart';
import 'package:flutter_test/flutter_test.dart';

const _catalog = [
  Item(id: '1', name: '아이보리', category: '베이직', hex: '#F5F1E6'),
  Item(id: '2', name: '카멜', category: '웜', hex: '#A9774B'),
  Item(id: '3', name: '차콜', category: '베이직', hex: '#36393B'),
  Item(id: '4', name: '세이지', category: '포인트', hex: '#9CAE8E'),
];

void main() {
  test('같은 색의 거리는 0이다', () {
    expect(colorDistance(const Color(0xFFA9774B), const Color(0xFFA9774B)), 0);
  });

  test('가장 가까운 색을 먼저 돌려준다', () {
    // 목표가 아주 밝은 색 → 아이보리가 1순위
    final near = nearestColors(const Color(0xFFF6F2E8), _catalog, topN: 2);
    expect(near.first.card.name, '아이보리');
    expect(near.length, 2);
    // 거리 오름차순
    expect(near[0].distance <= near[1].distance, isTrue);
  });

  test('자기 자신은 제외할 수 있다', () {
    final near = nearestColors(
      const Color(0xFFF5F1E6),
      _catalog,
      topN: 3,
      excludeId: '1',
    );
    expect(near.any((m) => m.card.id == '1'), isFalse);
  });

  test('배색: 역할마다 겹치지 않는 색카가 매칭된다', () {
    final harmonies = coordinatedColors(const Color(0xFFA9774B), _catalog);
    expect(harmonies.length, 3); // 보색 + 유사색 2
    final ids = harmonies
        .where((h) => h.match != null)
        .map((h) => h.match!.card.id)
        .toList();
    expect(ids.toSet().length, ids.length); // 서로 다른 색카
  });

  test('유사도%는 0~100 범위다', () {
    final m = nearestColors(const Color(0xFF000000), _catalog, topN: 1).first;
    expect(m.similarity >= 0 && m.similarity <= 100, isTrue);
  });
}
