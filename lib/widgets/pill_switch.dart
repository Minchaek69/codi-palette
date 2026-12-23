// 둘 중 하나를 고르는 작은 스위치 — 고른 쪽만 흰 알약 (일정 | 일기, 내 옷으로 | 새 옷으로)
import 'package:flutter/material.dart';

import 'app_style.dart';

class PillSwitch extends StatelessWidget {
  const PillSwitch({
    super.key,
    required this.labels,
    required this.second,
    required this.onChanged,
    this.width = 76,
  });

  final (String, String) labels;
  final bool second; // 오른쪽을 골랐는지
  final ValueChanged<bool> onChanged;
  final double width; // 한 쪽의 폭

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.all(3),
    decoration: ShapeDecoration(
      color: inkColor.withValues(alpha: 0.07),
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, label) in [(false, labels.$1), (true, labels.$2)])
          Semantics(
            button: true,
            selected: second == value,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(value),
              child: Container(
                width: width,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: second == value ? Colors.white : null,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.3),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: second == value
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
