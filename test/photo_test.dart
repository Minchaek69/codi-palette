// 사진 테스트 — Pinterest 링크 풀기(가짜 http) + 폼에서 고른 사진이 저장 · 표시되는지
import 'dart:convert';

import 'package:codi_palette/data/pin_repository.dart';
import 'package:codi_palette/main.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes.dart';

// 1×1 PNG
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  const pinImage = 'https://i.pinimg.com/564x/a.jpg';

  PinRepository repo(List<Uri> calls) => PinRepository(
    client: MockClient((request) async {
      calls.add(request.url);
      if (request.url.host == 'pin.it') {
        return http.Response(
          '',
          302,
          headers: {'location': 'https://www.pinterest.com/pin/42/sent/'},
        );
      }
      final found = request.url.queryParameters['pin_ids'] == '42';
      return http.Response(
        jsonEncode({
          'data': [
            if (found)
              {
                'images': {
                  '564x': {'url': pinImage},
                },
              },
          ],
        }),
        200,
      );
    }),
  );

  test('핀 링크 · 짧은 링크는 사진 주소로 바뀐다', () async {
    final calls = <Uri>[];
    final pins = repo(calls);
    for (final link in [
      'https://www.pinterest.com/pin/42/',
      'https://kr.pinterest.com/pin/beige-knit--42/',
      'https://www.pinterest.co.kr/pin/42',
      ' https://pin.it/abc ',
    ]) {
      expect(await pins.resolveImage(link), pinImage, reason: link);
    }
  });

  test('일반 이미지 주소는 요청 없이 그대로 쓴다', () async {
    final calls = <Uri>[];
    const url = 'https://example.com/knit.jpg';
    expect(await repo(calls).resolveImage(url), url);
    expect(calls, isEmpty);
  });

  test('잘못된 링크 · 없는 핀은 안내 문구가 나온다', () async {
    for (final link in [
      '니트',
      'http://example.com/a.jpg',
      'https://www.pinterest.com/me/board/',
      'https://www.pinterest.com/pin/7/',
    ]) {
      await expectLater(
        repo([]).resolveImage(link),
        throwsFormatException,
        reason: link,
      );
    }
  });

  test('사진은 JSON으로 오가고, 예전 데이터(사진 없음)도 읽힌다', () {
    const item = Item(id: '1', name: '니트', category: '상의', image: pinImage);
    expect(Item.fromJson({...item.toJson(), 'id': 1})!.image, pinImage);
    expect(Item.fromJson({'id': 1, 'name': '니트', 'category': '상의'})!.image, '');
  });

  testWidgets('사진첩에서 고른 사진이 저장되고 목록에 보인다', (tester) async {
    const channel = MethodChannel('codi_palette/photo');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'gallery' ? base64Decode(_png) : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('사진 선택'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemPhoto), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    expect(repo.colors.first.image, startsWith('data:image/jpeg;base64,'));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ItemPhoto), findsOneWidget);
  });
}
