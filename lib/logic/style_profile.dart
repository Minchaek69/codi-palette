// 평소 옷차림 — 입기로 정했던 코디 기록에서 자주 입는 분위기 · 옷을 센다. (추측이 아니라 기록)
import '../models/item.dart';
import '../models/plan.dart';

class StyleProfile {
  const StyleProfile({
    this.wornDays = 0,
    this.counts = const {},
    this.look,
    this.colors = const [],
  });

  /// [until]까지(그날 포함) 정해 둔 코디만 센다
  factory StyleProfile.from(
    List<Plan> plans,
    List<Item> closet, {
    required DateTime until,
  }) {
    final byId = {for (final i in closet) i.id: i};
    final counts = <String, int>{};
    final looks = <String, int>{};
    var days = 0;
    for (final p in plans) {
      if (p.outfit.isEmpty || dayOf(p.date).isAfter(dayOf(until))) continue;
      days++;
      for (final id in p.outfit.toSet()) {
        final item = byId[id];
        if (item == null) continue; // 옷장에서 지운 옷
        counts[id] = (counts[id] ?? 0) + 1;
        looks[item.look] = (looks[item.look] ?? 0) + 1;
      }
    }
    final often = _mostFirst(counts);
    final topLooks = _mostFirst(looks);
    return StyleProfile(
      wornDays: days,
      counts: counts,
      look: topLooks.firstOrNull,
      colors: {for (final id in often) byId[id]!.hex}.take(4).toList(),
    );
  }

  /// 많이 센 순. 횟수가 같으면 이름순이라 볼 때마다 바뀌지 않는다
  static List<String> _mostFirst(Map<String, int> m) =>
      m.keys.toList()..sort((a, b) {
        final byCount = m[b]!.compareTo(m[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });

  final int wornDays; // 코디를 정한 일정 수
  final Map<String, int> counts; // 옷 id → 입은 횟수
  final String? look; // 가장 자주 입은 분위기 (기록이 없으면 null)
  final List<String> colors; // 자주 입은 옷의 색 (최대 4)
}
