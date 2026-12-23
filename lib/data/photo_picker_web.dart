// 웹용 — web/index.html의 codiPickPhoto()를 부른다.
import 'dart:js_interop';

@JS('codiPickPhoto')
external JSPromise<JSString?> _codiPickPhoto(bool camera, int maxSide);

Future<String?> pickPhoto({required bool camera, required int maxSide}) async =>
    (await _codiPickPhoto(camera, maxSide).toDart)?.toDart;
