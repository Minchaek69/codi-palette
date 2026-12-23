// 날씨 Repository — Open-Meteo 공개 예보(로그인 · API 키 없음, 읽기만). 내 데이터는 보내지 않는다.
// 출처 표시 조건(CC BY 4.0)이 있어 화면에 "날씨: Open-Meteo.com"을 적는다.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/plan.dart';
import '../models/weather.dart';

abstract class WeatherRepository {
  /// 오늘부터 16일 예보
  Future<List<DayWeather>> fetch(City city);
}

class OpenMeteoRepository implements WeatherRepository {
  OpenMeteoRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<DayWeather>> fetch(City city) async {
    final res = await _client
        .get(
          Uri.https('api.open-meteo.com', '/v1/forecast', {
            'latitude': '${city.lat}',
            'longitude': '${city.lon}',
            'daily':
                'weather_code,temperature_2m_max,temperature_2m_min,'
                'apparent_temperature_max,apparent_temperature_min,'
                'precipitation_probability_max,'
                'wind_speed_10m_max,wind_gusts_10m_max',
            'timezone': 'Asia/Seoul',
            'forecast_days': '16',
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw http.ClientException('HTTP ${res.statusCode}');
    }
    return parse(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  /// 날짜 · 기온이 빠진 날은 건너뛴다. 쓸 날이 하나도 없으면 오류로 본다
  static List<DayWeather> parse(Object? json) {
    if (json is! Map || json['daily'] is! Map) {
      throw const FormatException('날씨 응답 형식이 다릅니다');
    }
    final daily = json['daily'] as Map;
    final days = daily['time'];
    if (days is! List) throw const FormatException('날씨 응답 형식이 다릅니다');
    num? at(String key, int i) {
      final list = daily[key];
      final v = list is List && i < list.length ? list[i] : null;
      return v is num ? v : null;
    }

    final result = <DayWeather>[];
    for (var i = 0; i < days.length; i++) {
      final date = parseDay(days[i]);
      final high = at('temperature_2m_max', i);
      final low = at('temperature_2m_min', i);
      if (date == null || high == null || low == null) continue;
      result.add(
        DayWeather(
          date: date,
          code: at('weather_code', i)?.toInt() ?? 3,
          high: high.toDouble(),
          low: low.toDouble(),
          rainChance: at('precipitation_probability_max', i)?.round(),
          wind: at('wind_speed_10m_max', i)?.toDouble() ?? 0, // km/h
          gusts: at('wind_gusts_10m_max', i)?.toDouble(),
          feelsHigh: at('apparent_temperature_max', i)?.toDouble(),
          feelsLow: at('apparent_temperature_min', i)?.toDouble(),
        ),
      );
    }
    if (result.isEmpty) throw const FormatException('예보가 비어 있습니다');
    return result;
  }
}
