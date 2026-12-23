// 내 코디 — 하트로 담은 옷만 모아 띠로 보여 준다.
// 같은 ItemViewModel(Provider)을 보므로, 목록·상세에서 담고 빼면 여기도 바로 바뀐다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/item_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/state_views.dart';

/// StatelessWidget: 스스로 바뀌는 상태 없이 ViewModel의 코디를 읽어 그린다.
class PaletteScreen extends StatelessWidget {
  const PaletteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final colors = vm.paletteItems;

    return Scaffold(
      appBar: AppBar(title: Text('내 코디 (${colors.length})')),
      body: ItemsLoader(
        builder: (_) => colors.isEmpty
            ? const _EmptyPalette()
            : ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: sideOf(context),
                  vertical: 16,
                ),
                children: [
                  // 담은 색들을 하나의 띠로 — 배색이 한눈에 보인다
                  OutfitView(items: colors),
                  const SizedBox(height: 16),
                  for (final c in colors)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: ItemThumb(c),
                      title: Text(c.name),
                      subtitle: Text(
                        c.code.isEmpty
                            ? c.category
                            : '${c.category} · ${c.code}',
                      ),
                      trailing: IconButton(
                        tooltip: '코디에서 빼기',
                        icon: const Icon(Icons.close),
                        onPressed: () => vm.togglePalette(c.id),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _EmptyPalette extends StatelessWidget {
  const _EmptyPalette();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.palette_outlined, size: 48),
            SizedBox(height: 12),
            Text('아직 코디에 담은 옷이 없습니다.', textAlign: TextAlign.center),
            SizedBox(height: 4),
            Text('목록이나 상세에서 하트를 눌러 옷을 담아 보세요.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
