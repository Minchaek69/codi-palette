// 내 스타일 → 추천 점수. 옷의 분위기 · 색 · 이름의 말만 보는 순수 규칙이라, 왜 골랐는지 말할 수 있다.
// 힘의 순서: 날씨(어긋난 수) > 일정의 분위기 > 최애 · 내 스타일. 그래서 점수를 [_least]~[_most]에 묶는다.
import 'dart:math' as math;

import 'package:flutter/painting.dart' show Color, HSVColor;

import '../models/item.dart';
import '../models/my_style.dart';
import '../models/plan.dart';
import 'josa.dart';
import 'outfit.dart' show kindOf;

const _match = 6.4; // 좋아하는 스타일과 분명히 맞는 옷
const _clash = -1.5; // 고른 스타일 모두와 어긋나는 옷
const _comfort = 5.0; // 많이 걷는 사람의 편한 신발
const _tie = 0.5; // 나이대 — 비슷한 옷끼리의 순서만 정한다
// 둘의 차이가 분위기 한 단계(9점)보다 작아야 일정의 분위기를 이기지 못한다
const _least = -1.8, _most = 7.0;

final _pattern = RegExp(
  '줄무늬|스트라이프|체크|체커|하운드투스|프린트|플라워|꽃|호피|레오파드|배색|도트|크로크|트위드|라인',
);
final _frilly = RegExp('러플|프릴|레이스(?!업)|리본|티어드|퍼프|벌룬|셔링|진주');
final _loose = RegExp(
  '후드|후디|카고|와이드|배기|봄버|항공|블루종|유틸리티|스트링|오버핏|하이탑|비니|볼캡|데님 자켓|청자켓|야상',
);
final _tailored = RegExp(
  '블레이저|트렌치|코트|울 자켓|더블 자켓|(?<!티)셔츠|카라 티|슬랙스|로퍼|더비|옥스퍼드|구두|'
  '첼시|케이블|브이넥 (니트|가디건)|가죽 (시계|벨트|장갑)|토트백|메리제인|펌프스',
);
final _active = RegExp(
  '러닝|러너|조거|스웨트|바람막이|아노락|트레이닝|트랙|레깅스|운동화|후드 집업|'
  '맨투맨|볼캡|경량|나일론|메쉬|기능성|스포츠',
);
// 미니멀은 무늬 · 장식 · 유행을 타는 모양이 없는 옷만
final _busy = RegExp(
  '케이블|크롭|미니|멜빵|플리츠|하이킹|컷|버튼|민소매|줄|데님|캔버스|투명|플레어|러너|조거|지퍼|조끼|'
  '스트랩|퍼 |패딩|플리스|검솔|페이턴트|에나멜|실버|위빙|그린|올리브|민트|퍼플|버건디',
);
final _easy = RegExp(
  '맨투맨|후드|데님|청바지|티셔츠|무지|코튼|스니커즈|운동화|캔버스|조거|롤업|니트|가디건|비니|볼캡|백팩|에코백|'
  '플리스|양털|멜빵',
);
final _aged = RegExp(
  '가죽 자켓|가죽 재킷|스웨이드|누벅|모카신|레트로|빈티지|코듀로이|골덴|컷팅|워시드|플란넬|'
  '배색|호피|레오파드|체크|하운드투스|카라 점퍼|보트슈즈|윙팁|라이더',
);
final _denim = RegExp('데님|청바지|청자켓');
final _dressy = RegExp('블레이저|슬랙스|구두|로퍼|더비|옥스퍼드|힐|펌프스|메리제인|플랫');
final _tough = RegExp('카고|워커|라이더|배기|유틸리티|봄버|조거|하이킹');
final _sweet = RegExp('핑크|라벤더|로즈|코랄|모브|복숭아');
final _short = RegExp('미니|크롭|플리츠|플랫|메리제인|뮬');
final _comfy = RegExp('스니커즈|운동화|러닝|러너|워커|모카신|하이킹|보트슈즈|플랫폼|첼시|더비');
final _hard = RegExp('힐|펌프스|뮬|슬리퍼|슬라이드|쪼리|플랫(?!폼)|메리제인|슬링백 (힐|샌들)');
final _natural = RegExp('울|캐시미어|니트|가죽|레더|스웨이드|누벅|코튼|린넨|실크|데님');

