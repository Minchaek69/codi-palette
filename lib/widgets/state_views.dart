// 4상태 중 로딩 · 오류 · 빈 화면 조각 (중간고사 예제와 같은 이름)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';

/// 로딩 상태 (닐슨 #1 시스템 상태의 가시성)
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = '불러오는 중…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(label),
        ],
      ),
    );
  }
}

/// 오류 상태: 무엇이 잘못됐는지 + 다시 시도 (닐슨 #9)
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.message = '', required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            const Text('정보를 불러오지 못했습니다.'),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'json-server가 켜져 있는지 확인하세요: cd server && npm run mock',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 옷장을 읽는 화면(내 코디 · 색 매칭 · 종류 통계)의 로딩 · 오류. 다 읽으면 [builder]를 그린다
class ItemsLoader extends StatelessWidget {
  const ItemsLoader({super.key, required this.builder});

  final Widget Function(List<Item> items) builder;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    return FutureBuilder<List<Item>>(
      future: vm.itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(message: '${snapshot.error}', onRetry: vm.load);
        }
        return builder(snapshot.data ?? const []);
      },
    );
  }
}

/// 빈 상태: 비었다는 사실 + 다음 행동 안내
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message = '아직 옷장에 옷이 없어요.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            const Text('오른쪽 아래 + 버튼으로 첫 옷을 추가해 보세요.'),
          ],
        ),
      ),
    );
  }
}

/// 설정을 서버에 저장하지 못했으면 알려 준다 (화면에는 이미 적용됐다)
Future<void> warnIfNotSaved(BuildContext context, Future<bool> saving) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await saving) return;
  messenger.showSnackBar(
    const SnackBar(content: Text('서버에 저장하지 못했어요. 이번에만 적용돼요.')),
  );
}
