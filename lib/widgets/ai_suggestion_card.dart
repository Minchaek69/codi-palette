// AI 기능 자리 (mock) — 실시간 AI 연동 없이, 미리 준비한 답을 로딩 뒤 보여 준다.
// 가이드 3장: "미리 준비한 답을 5초 로딩 뒤 보여 주는 방식 허용". AI 생성물임을 화면에 표시한다.
import 'package:flutter/material.dart';

import '../config.dart';
import '../models/place.dart';

class AiSuggestionCard extends StatefulWidget {
  const AiSuggestionCard({
    super.key,
    required this.place,
    this.delay = aiMockDelay,
  });

  final Place place;
  final Duration delay;

  @override
  State<AiSuggestionCard> createState() => _AiSuggestionCardState();
}

class _AiSuggestionCardState extends State<AiSuggestionCard> {
  Future<String>? _answer; // null = 아직 안 누름

  /// 미리 준비한 답 (카테고리별). 내 앱의 시나리오에 맞게 바꾼다.
  static const _presets = {
    '카페': '오후 2~4시가 비교적 한산해요. 창가 자리를 노려 보세요.',
    '식당': '점심 12시 전에 가면 기다리지 않아요. 대표 메뉴부터 드셔 보세요.',
    '공부': '콘센트 자리는 일찍 찹니다. 90분 공부 후 10분 쉬기를 추천해요.',
    '산책': '해 지기 30분 전이 가장 좋아요. 편한 신발을 챙기세요.',
  };

  Future<String> _fakeAi() async {
    await Future<void>.delayed(widget.delay); // 진짜 AI처럼 기다리는 척
    return _presets[widget.place.category] ?? '이 장소에서 하고 싶은 일을 메모에 적어 두세요.';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome),
                SizedBox(width: 8),
                Text('AI 한 줄 팁 (예시)'),
              ],
            ),
            const SizedBox(height: 12),
            if (_answer == null)
              OutlinedButton(
                onPressed: () => setState(() => _answer = _fakeAi()),
                child: const Text('AI 팁 받기'),
              )
            else
              FutureBuilder<String>(
                future: _answer,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Row(
                      children: [
                        SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('AI가 생각하는 중…'),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(snap.data ?? ''),
                      const SizedBox(height: 8),
                      Text(
                        'AI 생성 예시 · 실제 AI가 아니라 미리 준비한 답입니다',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