/// 색의 (색감 0~1, 색상각, 밝기)
({double chroma, double hue, double light}) _toneOf(Color c) {
  final high = math.max(c.r, math.max(c.g, c.b));
  final low = math.min(c.r, math.min(c.g, c.b));
  return (
    chroma: high - low,
    hue: HSVColor.fromColor(c).hue,
    light: c.computeLuminance(),
  );
}

/// 옷 하나가 [style]에 얼마나 맞는지: 1 분명히 맞음 · 0 보통 · -1 분명히 어긋남
int styleFit(String style, Item i) {
  final n = i.name;
  final tone = _toneOf(i.swatch);
  final sporty = i.look == '운동';
  final dressed = i.look == '단정' || i.look == '포멀';
  final plain = !_pattern.hasMatch(n) && !_frilly.hasMatch(n);
  final calm = tone.chroma < 0.17; // 무채색 · 베이지 · 아주 짙은 색
  final (bool yes, bool no) = switch (style) {
    '미니멀' => (
      calm &&
          plain &&
          !sporty &&
          !_loose.hasMatch(n) &&
          !_aged.hasMatch(n) &&
          !_busy.hasMatch(n) &&
          !_sweet.hasMatch(n),
      !plain || tone.chroma > 0.45,
    ),
    '캐주얼' => (
      i.look == '캐주얼' && _easy.hasMatch(n) && !_frilly.hasMatch(n),
      i.look == '포멀',
    ),
    '클래식' => (
      dressed &&
          _tailored.hasMatch(n) &&
          !_frilly.hasMatch(n) &&
          !RegExp('실버|퍼플|반바지').hasMatch(n),
      sporty ||
          _loose.hasMatch(n) && !n.contains('코트') ||
          RegExp('조거|컷팅|호피|레오파드').hasMatch(n),
    ),
    '스트리트' => (
      !dressed && (_loose.hasMatch(n) || n.contains('카고')),
      i.look == '포멀' || _frilly.hasMatch(n) || _dressy.hasMatch(n),
    ),
    '스포티' => (
      sporty || !dressed && _active.hasMatch(n),
      i.look == '포멀' || _dressy.hasMatch(n) || _frilly.hasMatch(n),
    ),
    '러블리' => (
      !sporty &&
          !_tough.hasMatch(n) &&
          !n.contains('러너') &&
          (_frilly.hasMatch(n) ||
              n.contains('꽃') ||
              _sweet.hasMatch(n) ||
              _short.hasMatch(n) && tone.light > 0.35),
      _tough.hasMatch(n) || sporty,
    ),
    '빈티지' => (
      _aged.hasMatch(n) && !sporty ||
          // 물 빠진 청, 짙은 갈색 · 이끼색 니트
          _denim.hasMatch(n) && tone.light > 0.08 && tone.light < 0.25 ||
          n.contains('니트') &&
              tone.hue < 75 &&
              tone.chroma > 0.08 &&
              tone.light < 0.12,
      sporty || RegExp('나일론|실버|경량').hasMatch(n),
    ),
    _ => (false, false),
  };
  return yes
      ? 1
      : no
      ? -1
      : 0;
}

/// 나이대로 조금 먼저 보는 옷 (안 맞는다고 빼지는 않는다):
/// 10대 움직이기 편한 옷 · 20대 색이 있는 옷 · 30대 두루 입는 차분한 색 · 40대 이상 천연 소재
bool _ageLeans(String age, Item i) => switch (age) {
  '10대' => i.look == '캐주얼' || i.look == '운동',
  '20대' => _toneOf(i.swatch).chroma >= 0.2,
  '30대' => _toneOf(i.swatch).chroma < 0.2,
  '40대 이상' => _natural.hasMatch(i.name),
  _ => false,
};

