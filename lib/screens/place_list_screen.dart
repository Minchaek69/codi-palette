// 화면 1 — 목록: json-server GET → FutureBuilder로 로딩 · 오류 · 빈 · 데이터 4상태
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/place.dart';
import '../viewmodels/place_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'place_detail_screen.dart';
import 'place_form_screen.dart';

/// StatelessWidget: 이 화면은 상태를 직접 갖지 않는다. 상태는 PlaceViewModel(Provider)에 있다.
class PlaceListScreen extends StatelessWidget {
  const PlaceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: ViewModel이 notifyListeners()하면 이 화면이 다시 그려진다
    final vm = context.watch<PlaceViewModel>();

    return Scaffold(
      appBar: AppBar(
        // 데모 사이트(서버 없음)에서는 제목에 표시해 json-server 버전과 헷갈리지 않게 한다
        title: Text(demoMode ? '같이가자 · 데모' : '같이가자'),
        actions: [
          // 즐겨찾기 수 — 상세 화면에서 바꿔도 여기 숫자가 같이 바뀐다 (Provider 공유)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              avatar: const Icon(Icons.favorite, size: 18),
              label: Text('${vm.favoriteCount}'),
            ),
          ),
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: vm.load,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder<List<Place>>(
        future: vm.placesFuture,
        builder: (context, snapshot) {
          // ① 로딩
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          // ② 오류
          if (snapshot.hasError) {
            return ErrorView(message: '${snapshot.error}', onRetry: vm.load);
          }
          final places = snapshot.data ?? const <Place>[];
          // ③ 빈
          if (places.isEmpty) return const EmptyView();
          // ④ 데이터
          return RefreshIndicator(
            onRefresh: () async => vm.load(),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: places.length,
              itemBuilder: (context, i) => PlaceTile(places[i]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(motionRoute(context, const PlaceFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('추가'),
      ),
    );
  }
}

/// 장소 한 줄. 하트는 ViewModel의 즐겨찾기 상태를 읽는다.
class PlaceTile extends StatelessWidget {
  const PlaceTile(this.place, {super.key});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlaceViewModel>();
    final fav = vm.isFavorite(place.id);
    return ListTile(
      // Hero: 목록의 아이콘이 상세 화면 위쪽 큰 아이콘으로 이어진다
      leading: Hero(
        tag: 'place-icon-${place.id}',
        child: CircleAvatar(child: Icon(categoryIcon(place.category))),
      ),
      title: Text(place.title),
      subtitle: Text('${place.category} · ${'★' * place.rating}'),
      trailing: IconButton(
        tooltip: fav ? '즐겨찾기 해제' : '즐겨찾기',
        icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
        color: fav ? Colors.pink : null,
        onPressed: () => vm.toggleFavorite(place.id),
      ),
      onTap: () => Navigator.of(
        context,
      ).push(motionRoute(context, PlaceDetailScreen(place: place))),
    );
  }
}
