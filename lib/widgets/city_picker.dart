// 도시 고르기 — 위치 권한 대신 도시 13곳 중 하나를 기본 도시로 정한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../viewmodels/settings_view_model.dart';
import 'app_style.dart';
import 'motion.dart';
import 'state_views.dart';

/// 아래에서 올라오는 도시 목록. 고르면 기본 도시가 바뀌고 닫힌다.
Future<void> showCityPicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: Paper.mist, // 흰 칩이 보이도록 바탕 위에 둔다
  // 왜 움직이나: 보던 화면 위에 잠깐 얹힌 목록이라, 내리면 닫힌다는 것을 알려 준다.
  sheetAnimationStyle: reduceMotion(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (_) => const _CityPicker(),
);

class _CityPicker extends StatelessWidget {
  const _CityPicker();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '어느 도시의 날씨를 볼까요?',
              style: text.headlineMedium?.copyWith(fontSize: 25),
            ),
            const SizedBox(height: 4),
            Text('위치 권한은 쓰지 않고, 고른 도시의 날씨만 가져와요.', style: text.bodyMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in cities)
                  ChoiceChip(
                    // 누르는 자리를 칩 안에 담아 위아래 틈도 옆 틈과 같게 한다
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 13,
                    ),
                    label: Text(c.name, style: const TextStyle(height: 1.4)),
                    selected: c.name == settings.homeCity.name,
                    onSelected: (_) {
                      warnIfNotSaved(context, settings.setHomeCity(c));
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
