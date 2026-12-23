// AI 기능 자리 (mock) — 실시간 AI 연동 없이, 미리 준비한 답을 로딩 뒤 보여 준다.
// 가이드 3장: "미리 준비한 답을 5초 로딩 뒤 보여 주는 방식 허용". AI 생성물임을 화면에 표시한다.
import 'package:flutter/material.dart';

import '../config.dart';
import '../models/item.dart';
import 'app_style.dart';
import 'paper_bits.dart';

/// StatefulWidget: 버튼을 눌렀는지 · 받은 답은 이 카드만 쓰는 값이다.
class AiSuggestionCard extends StatefulWidget {
  const AiSuggestionCard({
    super.key,
    required this.card,
    this.delay = aiMockDelay,
  });

  final Item card;
  final Duration delay;

  @override
  State<AiSuggestionCard> createState() => _AiSuggestionCardState();
}

class _AiSuggestionCardState extends State<AiSuggestionCard> {
  Future<String>? _answer; // null = 아직 안 누름

  /// 미리 준비한 코디 팁 (종류별)
  static const _presets = {
    '상의': '하의는 톤을 낮춰 차분하게. 아우터로 포인트를 주면 완성돼요.',
    '하의': '상의는 밝게, 신발은 하의와 같은 계열로 떨어뜨리면 깔끔해요.',
    '원피스': '원피스는 한 벌로 완성돼요. 겉옷 길이만 맞추고 신발로 분위기를 바꿔 보세요.',
    '아우터': '안은 뉴트럴로 받쳐 주세요. 코트가 포인트면 나머지는 베이직하게.',
    '신발': '가방·벨트와 색을 맞추면 정돈돼 보여요. 전체 톤과 너무 튀지 않게.',
    '포인트': '포인트는 한 벌에 한두 개만. 바탕은 뉴트럴로 깔아 주세요.',
  };

  Future<String> _fakeAi() async {
    await Future<void>.delayed(widget.delay); // 진짜 AI처럼 기다리는 척
    return _presets[widget.card.category] ?? '바탕을 먼저 정하고, 포인트는 한두 개만 더해 보세요.';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('이 옷, 어떻게 입지?', style: text.titleLarge),
        const SizedBox(height: 4),
        const Text('AI 코디 팁 (예시)'),
        const SizedBox(height: 14),
        if (_answer == null)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: inkColor,
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            // 중괄호가 없으면 setState가 Future를 돌려받아 개발 모드에서 멈춘다
            onPressed: () => setState(() {
              _answer = _fakeAi();
            }),
            child: const Text('코디 팁 받기'),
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
                    Expanded(child: Text('AI가 생각하는 중…')),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    keepWords(snap.data ?? ''),
                    semanticsLabel: snap.data,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI 생성 예시 · 실제 AI가 아니라 미리 준비한 답입니다',
                    style: text.bodySmall?.copyWith(color: inkColor),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
