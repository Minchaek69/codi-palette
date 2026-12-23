# 막힐 때

> [가이드 목차](README.md) | [제출 체크리스트](submission-checklist.md)

| 증상 | 원인 | 해결 |
|---|---|---|
| 에뮬레이터에서 오류 상태만 뜸 | 에뮬레이터에서 `localhost`는 PC가 아니라 에뮬레이터 자신을 가리킴 | [`lib/config.dart`](../../lib/config.dart)에서 기본값 `10.0.2.2`가 쓰이는지 확인 |
| 실기기에서 연결 안 됨 | PC 주소를 모르거나, 폰과 PC가 다른 Wi-Fi에 있거나, 방화벽이 막음 | 폰과 PC를 같은 Wi-Fi에 연결하고 PC IP 확인(macOS `ipconfig getifaddr en0`, Windows `ipconfig`), `--dart-define=API_BASE=http://<PC IP>:3000`로 실행, PC 방화벽에서 3000 포트 허용 |
| 포트 3000이 이미 사용 중 | 다른 프로그램이 이미 사용 중 | 서버는 `npx json-server@0.17.4 --watch db.json --port 3300 --host 0.0.0.0`, 앱은 `--dart-define=API_BASE=http://localhost:3300`로 실행 |
| 웹에서 요청이 막힘 (CORS) | 앱과 다른 주소의 서버로 요청 | json-server 0.17.4를 기본 설정 그대로 쓰기(CORS 허용). 다른 서버로 바꾸지 않기 |
| `npm i` 실패 | Node가 없거나 버전이 낮음 | Node LTS를 설치하고 다시 실행 |
| 테스트 실패 | 모델을 바꾸고 가짜 Repository를 고치지 않음 | `test/fakes.dart`, `memory_place_repository.dart`의 데이터도 함께 고치기 |
| 저장했는데 목록이 그대로 | 저장 후 `load()`를 부르지 않음 | `save()` 끝에서 `load()` 호출 |
| 데모 모드에서 추가한 항목이 사라짐 | 메모리에만 있는 목록이라 새로고침하면 처음 상태로 돌아감 | 정상 동작. 실제로 저장하려면 json-server로 실행 |

서버 주소 표와 실행 명령은 [가이드 목차의 "0. 시작 5단계"](README.md#0-시작-5단계-20분)에 있습니다.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
