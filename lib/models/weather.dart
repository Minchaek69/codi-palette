// 하루 날씨와 도시 목록. 위치 권한 없이, 고른 도시의 좌표만 날씨 서버에 보낸다.
import 'package:flutter/material.dart' show IconData, Icons;

import 'plan.dart';

class DayWeather {
  const DayWeather({
    required this.date,
    required this.code,
    required this.high,
    required this.low,
    this.rainChance = 0,
    this.wind = 0,
    this.isForecast = true,
  });

  /// 예보가 아직 없는 먼 날짜 — 서울의 월평균 기온으로 어림한다
  factory DayWeather.typical(DateTime date) {
    const mean = [-2, 1, 6, 13, 18, 23, 25, 26, 22, 15, 8, 0];
    final m = mean[date.month - 1].toDouble();
    return DayWeather(
      date: dayOf(date),
      code: 2,
      high: m + 5,
      low: m - 4,
      isForecast: false,
    );
  }

  final DateTime date;
  final int code; // WMO 날씨 코드
  final double high; // 최고 기온 °C
  final double low; // 최저 기온 °C
  final int rainChance; // 강수 확률 %
  final double wind; // 최대 풍속 km/h
  final bool isForecast; // false면 예보가 아니라 평년 기온

  bool get isSnow => (code >= 71 && code <= 77) || code == 85 || code == 86;

  /// 비나 눈에 대비해야 하는 날. 흐림 코드라도 강수 확률이 60% 이상이면 챙긴다.
  bool get isWet => code >= 51 || rainChance >= 60;

  /// 낮에 주로 움직이므로 최고 기온에 무게를 두고, 바람이 세면 조금 낮춰 본다
  double get feels => (high * 2 + low) / 3 - (wind >= 25 ? 2 : 0);

  String get label => switch (code) {
    0 => '맑음',
    1 || 2 => '구름 조금',
    3 => '흐림',
    45 || 48 => '안개',
    >= 51 && <= 57 => '이슬비',
    >= 61 && <= 67 => '비',
    >= 71 && <= 77 || 85 || 86 => '눈',
    >= 80 && <= 82 => '소나기',
    >= 95 => '뇌우',
    _ => '흐림',
  };

  IconData get icon => switch (code) {
    0 => Icons.wb_sunny_outlined,
    1 || 2 => Icons.wb_cloudy_outlined,
    45 || 48 => Icons.foggy,
    >= 71 && <= 77 || 85 || 86 => Icons.ac_unit,
    >= 95 => Icons.thunderstorm_outlined,
    >= 51 => Icons.umbrella_outlined,
    _ => Icons.cloud_outlined,
  };
}

class City {
  const City(this.name, this.lat, this.lon);
  final String name;
  final double lat;
  final double lon;

  /// 이름으로 찾기. 모르는 이름이면 서울
  static City byName(String name) =>
      cities.firstWhere((c) => c.name == name, orElse: () => cities.first);
}

const cities = [
  City('서울', 37.57, 126.98),
  City('인천', 37.46, 126.71),
  City('수원', 37.26, 127.03),
  City('춘천', 37.88, 127.73),
  City('원주', 37.34, 127.92),
  City('강릉', 37.75, 128.88),
  City('대전', 36.35, 127.38),
  City('세종', 36.48, 127.29),
  City('전주', 35.82, 127.15),
  City('광주', 35.16, 126.85),
  City('대구', 35.87, 128.60),
  City('부산', 35.18, 129.08),
  City('제주', 33.50, 126.53),
];