/// 좋아한다고 고른 스타일 중 하나에 분명히 맞는 옷인지
bool likesStyle(Item i, MyStyle s) =>
    s.looks.any((style) => styleFit(style, i) == 1);

/// 많이 걷는 곳 — 신발의 편안함을 더 본다
bool _walks(MyStyle s) =>
    s.places.contains('야외') || s.places.contains('운동하는 곳');

/// 내 스타일로 더하거나 빼는 점수. 아무것도 고르지 않았으면 0이다
double tasteScore(Item i, MyStyle s) {
  if (s.isEmpty) return 0;
  final fits = [for (final style in s.looks) styleFit(style, i)];
  var score = fits.contains(1)
      ? _match
      : fits.isNotEmpty && fits.every((f) => f < 0)
      ? _clash
      : 0.0;
  if (i.category == '신발' && _walks(s)) {
    if (_hard.hasMatch(i.name)) {
      score -= _comfort;
    } else if (_comfy.hasMatch(i.name)) {
      score += _comfort;
    }
  }
  if (_ageLeans(s.age, i)) score += _tie;
  return score.clamp(_least, _most);
}

/// 일정이 없는 날의 분위기와 그 까닭이 된 곳 — 평일은 회사 · 학교, 주말은 모임부터 본다
({String look, String place}) freeDayLook(MyStyle s, DateTime day) {
  final weekend = day.weekday >= DateTime.saturday;
  const looks = {
    '회사': '단정',
    '모임': '단정',
    '학교': '캐주얼',
    '카페': '캐주얼',
    '야외': '캐주얼',
    '집 근처': '캐주얼',
    '운동하는 곳': '운동',
  };
  // 앞에 있는 곳일수록 먼저 — 더 갖춰 입어야 하는 곳이 앞이고, 운동복은 그곳만 갈 때뿐이다
  final order = weekend
      ? const ['모임', '카페', '야외', '집 근처', '운동하는 곳']
      : const ['회사', '학교', '카페', '집 근처', '모임', '야외', '운동하는 곳'];
  final place = order.where(s.places.contains).firstOrNull;
  return (look: looks[place] ?? planTypes['일상']!, place: place ?? '');
}

/// 스타일 이름을 옷 앞에 붙이는 말로 (미니멀 → 미니멀한)
String styleWord(String style) =>
    style == '스트리트' || style == '빈티지' ? '$style 느낌의' : '$style한';

/// 이 코디에 가장 뚜렷한 '좋아하는 스타일' — 두 벌 이상이면서 절반 이상일 때만. 없으면 null
String? styleOf(List<Item> items, MyStyle s) {
  final worn = items.where((i) => i.category != '포인트').toList();
  String? best;
  var most = 1;
  for (final style in s.looks) {
    final n = worn.where((i) => styleFit(style, i) == 1).length;
    if (n > most && n * 2 >= worn.length) (best, most) = (style, n);
  }
  return best;
}

/// 고른 이유 한 줄 — 사실일 때만 말한다
String? tasteReason(List<Item> items, MyStyle s) {
  if (styleOf(items, s) case final style?) {
    return '좋아하는 ${styleWord(style)} 옷으로 골랐어요';
  }
  for (final style in s.looks) {
    for (final i in items) {
      if (styleFit(style, i) != 1) continue;
      return '좋아하는 ${styleWord(style)} ${josa(kindOf(i), '을', '를')} 넣었어요';
    }
  }
  return null;
}

/// 화면에서 스타일을 보여 줄 옷 — 같은 규칙에 맞는 것 중 사진을 보고 고른 도감의 옷
const styleSamples = <String, List<String>>{
  '미니멀': ['ls297', 'pt517', 'sn151'],
  '캐주얼': ['ts735', 'pt439', 'sn167'],
  '클래식': ['bz049', 'pt337', 'lf061'],
  '스트리트': ['ow115', 'pt225', 'sn095'],
  '스포티': ['ow225', 'pt008', 'lf096'],
  '러블리': ['ls136', 'dr125', 'fl069'],
  '빈티지': ['bz004', 'pt216', 'lf044'],
};
