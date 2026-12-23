// 하루 날씨와 도시 목록. 위치 권한 없이, 고른 도시의 좌표만 날씨 서버에 보낸다.
import 'dart:math' as math;

import 'package:flutter/material.dart' show IconData, Icons;

import 'plan.dart';

class DayWeather {
  const DayWeather({
    required this.date,
    required this.code,
    required this.high,
    required this.low,
    this._rainChance,
    this.wind = 0,
    this.gusts,
    this.feelsHigh,
    this.feelsLow,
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
  final int? _rainChance; // 강수 확률 % (서버가 안 주면 null)
  final double wind; // 최대 풍속 km/h
  final double? gusts; // 순간 최대 풍속 km/h (없으면 null)
  final double? feelsHigh; // 최고 체감 온도 °C — 바람과 습도까지 본 값 (없으면 null)
  final double? feelsLow; // 최저 체감 온도 °C
  final bool isForecast; // false면 예보가 아니라 평년 기온

  bool get isSnow => (code >= 71 && code <= 77) || code == 85 || code == 86;

  int get rainChance => _rainChance ?? 0;

  bool get isDrizzle => code >= 51 && code <= 57;

  /// 비나 눈에 대비해야 하는 날. 흐림 코드라도 강수 확률이 60% 이상이면 챙긴다.
  /// 이슬비는 확률이 30%가 안 되면 거의 안 오는 날이라 뺀다
  bool get isWet =>
      rainChance >= 60 ||
      code >= 51 && !(isDrizzle && (_rainChance ?? 100) < 30);

  /// 우산을 챙기라고 크게 알릴 날 — 눈은 빼고, 진짜 예보가 있을 때만
  bool get needsUmbrella => isForecast && isWet && !isSnow;

  /// 옷을 고르는 기준 온도. 낮에 주로 움직이므로 최고 쪽에 무게를 둔다.
  /// 체감 온도에는 바람이 이미 들어 있어 또 빼지 않는다. 없으면 바람만큼 조금 낮춰 본다.
  double get feels {
    final plain = (high * 2 + low) / 3;
    final (h, l) = (feelsHigh, feelsLow);
    if (h != null && l != null) {
      final felt = (h * 2 + l) / 3;
      if (felt >= plain) return felt;
      // 체감은 바람이 없어도 2도쯤 낮게 나온다. 옷 기준은 보통 기온이라 그만큼 되돌린다
      // (바람 15km/h까지 2도, 25km/h부터는 그대로)
      final ease = ((25 - wind) / 5).clamp(0, 2);
      return math.min(plain, felt + ease);
    }
    // 25km/h면 2도, 최대 4도
    final chill = isForecast ? ((wind - 10) / 7.5).clamp(0, 4) : 0;
    return plain - chill;
  }

  /// 바람을 챙겨야 하는 날: 최대 풍속 7m/s(25km/h)나 순간 풍속 14m/s(50km/h) 이상.
  /// 기상청 말로 '약간 강한 바람'의 위쪽부터다. 평년 값에는 바람 정보가 없어 늘 false
  bool get isWindy => isForecast && (wind >= 25 || _gusty);

  bool get _gusty => (gusts ?? 0) >= 50;

  /// 바람 세기 m/s — 예) '최대 9m/s'. 돌풍이 센 날은 더 위험한 쪽인 '순간 15m/s'
  String get windText => _gusty
      ? '순간 ${(gusts! / 3.6).round()}m/s'
      : '최대 ${(wind / 3.6).round()}m/s';

  /// 바람 세기를 말로. 기상청은 9m/s부터 '강한 바람'이라고 부른다
  String get windWord =>
      _gusty || (wind / 3.6).round() >= 9 ? '바람이 세요' : '바람이 조금 세요';

  /// 낮에 느끼는 온도 — 예) '낮 체감 1°' · '낮 29°' · '평년 낮 5°'
  String get dayTemp {
    if (!isForecast) return '평년 낮 ${high.round()}°';
    final h = feelsHigh?.round();
    // 기온과 비슷하면 체감이라고 따로 말하지 않는다
    return h == null || (h - high).abs() < 2
        ? '낮 ${high.round()}°'
        : '낮 체감 $h°';
  }

  String get label => switch (code) {
    0 => '맑음',
    1 || 2 => '구름 조금',
    3 => '흐림',
    45 || 48 => '안개',
    >= 51 && <= 57 => isWet ? '이슬비' : '흐림',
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
    _ when isWet => Icons.water_drop_outlined,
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
