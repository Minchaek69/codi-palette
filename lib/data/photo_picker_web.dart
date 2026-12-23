// 웹용 — web/index.html의 codiPickPhoto()를 부른다.
import 'dart:js_interop';

@JS('codiPickPhoto')
external JSPromise<JSString?> _codiPickPhoto(bool camera);

Future<String?> pickPhoto({required bool camera}) async =>
    (await _codiPickPhoto(camera).toDart)?.toDart;
