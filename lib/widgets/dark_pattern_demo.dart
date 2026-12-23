// 다크패턴 예시 자리 — 학습용 1개만. 기본은 꺼짐(☰ → 다크패턴 예시 보기).
// 유형: "미리 체크된 선택" — 사용자가 고르지 않았는데 동의한 상태로 시작한다.
// 체크 값은 어디에도 저장 · 전송하지 않는다(실제 수집 없음).
import 'package:flutter/material.dart';

/// StatefulWidget: 두 체크박스의 값은 이 예시 안에서만 쓰고 버린다.
class DarkPatternDemo extends StatefulWidget {
  const DarkPatternDemo({super.key});

  @override
  State<DarkPatternDemo> createState() => _DarkPatternDemoState();
}

class _DarkPatternDemoState extends State<DarkPatternDemo> {
  bool _darkChecked = true; // ← 다크패턴: 처음부터 체크
  bool _honestChecked = false; // ← 정직한 버전: 처음엔 비어 있음

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    final dark = _ExampleCard(
      badge: '다크패턴 예시',
      badgeColor: const Color(0xFFA63D3A),
      example: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _darkChecked,
        onChanged: (v) => setState(() => _darkChecked = v ?? false),
        // 작은 회색 글씨 + 무엇에 동의하는지 흐림
        title: Text(
          '혜택 및 제휴 브랜드 정보 수신에 동의합니다',
          style: small?.copyWith(color: Colors.grey),
        ),
      ),
      why: '미리 체크돼 있어 그냥 저장하면 광고 수신에 "동의"한 셈이 됩니다. 글씨도 작고 흐립니다.',
    );
    final honest = _ExampleCard(
      badge: '정직한 버전',
      badgeColor: const Color(0xFF3E6B50),
      example: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _honestChecked,
        onChanged: (v) => setState(() => _honestChecked = v ?? false),
        title: const Text('(선택) 혜택 및 제휴 브랜드 정보 받기'),
        // 제목과 같은 크기 · 같은 진하기
        subtitle: Text(
          '주 1회 · 설정에서 언제든 끌 수 있어요',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      why: '비어 있는 채로 시작하고, 무엇을 얼마나 받는지 · 끄는 방법을 같은 크기로 보여 줍니다.',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '다크패턴 비교 (학습용 · 저장/전송 안 함)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        // 나쁜 예 → 정직한 예 순서로 위아래에 놓고 비교한다
        dark,
        const SizedBox(height: 12),
        honest,
      ],
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.badge,
    required this.badgeColor,
    required this.example,
    required this.why,
  });

  final String badge;
  final Color badgeColor;
  final Widget example;
  final String why;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              badge,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: Colors.white),
            ),
          ),
          example,
          Text(why, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
