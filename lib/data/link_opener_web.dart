// 웹용 — web/index.html의 codiOpenLink()를 부른다.
import 'dart:js_interop';

@JS('codiOpenLink')
external bool _codiOpenLink(String https);

Future<bool> openLink(String https) async => _codiOpenLink(https);
