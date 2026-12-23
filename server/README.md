# server — json-server (GET · POST · PATCH)

중간고사 `mock_server`와 같은 json-server **0.17.4**입니다. 기말에서는 **쓰기(POST/PATCH)를 씁니다.**

```bash
cd server
npm i            # 처음 한 번 (node_modules/는 git에 올리지 않음)
npm run mock     # http://localhost:3000/items
```

설치 없이 바로: `npx json-server@0.17.4 --watch db.json --port 3000 --host 0.0.0.0`
(버전을 꼭 붙이세요. 1.x는 id를 문자로 만들고 옵션이 다릅니다. 앱은 둘 다 읽긴 합니다.)

| 명령 | 하는 일 |
|---|---|
| `npm run mock` | 서버 켜기 (`--host 0.0.0.0`: 같은 Wi-Fi 실기기 접속 허용) |
| `npm run mock:slow` | 모든 응답 2초 지연 → 로딩 상태 확인 |
| `npm run reset` | `db.json`을 처음 상태(`db.seed.json`)로 되돌리기. 일정과 일기 날짜는 오늘 기준으로 맞춰집니다 |

저장하는 것: `/items`(옷 · 위시, 최애 · 입을 날 포함) · `/plans`(일정) · `/looks`(영감 사진) · `/profile`(기본 도시 · 화면 스타일) · `/diary`(코디 일기)

확인:

```bash
curl http://localhost:3000/items
curl -X POST http://localhost:3000/items -H 'Content-Type: application/json' \
  -d '{"name":"테스트 셔츠","category":"상의","hex":"#F4F4F1","warmth":1,"look":"단정"}'
curl -X PATCH http://localhost:3000/items/1 -H 'Content-Type: application/json' -d '{"note":"수정"}'
```

- 앱에서 저장하면 `db.json` 파일이 **실제로 바뀝니다.** 커밋 전에 `npm run reset`으로 되돌릴지 정하세요.
- 앱 주소 설정은 `lib/config.dart` 한 곳에서 합니다(에뮬레이터 `10.0.2.2`, 실기기 PC IP).
- 앱에서 고른 **사진(일기의 전신 사진도)이 `db.json` 안에 저장됩니다.** 내 사진이 들어간 `db.json`은 커밋하지 말고 먼저 `npm run reset`을 하세요(저장한 옷 · 일정은 지워집니다).
- 예전 `db.json`(일정이나 일기 칸이 없는 것)을 쓰고 있었다면 `npm run reset`을 한 번 해야 합니다.
- 실제 개인정보(이름·전화·학번)는 `db.json`에 넣지 않습니다.
