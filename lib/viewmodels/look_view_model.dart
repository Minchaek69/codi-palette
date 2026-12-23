// 영감 ViewModel — 마음에 든 코디 사진 모음. 색은 저장할 때 한 번만 읽어 함께 보관한다.
import 'package:flutter/foundation.dart';

import '../data/look_repository.dart';
import '../data/photo_color.dart';
import '../models/look_photo.dart';

class LookViewModel extends ChangeNotifier {
  LookViewModel(this._repo) {
    load();
  }

  final LookRepository _repo;

  late Future<List<LookPhoto>> _looksFuture;
  Future<List<LookPhoto>> get looksFuture => _looksFuture;

  void load() {
    _looksFuture = _repo.fetchAll()..ignore(); // 오류는 화면이 보여 준다
    notifyListeners();
  }

  /// 사진(https · data:)을 영감으로 저장한다. 색을 못 읽어도 사진은 남긴다.
  Future<LookPhoto> add(String image, {String title = ''}) async {
    final c = await lookColorsOf(image);
    final saved = await _repo.create(
      LookPhoto(
        id: '',
        image: image,
        title: title,
        top: c?.top ?? '',
        bottom: c?.bottom ?? '',
        shoes: c?.shoes ?? '',
      ),
    );
    load();
    return saved;
  }

  /// 손으로 고친 색을 저장한다
  Future<void> update(LookPhoto look) async {
    await _repo.update(look);
    load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    load();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // 화면이 닫힌 뒤 온 응답은 알리지 않는다
  }
}
