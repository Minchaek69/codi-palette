// 상품 페이지 열기 — 추가 패키지 없이: 웹은 web/index.html의 함수, 폰은 MethodChannel을 쓴다.
import 'link_opener_channel.dart'
    if (dart.library.js_interop) 'link_opener_web.dart'
    as platform;

/// 브라우저(또는 그 쇼핑몰 앱)로 연다. https가 아니거나 열지 못하면 false → 화면이 주소를 복사해 준다
Future<bool> openLink(String https) async {
  final uri = Uri.tryParse(https.trim());
  if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) return false;
  // 웹은 누른 그 순간에 열어야 팝업으로 막히지 않는다 → 이 앞에서 await 하지 않는다
  return platform.openLink('$uri');
}
