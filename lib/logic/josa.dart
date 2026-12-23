// 조사 고르기 — 옷 이름처럼 바뀌는 말 뒤의 은/는 · 이/가 · 을/를 · 으로/로를 받침에 맞춘다.

/// 낱말에 알맞은 조사를 붙여 돌려준다. [closed]는 받침이 있을 때, [open]은 없을 때.
/// 예) josa('니트', '은', '는') → '니트는' · josa('코트', '으로', '로') → '코트로'
String josa(String word, String closed, String open) {
  // 괄호 · 따옴표 · 띄어쓰기는 소리가 없으니 빼고 마지막 글자를 본다
  final spoken = word.replaceAll(RegExp(r'[^0-9A-Za-z가-힣]'), '');
  final end = _finalOf(spoken);
  // '으로/로'만 ㄹ 받침에서 '로'를 쓴다 (데님으로 · 울로)
  final useOpen = end == _End.none || (end == _End.rieul && open == '로');
  return '$word${useOpen ? open : closed}';
}

enum _End { none, rieul, other }

_End _finalOf(String word) {
  if (word.isEmpty) return _End.none;
  final last = word[word.length - 1];
  final code = last.codeUnitAt(0);
  if (code >= 0xAC00) {
    // 한글 음절 = 0xAC00 + 초성·중성 × 28 + 받침 번호 (8 = ㄹ)
    return switch ((code - 0xAC00) % 28) {
      0 => _End.none,
      8 => _End.rieul,
      _ => _End.other,
    };
  }
  // 숫자는 한자어로(일 · 칠 · 팔은 ㄹ), 영어는 흔한 옷 이름 소리로(wool · denim · jean) 읽는다
  if ('178'.contains(last)) return _End.rieul;
  if ('036'.contains(last)) return _End.other;
  final lower = word.toLowerCase();
  if (lower.endsWith('l') || lower.endsWith('le')) return _End.rieul;
  // '업 · 톱 · 캡 · 블랙 · 백 · 재킷 · 햇'처럼 받침으로 읽는 말도 (셔츠 · 니트 · 코트는 아니다)
  return RegExp(r'(m|n|ng|[aeiou]p|ck|bag|hat|jac?ket)$').hasMatch(lower)
      ? _End.other
      : _End.none;
}
