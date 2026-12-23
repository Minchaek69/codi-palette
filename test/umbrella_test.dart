// 우산 알림 — 비 예보가 있을 때만
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  DayWeather w({int code = 1, int? rain, bool forecast = true}) => DayWeather(
    date: testNow,
    code: code,
    high: 8,
    low: 2,
    rainChance: rain,
    isForecast: forecast,
  );

  test('우산: 비 예보가 있을 때만. 눈이나 평년 기온에는 말하지 않는다', () {
    expect(w(code: 61).needsUmbrella, isTrue);
    expect(w(code: 3, rain: 70).needsUmbrella, isTrue);
    expect(w(code: 3, rain: 20).needsUmbrella, isFalse);
    expect(w(code: 73).needsUmbrella, isFalse);
    expect(w(code: 61, forecast: false).needsUmbrella, isFalse);
  });

  testWidgets('달력: 비 예보가 있는 날에 우산을 챙기라고 읽어 준다', (tester) async {
    await tester.pumpWidget(
      testApp(tab: HomeTab.plan, weather: FakeWeatherRepository(code: 61)),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.umbrella), findsWidgets);
    expect(find.textContaining('우산 챙기기'), findsWidgets);
  });
}
