// 옷 하나로 코디 — 한 벌을 고르거나 찍으면, 내 옷장에서 어울리는 옷을 찾아 완성된 코디를 보여 준다.
import 'package:flutter/material.dart';

import '../models/item.dart';

class StyleOneScreen extends StatelessWidget {
  const StyleOneScreen({super.key, this.start});

  /// 이미 고른 옷 (없으면 찍거나 고르는 단계부터)
  final Item? start;

  @override
  Widget build(BuildContext context) => const Scaffold();
}
