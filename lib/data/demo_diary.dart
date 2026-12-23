// 데모 사이트(DEMO=true)에서 처음 보이는 일기 두 장. json-server의 예시(db.seed.json)와 같은 내용이다.
import '../models/diary.dart';
import 'memory_item_repository.dart';
import '../models/plan.dart';

List<DiaryEntry> demoDiary([DateTime? now]) {
  final today = dayOf(now ?? DateTime.now());
  DiaryEntry page(
    int daysAgo,
    String title,
    String text,
    DiaryWeather weather,
    String paper,
    int layout,
    List<String> names, {
    String plan = '',
  }) {
    final date = DateTime(today.year, today.month, today.day - daysAgo);
    return DiaryEntry(
      id: dayKey(date),
      date: date,
      title: title,
      text: text,
      plan: plan,
      weather: weather,
      paper: paper,
      layout: layout,
      clothes: [
        for (final n in names)
          for (final i in demoItems)
            if (i.name == n)
              DiaryCloth(
                id: i.id,
                name: i.name,
                category: i.category,
                hex: i.hex,
                image: i.image,
              ),
      ],
    );
  }

  return [
    page(
      2,
      '발표 준비 모드',
      '카페에 오래 앉아 있을 거라 편한 바지로. 비니 덕분에 귀가 안 시렸다.',
      const DiaryWeather(code: 3, high: 6, low: -1, city: '서울'),
      'lilac',
      0,
      ['네이비 울 코트', '세이지 후드티', '빈티지 블루 와이드 데님', '크림 검솔 스니커즈', '크림 골지 비니'],
    ),
    page(
      1,
      '머플러 개시',
      '체크 머플러 하나로 충분히 따뜻했다. 부츠는 다음에 두꺼운 양말이랑.',
      const DiaryWeather(code: 1, high: 7, low: 0, city: '서울'),
      'sage',
      1,
      ['글렌체크 더블 자켓', '블랙 폴라 니트', '차콜 핀턱 슬랙스', '다크브라운 첼시부츠', '블루 체크 울 머플러'],
      plan: '점심 약속',
    ),
  ];
}
