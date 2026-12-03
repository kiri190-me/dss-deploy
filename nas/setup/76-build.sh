#!/bin/bash
# dss-deploy/nas/setup/76-build.sh — 일흔두째 배포 · 이미지 굽기 (2026-12-02)
#
# 🔵 **배포 회차와 파일 번호가 어긋나는 것은 이 저장소에서 원래 그렇다** —
#    73번이 예순아홉째, 74번이 일흔째, 75번이 일흔한째였다.
#
# 🔴 **NAS 에서 돌리는 스크립트가 아니다.** 개발 PC 의 **Git Bash** 에서 돈다.
#    NAS 에 접속하지 않는다. ssh 도 scp 도 한 줄 없다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **맨 먼저 — 어느 판을 왜 베꼈는가**
# ══════════════════════════════════════════════════════════════════════
#   이 파일은 **75-build.sh(일흔한째 · 2026-11-27)를 복사해 값을 고친 것**이고,
#   **RF 이슈관리를 다루는 자리는 40-build.sh(서른일곱째 · 2026-10-28)에서 되살린
#   것**이다 (2026-11-19 결정 — 「배포본은 복사하고 값만 고친다. 검사는 하나도
#   안 뺀다. diff 가 곧 검수다」).
#   🔴 **검수하는 길은 「diff 75-build.sh 76-build.sh」 와 「diff 40-build.sh
#      76-build.sh」 둘이다.**
#
#   ── 🔴 75번과 **다른 것 여섯** ───────────────────────────────────────
#        | 75번(일흔한째)          | 76번(이번)
#     집  | 하나(A/S)               | 🔴🔴 **넷**(RF이슈 · 휴가/외근 · 포털 · 개선요청)
#     굽는것| 이미지 2(앱1+도구1)    | 🔴 **이미지 7**(앱 4 + 도구 3)
#     마이그| 0건                    | 🔵 **0건** — **같다**(다섯 집 전부)
#     서브모듈| dss-core+dss-ui      | 🔵 **dss-ui 하나**(세 집) · RF이슈는 **아예 없다**
#     묶음 | 안 만든다               | 🔵 안 만든다 — **같다**
#     양식 | 넷을 함께 보냈다         | 🔵 **없다**(아래 「왜 없는가」 ③)
#
#   ── 🔴🔴 **집이 하나에서 넷이 됐다 — 그래서 달라지는 것** ────────────
#   🔴 75번은 「집이 하나라 **고리가 한 바퀴만 돌아도 티가 안 난다**」를 여러 번
#      적어 두고 관문을 남겼다. **이번 판이 그 관문이 일하는 판이다** — 고리마다
#      「몇 집을 봤는가」가 4(또는 3·7)여야 한다.
#   🔴 **집마다 정반대인 자리가 넷이다. 한 잣대로 뭉뚱그리지 마라:**
#        · drizzle/     — A/S 는 **볼륨**(이미지 안 0장) · **이 넷은 이미지 안**
#                         (휴가 5 · 포털 11 · 개선요청 4 · RF이슈 **폴더 자체가 없다**)
#        · vendor/      — 휴가는 도구에 **담고** · 포털과 개선요청은 **안 담는다**
#        · scripts/     — 휴가·포털은 도구에 **담고** · 개선요청은 **안 담는다**
#        · public/      — 포털 6개 · RF이슈 5개 · 🔴 **휴가와 개선요청은 있는데
#                         비어 보인다**(.gitkeep 한 장뿐 · ls -1 은 숨은 파일을 안 센다)
#      🔴 62번이 그 가짜 ✗ 를 냈고 69번이 고쳤다. **판정 최솟값 칸을 지우지 마라.**
#
#   ── 🔴🔴 **RF 이슈관리(dss-trouble)는 나머지 셋과 꼴이 다르다** ───────
#   ① **Next.js 가 아니다.** server.js 하나로 돌고 **package.json 이 없다.**
#      🔵 그래서 NPMCOUNT 표에 그 집이 **없다** — 대신 「package.json 이 없다」를
#         값으로 잰다(5-ㄷ). 🔴 「빠뜨린 것」이 아니다.
#   ② **도구 이미지가 없다.** 부를 npm 명령이 하나도 없어서다. Dockerfile 에
#      tools 스테이지가 **없는 것**을 값으로 잰다(5-ㄱ).
#   ③ **마이그레이션 개념이 없다.** drizzle/ 폴더가 **생기면 ✗** 다
#      (40-build.sh:275-281 에서 글자 그대로 가져왔다).
#   ④ 🔴🔴 **이미지가 날소스다.** 번들이 아니라 server.js·tools/ 가 **글자 그대로**
#      들어 있다 — 그래서 표식을 **.next 가 아니라 /app 에서** 센다(inside_check 의
#      raw 가지). 🔵 minify 를 안 타므로 번들 함정이 그 집에는 아예 없다.
#   🟢 **data/ 는 볼륨이라 안 덮인다**(/volume1/dss/rf-trouble-data). .dockerignore 가
#      data 를 막아 이미지에 안 들어간다[실측 2026-12-02]. 🔴 **trips.json 과
#      .session-secret 이 거기 있다** — 그 폴더가 사라지면 로그인한 사람이 한꺼번에 풀린다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 파일에 「왜 없는가」를 적어 두는 절 넷**
#    (75·74·73·70·68·67·65·64·63 이 그렇게 했다 — 그 글이 없으면 다음 판이
#     「원래 없는 절」로 읽고, 되살려야 할 때 아무도 되살리지 않는다)
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **A/S(RF_Service_System)가 통째로 없다.** 75번에는 REPOS·IMAGES·
#      COPYRULES·APPMARKS·TOOLMARKS·AS_KEY_FILES·시험 목록 파일 절·공용 스키마
#      (vendor/dss-core) 절 넷(3-ㄹ·3-ㅁ)·마이그레이션 **묶음** 절(4-ㅁ ·
#      migtar_inside · 「셋째 산출물」)이 있었다. 까닭: **이번 범위에 A/S 가 한 줄도
#      없다** — 2026-11-27(일흔한째)에 6.6 이 올라갔고 그 뒤로 **「안 건드리는 집」**이다.
#      🔴 A/S 가 다시 올라가는 판에서는 **75-build.sh 에서 통째로 되살려라.** 그때
#         되살릴 것은 표 몇 줄이 아니라 **절 여섯**이다:
#           · REPOS·IMAGES 에 집을 더하고 고리마다 「몇 집을 봤는가」 기대값 올리기
#           · COPYRULES 의 **as|drizzle|no**(🔴 이 넷과 **뜻이 정반대**다 — A/S 만
#             .sql 이 **볼륨**에서 돈다 · 75-build.sh:691-697)
#           · vendor/dss-core 의 핀·칸·enum 절 넷(75-build.sh:563-612 · 1482-1566)
#           · 마이그레이션 **묶음**(MIGTAR · migtar_inside · 셋째 산출물 ·
#             75-build.sh:3159-3280 · 3514-3562) — 🔴 **그 집만 묶음을 쓴다**
#           · 시험 등록의 **목록 파일 방식**(scripts/test-lists/*.txt · 대괄호를
#             별표로 적는 절까지 · 75-build.sh:2292-2496)
#           · PUBLIC_WANT 의 **as|yes|9|1**
#   ② 🔵 **재고관리(dss-inventory)도 없다** — 2026-11-26 에 0.9 가 올라갔고 그 뒤로
#      안 건드린다. 되살리는 법은 73-build.sh 에 적혀 있다(75-build.sh 의 같은 절).
#   ③ 🔵 **양식 절(75번의 8절)이 없다.** 그것은 **A/S 보고서 양식 넷**을 보내는
#      자리였고(TPLDIR · TPL_UP · TPL_KEEP · unzip 으로 병합·맞춤 재기), 이번 범위에
#      A/S 가 없으니 보낼 양식도 없다. 🔴 A/S 양식을 다시 보내는 날
#      **75-build.sh:980-1032 · 2604-2765 을 통째로** 가져와라(50-deploy.sh 가 원본이다).
#   ④ 🔴🔴 **「기능 표식을 번들에서 세어 본 수」가 이 파일에 한 줄도 없다.**
#      이 파일은 **한 번도 굽지 않았다 — 재기만 했다.** --go 가 번들 수를 **처음**
#      찍는다. 🔴 0 이 나오면 **되돌리기 전에 --verify 로 다시 재고 이 주석부터 보라.**
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 배포가 올리는 것 — 집 넷 · 한 기능 + 이름 바꾸기 둘**
#    🔵 **DB 는 한 글자도 안 바뀐다**(마이그레이션 **0건** · 다섯 집 전부)
# ══════════════════════════════════════════════════════════════════════
#   ㄱ) 🔴 **출장 일정을 밖에서 읽어 갈 수 있는 통로를 연다**(dss-trouble 3cfa01d).
#      GET /api/integration/trips 가 생겼다. 🔴 **자격은 서버 둘이 나눠 가진 글자
#      하나**(TRIPS_API_TOKEN)다 — 포털 토큰도 세션도 아니다.
#      🔴🔴 **그 줄에는 거래처가 반드시 들어 있다** — 토큰을 안 심은 서버가 통로를
#         열어 두면 그것은 「인증이 허술하다」가 아니라 **거래처 목록이 통째로
#         나가는 것**이다. 🔵 다행히 **열어 둔 채로는 안 열린다**: 토큰이 비면
#         checkToken 이 **503 not_configured** 로 막는다[실측 · tools/trips-api.js].
#   ㄴ) 🔴 **휴가 달력이 그 통로를 부른다**(dss-leave 7f3b6da).
#      못 부르면 달력에 한 줄이 서고 휴가·공휴일은 그대로 그려진다 —
#      **unreachable**(물었는데 못 받았다) · **not-configured**(주소나 자격이 없다).
#   ㄷ) 🔵 **이름 바꾸기 — 「휴가 관리」 → 「휴가/외근 관리」**(dss-leave 982020b ·
#      dss-auth cc6e8cc · dss-improvements 43e4615). 🔴 **포털 DB 의 한 줄은 코드로
#      안 바뀐다** — 76-deploy.sh 의 **--portal-name** 이 그것을 고친다.
#
#   🔵 **지운 파일이 0장이다**(네 집 전부). 새 파일은 **5장**
#      (RF이슈 2 · 휴가 3). 포털과 개선요청은 **새 파일이 0장**이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **75번의 전제 중 이번에 깨지는 것 여덟 — 하나씩 재서 뒤집었다**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **집이 넷이다**(75번은 하나). 고리마다 「몇을 봤는가」 기대값이
#      **4(저장소) · 7(이미지) · 3(도구·npm) · 6(포트)** 로 갈린다.
#      🔴 **한 수로 뭉뚱그린 자리가 하나도 없게** 표를 키로 읽는다.
#
#   ② 🔵 **마이그레이션이 0건이다**(75번과 같다). [실측 2026-12-02]
#      휴가 .sql **5**장(마지막 0004) · 포털 **11**장(0010) · 개선요청 **4**장(0003) ·
#      RF이슈 **drizzle/ 폴더가 없다**. 네 집 모두 이번 범위의 drizzle/ 변경 **0줄**.
#      🔴 **「0 이니 그 절을 빼자」가 아니다** — 기대값을 0 으로 두었다.
#      🔴🔴 **도는 자리가 A/S 와 정반대다** — 이 셋은 .sql 이 **도구 이미지 안에**
#         구워져 간다. 그래서 5절이 「이미지 안 .sql 이 **5·11·4장**」을 잰다
#         (A/S 는 **0장**이어야 했다 · 75-build.sh:3037-3043).
#
#   ③ 🔵 **서브모듈이 안 움직인다.** [실측 2026-12-02 · git ls-tree 로 기준판과
#      지금을 둘 다 쟀다] 세 집의 vendor/dss-ui 가 **1210d112 그대로**다.
#      🔵 **dss-core 가 없다** — 그것은 A/S·PO 만 쓴다.
#      🔴 **RF 이슈관리에는 .gitmodules 자체가 없다** — 3절이 그것을 값으로 잰다.
#
#   ④ 🔴 **바뀐 파일이 네 집에 흩어져 있다.** [실측 2026-12-02]
#      RF이슈 **9**(새 2 · 시험 7) · 휴가 **20**(src 10 · scripts 3 · 새 3 · 괄호 3) ·
#      포털 **18**(전부 src · 시험 12) · 개선요청 **2**(src 2 · 시험 1)
#      🔵 **지움은 네 집 다 0** — CHANGED 표의 **지움 칸만 ✗** 를 낸다.
#
#   ⑤ 🔴🔴 **기능 표식이 집마다 갈래가 다르다.**
#      · RF이슈 — **ASCII**(tripsFeed · TRIPS_FEED_PATH · /api/integration/trips)
#        🔵 그 집 이미지는 **날소스**라 minify 함정이 없다.
#        🔴 **TRIP_FIELDS 를 쓰지 마라** — 기준판에 **2건** 있다(아무것도 안 가른다).
#          🔵 곁들이로만 두었다.
#      · 휴가 — **ASCII 셋**("unreachable" · "not-configured" · /api/integration/trips)
#        + **한글 하나**(DSS 휴가/외근 관리 · 0 → 4파일 · **런타임 리터럴**)
#      · 포털 — 🔴🔴 **ASCII 표식이 하나도 없다.** 바뀐 것이 전부 한글이다
#        (휴가/외근 관리 · 0 → 18파일 38건). 🔴 **38 중 37 이 주석·시험**이고
#        **번들에 남는 런타임 리터럴은 하나뿐**이다(kinds.ts:101)[실측].
#        🔵 그래서 **도구 이미지에서 가린다** — 거기에는 38 전부가 글자 그대로 있다.
#      · 개선요청 — **한글 둘**(DSS 휴가/외근 관리 0→1 · 휴가/외근 관리 0→2).
#        🔵 앞의 것이 **런타임 리터럴**이다(service-catalog.ts:289).
#      🔴🔴 **그래서 1-ㄷ(한글이 컨테이너 안까지 글자 그대로 가는가)이 이 판에서
#         가장 중요한 절이다** — 그 절이 ✗ 면 포털과 개선요청의 기능 표식이
#         **한꺼번에 0** 으로 보인다. 🔴 **그때는 이미지가 아니라 검사가 깨진 것이다.**
#      🔵 **대조는 RF이슈·휴가의 ASCII 넷이 맡는다** — 그것이 ✓ 인데 한글만 0 이면
#         **검사 탓**이다.
#
#   ⑥ 🔴🔴 **갈래가 하나 늘었다 — gone(음성 표식).**
#      75번은 feature·keep·side 셋이었다. 이번 판은 **이름 바꾸기**가 셋이라
#      「새 글자가 들어왔는가」만으로는 **옛 글자가 남아 있는 판**을 못 가른다.
#        포털       휴가 관리        기준 18파일 → 지금 **0**
#        휴가       DSS 휴가 관리    기준  4파일 → 지금 **0**
#        개선요청   DSS 휴가 관리    기준  1파일 → 지금 **0**
#      🔴 **음성 표식은 글자를 좁게 골라야 한다** — 휴가 저장소에서 「휴가 관리」는
#         지금도 **22파일**에 있다(다른 뜻으로 쓰인 자리와 주석이다). 그래서
#         **DSS 를 붙여** 골랐다[실측]. 🔴 넓게 고르면 멀쩡한 판이 ✗ 가 된다.
#      🔵 **쉰여덟째의 교훈을 뒤집은 것이 아니다** — 거기서는 「사라진 글자」로
#         기능을 재려다 주석에 걸렸다. 여기서는 **기능 표식(새 글자)이 따로 있고**
#         음성 표식은 **곁에서 한 번 더** 가른다.
#
#   ⑦ 🔴 **뒷걸음 표식을 집마다 둘씩 두었다**(75번은 A/S 한 집에 열여덟).
#      RF이슈 cookieAttrs(4→4) · auth.cookieAttrs(req, maxAgeSec, TX_PATH)(1→1) ←
#        🔵 **40-build.sh 가 서른일곱째에 쟀던 바로 그 둘**이다. 되살렸다.
#      휴가 web_portal_approval_delegations(5→5) · web_approval_steps(4→4)
#      포털 dss.delegations.write(4→4) · approval_mail_kinds(3→3) ·
#           notification_dismissals(6→6)
#      개선요청 SERVICE_CATALOG(2→2) · improvement_requests(6→6)
#      🔴 **뒷걸음이 0 이면 진짜 결함이다.**
#
#   ⑧ 🔴 **도구를 왜 굽는가 — 집마다 값으로 가렸다**(5-ㄹ).
#      · 포털 — 🔴 **ㄷ 가 걸린다**: src/lib/notifications/merge.ts 가 바뀌었고
#        **check:notify 가 그 소스로 돈다**(71번이 같은 까닭으로 도구 6 을 구웠다).
#        🔵 그 길에 @dss/ui 가 없다[실측 · check-notifications.ts → gather·sources ·
#           merge.ts 의 import 는 ./sources 하나뿐] — 그래서 vendor 를 안 담아도 산다.
#      · 휴가 — **ㄱ 이 걸린다**: npm 명령이 **32 → 33**(test:trips). 🔵 그 하나는
#        운영에서 부르는 명령이 아니다 — 🔴 **그래도 굽는다**(41번이 Missing script
#        로 데인 뒤의 규율이고, ㄴ 도 14장으로 걸린다).
#      · 개선요청 — **ㄴ 만 걸린다**(2장). 🔵 운영에서 그 이미지로 도는 명령은
#        db:migrate 하나이고 이번에 올릴 것이 없다. 🔴 **그래도 굽는다** — 도구가
#        옛 몸통으로 남으면 다음 판의 「기준」이 흐려진다.
#      · RF이슈 — **도구 이미지가 없다**(위 ②).
#
# ── 돌리는 법 (개발 PC · PowerShell 에서 Git Bash 를 부른다) ──────────
#     cd "C:/Users/희만/Desktop/Development/dss-deploy/nas/setup"
#     & "C:\Program Files\Git\bin\bash.exe" ./76-build.sh --check
#     & "C:\Program Files\Git\bin\bash.exe" ./76-build.sh --go
#
#   🔴 **bash.exe 만 치면 WSL 이 잡힌다**(2026-11-04 에 걸렸다). 단서는 로그의
#      뿌리 경로가 **/mnt/c/…** 인 것이다 — 0절이 값으로 잰다.
#   🔴 **스크립트에 건네는 경로에는 역슬래시를 쓰지 않는다.**
#
#   둘째 인자로 산출물을 둘 폴더를 바꿀 수 있다(기본값은 Development/_images-76):
#     & "C:\Program Files\Git\bin\bash.exe" ./76-build.sh --go "/d/배포본/_images-76"
#
#   🔴 **docker build 와 docker save 는 이 스크립트가 직접 친다.** 대화 세션의
#      명령 분류기가 그 둘을 막으므로, **사람이 이 파일을 돌려야** 한다.
#
# ── 이번에 굽는 것 — **이미지 일곱.** 묶음은 **안 만든다** ────────────
#     ① RF이슈 앱   dss-rf-trouble:0.3 → dss-rf-trouble:0.4   커밋 1  🔵 **날소스**
#     ② 휴가 앱     dss-leave:0.5      → dss-leave:0.6        커밋 2
#     ③ 휴가 도구   dss-leave-tools:3  → dss-leave-tools:4    🔴 --target tools
#     ④ 포털 앱     dss-auth:2.3       → dss-auth:2.4         커밋 1
#     ⑤ 포털 도구   dss-auth-tools:6   → dss-auth-tools:7     🔴 --target tools
#     ⑥ 개선요청 앱 dss-improvements:0.5 → dss-improvements:0.6  커밋 1
#     ⑦ 개선요청도구 dss-improvements-tools:2 → dss-improvements-tools:3  🔴 --target tools
#   🔵 **묶음 없음** — 네 집 다 올릴 .sql 이 0건이고, 셋은 .sql 이 **이미지 안**에서 돈다.
#   🔴 **나머지 여섯 집은 안 굽는다** — A/S · 재고 · PO · 게시판 · 계측기 ·
#      통합 승인함은 이번 범위에 한 줄도 없다.
#
# ── 🔴 태그 번호를 **지어내지 않았다** ────────────────────────────────
#   [실측 2026-12-02] nas/setup 의 **76번을 뺀 글롭**([0-9][0-9]-*.sh)을 훑어
#   가장 큰 값을 값으로 확인했다:
#     dss-rf-trouble **0.3**(40번) · dss-leave **0.5** · dss-leave-tools **3**(62번) ·
#     dss-auth **2.3** · dss-auth-tools **6**(71번) · dss-improvements **0.5**(36번) ·
#     dss-improvements-tools **2**(12~29번)
#   🔴 **자기 자신을 세면 늘 「이미 최신」이 된다** — 글롭에서 이 판을 빼라.
#
# ── 🔴 모드 셋 ────────────────────────────────────────────────────────
#   --verify 🔴 **이미 구운 일곱을 다시 재기만 한다.** docker build 도 docker save 도
#            한 줄 안 돌린다. 🔴 6절의 기대값이 **뒤집힌다** — 태그가 **있어야** 한다.
#   --check  재기만 한다. 아무것도 굽지 않고 아무 파일도 만들지 않는다(폴더도).
#   --go     --check 를 **먼저 그대로 돌리고**, 하나라도 ✗ 나 ? 가 있으면 멈춘다.
#            전부 ✓ 일 때만 **일곱을 굽고** tar 로 뽑고 **이미지 안을 센다.**
#   🔵 세 모드가 **같은 함수**로 잰다(check_all · inside_check). 두 벌로 적으면 어긋난다.
#
# ── 🔴 ✓ / ✗ / ? 로 센다 ───────────────────────────────────────────────
#   ✓ 재서 맞았다   ✗ 재서 틀렸다   ? **못 쟀다**
#   🔴 ? 를 통과로 세지 않는다. 하나라도 있으면 **종료 코드 1** 이다.
#
# ── 🔴 tar 크기를 **두 번** 견준다 ────────────────────────────────────
#   ① **지난 판 tar 와** 견준다. 🔴 **개선요청 둘은 지난 판 바이트가 이 저장소
#      어디에도 안 적혀 있다**[실측 · README·setup 전수] — 그 둘만 **none** 이라
#      ①번을 건너뛴다. 🔵 0 을 기대값으로 쓰면 「차이 무한%」로 **가짜 ✗** 가 난다.
#   ② **그 이미지 자신과** 견준다(containerd 면 90~110% · 고전 저장소면 10~45%).
#   🔴 **tar 지문은 'docker image inspect' 의 .Id 와 맞대지 않는다.** 맞댈 상대는
#      **빌드 로그의 'exporting config sha256:'** 이다.
#
# ── 🔴 이 환경의 함정 (36~75-build.sh 에서 그대로 가져온 처방) ────────
#   ① **경로에 한글이 있다.** 모든 경로를 큰따옴표로 감싸고 저장소 자리를
#      이 파일의 자리에서 계산한다(SCRIPT_DIR → DEV).
#   ② 🔴 **tar 가 C: 를 원격 호스트로 읽는다.** to_unix() 가 C:/… 를 /c/… 로 바꾸고,
#      docker save 는 작업 폴더로 **들어가서 상대경로**로 쓴다.
#   ③ 🔵 docker build 는 개발 서버를 안 내려도 된다(.dockerignore 가 .next 를 막는다).
#      🔴 **RF이슈만 다르다** — 그 집 .dockerignore 에는 .next 줄이 **없다**.
#      Next 가 아니라 .next 폴더 자체가 없기 때문이다[실측] — 5-ㄴ 이 그 집만 **예외**로 센다.
#   ④ 🔴🔴 **한글이 기능 표식이다**(포털·개선요청). 1-ㄷ 절을 **절대 빼지 마라.**
#   ⑤ 🔵 **이번 범위에는 괄호가 3장 있다**(휴가의 (internal)·(public)). 대괄호는 **0장**.
#      🔴 목록을 넘기는 길은 **here 문서 + while read** 와 **grep -Fx** 로만 썼고,
#      컨테이너 안에서도 **set -f** 로 글롭을 끈다. **잣대 두 장**(괄호가 든 경로)을
#      넣어 그 길이 살아 있는지 잰다.
#   ⑥ 🔴 **grep -c 는 센 값이 0 일 때 종료 코드 1 을 낸다.** 뒤에 「|| echo ?」 를
#      달면 **하필 바라던 0 에서만** 값이 "0 ?" 가 된다. 「$( … || true )」 로 받는다.
#   ⑦ 🔴 **tar | grep -q 를 if 에 바로 물리지 않는다.** 🔵 이번 판은 묶음을 안 읽는다.
#   ⑧ 🔴 **CRLF.** 줄 전체로 맞대는 검사는 **읽자마자 tr -d 로 \r 를 걷은 뒤** 맞댄다.
#   ⑨ 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 목록을 읽는 자리는 **읽은 줄 수를
#      함께 받아** 너무 적으면 ✗ 로 세고, **없는 경로 하나를 일부러 함께 묻는다.**
#   ⑩ 🔴 **bash 의 $(( )) 는 0 으로 시작하는 수를 8진수로 읽는다** — 0004·0010·0011 을
#      셈에 넣지 않는다. 번호는 **글자로** 적어 두고 글자로 맞댄다.
#   ⑪ 🔴🔴 **Git Bash 가 docker.exe 에 넘기는 「/ 로 시작하고 빈칸 없는」 인자를
#      윈도우 경로로 번역한다.** [실측 2026-11-18] 그것 하나로 **가짜 ✗ 일곱**이 났다.
#      🔴🔴 **이번 판은 그 함정의 과녁이 실제로 있다** — 기능 표식
#      **/api/integration/trips** 가 바로 그 꼴이다(/ 로 시작하고 빈칸이 없다).
#      처방 셋을 **다 쓴다**: dockr() 로 **docker 를 부를 때만** 끄고 · **그것이 정말
#      꺼졌는지 값으로 재고**(1-ㄴ 이 그 표식 자신으로 한 번 더 잰다) · 경로는 상대로 넘긴다.
#      🔴 **전역 export 로 끄면 git 이 깨진다 — 실제로 깨뜨려 봤다**(✗ 스물한 개).
#   ⑫ 🔴 **stdin 을 빨아들이는 명령을 고리 안에서 부르면 고리가 한 바퀴만 돈다.**
#      **-i 를 떼고**, **함수 정의에 </dev/null 을 붙인다.** 🔴 그리고 **「몇 개를
#      봤는가」를 고리마다 세어 끝에서 단언한다.** 🔵 **이번 판은 집이 넷이라 그
#      결함이 바로 드러난다** — 75번이 남겨 둔 관문이 일하는 판이다.
#   ⑬ 🔴 **기대값이 틀릴 확률이 배포만큼 높다.** ✗ 가지마다 doubt() 가 「검사를
#      먼저 의심하라」를 찍는다. ✓ 쪽 오판은 **영영 안 드러난다.**
#
# ── 🔴 bash -n 이 못 잡는 셋 — 이 파일에는 없다 ──────────────────────
#   ① 큰따옴표 안의 백틱 → 이 파일에는 백틱이 **한 개도 없다.**
#   ② 읽기 전용 자리의 콜론-꺾쇠 → **한 군데도 없다.** 빈 파일은 touch, 폴더는 mkdir.
#   ③ grep -c 의 종료 코드 → 전부 **$( … || true )** 로 받는다.
#   🔴 19·20·21번에는 ①②가 아직 남아 있다. **거기서 베껴 오지 마라.**
# ══════════════════════════════════════════════════════════════════════
set -uo pipefail

# ══════════════════════════════════════════════════════════════════════
# 🔴 **Git Bash 가 /app/… 을 C:/Program Files/Git/app/… 으로 바꾼다** (함정 ⑪)
# ══════════════════════════════════════════════════════════════════════
#   🔴 **전역 export 로 끄지 않는다** — git 이 깨진다. docker 를 부르는 자리에만 붙인다.
dockr() { MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' docker "$@" </dev/null; }
# 🔵 </dev/null 은 함정 ⑫ 의 처방이다. docker run 은 -i 가 없으면 stdin 을 안 읽지만,
#    나중에 누가 -i 를 되살려도 **고리가 살아남게** 함수 정의에 붙여 둔다.

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DEV=${DSS_DEV:-$(cd "$SCRIPT_DIR/../../.." && pwd)}

PASS=0; FAIL=0; UNK=0
ok()   { PASS=$((PASS+1)); printf '  ✓ %s\n' "$1"; }
bad()  { FAIL=$((FAIL+1)); printf '  ✗ %s\n' "$1"; }
unk()  { UNK=$((UNK+1));   printf '  ? %s — 못 쟀다 (%s)\n' "$1" "$2"; }
note() { printf '  ⚠️ %s\n' "$1"; }
say()  { printf '    %s\n' "$1"; }
step() { printf '\n%s\n' "── $1"; }
doubt() { say "🔵 ✗ 가 났으면 **검사 자신을 먼저 의심하세요** — 이 줄의 기대값이"
          say "   어디서 왔는지는 이 파일 머리말에 적혀 있습니다."; }

isnum() { case "${1:-}" in (''|*[!0-9]*) return 1;; (*) return 0;; esac; }

# 🔴 C:\… 또는 C:/… 를 /c/… 로. tar 는 드라이브 문자를 원격 호스트로 읽는다.
to_unix() { # 1 경로
  local p=${1//\\//}
  case "$p" in
    [A-Za-z]:/*) p=/$(printf '%s' "${p%%:*}" | tr 'A-Z' 'a-z')${p#?:} ;;
  esac
  printf '%s' "$p"
}

tar_name() { printf '%s.tar' "$(printf '%s' "$1" | tr ':' '-')"; }

# tar 안 manifest.json 의 Config 지문 (39~75-build.sh 의 것을 글자 그대로)
tar_config_id() { # 1 tar
  tar -xOf "$1" manifest.json 2>/dev/null \
    | tr ',' '\n' | grep -o 'blobs/sha256/[0-9a-f]\{64\}' | head -1 \
    | sed 's|blobs/sha256/|sha256:|'
}

# 두 수의 차이가 몇 퍼센트인가 (정수). 0 으로 나누지 않는다.
pct_diff() { # 1 새값 2 옛값
  local a b d
  a=$1; b=$2
  isnum "$a" || return 1
  isnum "$b" || return 1
  [ "$b" -gt 0 ] || return 1
  if [ "$a" -ge "$b" ]; then d=$((a - b)); else d=$((b - a)); fi
  printf '%s' $((d * 100 / b))
}

# package.json 의 scripts 블록 **안**만 센다.
count_scripts() { # stdin = package.json
  awk '
    /^  "scripts": \{/ { inb = 1; next }
    inb && /^  \}/      { inb = 0 }
    inb && /^    "/     { n++ }
    END { print n + 0 }
  '
}

# 🔴 **포털 전용** — package.json 의 「test」 줄에 **나열된 경로 수**를 센다.
#    🔴 **71-build.sh:386-388 에서 되살렸다.** 75번에는 포털이 없어 이 함수가
#       통째로 빠져 있었다. 🔴 이 집의 시험 등록 방식은 **그 한 줄**이다 —
#       A/S 의 목록 파일 방식이나 재고의 글롭 방식으로 착각해 빼면 그 집의
#       시험 등록이 **아무 검사도 안 받는다.**
count_test_paths() { # stdin = package.json
  grep '"test"' | grep -o 'src/[A-Za-z0-9_./-]*\.test\.tsx\?' | wc -l | tr -d ' '
}

# ══════════════════════════════════════════════════════════════════════
# ══ 이번 판의 값 — 한자리에 모아 둔다 ═════════════════════════════════
# ══════════════════════════════════════════════════════════════════════
#
# ══ 🔴🔴 **이번 범위의 값은 여기 한자리에만 적는다** ══════════════════
#   아래 세 표(REPOS · CHANGED · NPMCOUNT)가 **이번 범위를 말하는 유일한 자리**다.
#   🔴 **같은 수를 다른 데 손으로 적지 마라** — 범위가 늘면 여기만 고치면 되게.
#   🔵 **끝 SHA 는 어디에도 안 적는다** — 늘 main 을 본다(git 이 그때그때 센다).
#
# ── 🔴 저장소 **넷** ──────────────────────────────────────────────────
#   열쇠|폴더|사람이 부르는 이름|기준 SHA|기준→main 커밋 수|개발 포트|public 이 있나
#   🔴 기준 SHA 의 출처 — **README.md:871-884 의 기준 SHA 표**이고 **실측으로 다시
#      확인했다**(git cat-file · git log):
#      trouble      c3da85d  서른일곱째(40번)가 올린 마지막 커밋 — 0.3
#      leave        a2037b7  쉰여덟째(62번)가 올린 마지막 커밋 — 0.5
#      auth         808d496  일흔한째 직전(71번)이 올린 마지막 커밋 — 2.3
#      improvements 38fc0ef  서른넷째(36번)가 올린 마지막 커밋 — 0.5
#   🔵 **public 칸이 넷 다 yes 다** — 🔴 다만 **휴가와 개선요청은 비어 보인다**
#      (.gitkeep 한 장뿐). 그 판정은 PUBLIC_WANT 의 **넷째 칸**이 한다.
#   🔴 **차례가 뜻을 갖는다** — 76-deploy.sh 의 SITES 가 **이 차례대로** 갈아 끼운다.
#      RF이슈를 먼저(통로를 여는 쪽) · 휴가를 그다음(그 통로를 부르는 쪽) ·
#      **포털을 맨 마지막**(내려가 있는 동안 일곱 사이트의 로그인이 멈춘다).
REPOS='
trouble|dss-trouble|RF이슈관리|c3da85d|1|7331|yes
leave|dss-leave|휴가외근관리|a2037b7|2|3700|yes
improvements|dss-improvements|개선요청|38fc0ef|1|3500|yes
auth|dss-auth|통합로그인포털|808d496|1|3100|yes
'
REPOS_WANT=4
# 🔵 DB 는 dss-pg-app(5442) · dss-pg-auth(5444)가 개발 PC 에 떠 있다. 🔴 **끄지
#    않는다** — 이 파일은 DB 에 한 번도 안 붙는다(개발 PC 에서는 운영 DB 를 못 본다).
DB_PORTS='5442 5444'
# 🔴 7-ㄴ 의 관문이 보는 수 — 저장소 4 + DB 2 = **6**.
PORTS_WANT=6

# ── 🔴 굽는 **일곱** ──────────────────────────────────────────────────
#   열쇠|저장소폴더|새 태그|타깃|지난판 tar 이름|지난판 tar 바이트|엄함
#   🔴 **타깃 세 가지다**: -(Next runner) · raw(RF이슈 — 단일 스테이지 날소스) ·
#      tools(도구). 🔴 **raw 와 - 는 docker build 에서는 같고**(--target 을 안 준다)
#      **inside_check 에서는 완전히 다르다** — 그 집은 .next 가 아예 없다.
#   🔵 엄함: strict = 25% 넘으면 ✗ · loose = 25% ⚠️ · 60% 넘으면 ✗ · none = 건너뛴다
#   🔴 **개선요청 둘만 none 이다** — 지난 판 tar 바이트가 **이 저장소 어디에도 안
#      적혀 있다**[실측 2026-12-02 · README·nas/setup 전수 grep]. 36번(2026-10-23)은
#      TARS 표가 없던 옛 꼴이고, improvements-tools:2 는 12~29번 시절이다.
#      🔴 **0 을 적지 마라** — 「차이 무한%」로 **가짜 ✗** 가 난다.
#      🔵 **이번에 구운 바이트를 README 에 적어 두면 다음 판이 strict 로 올릴 수 있다.**
#   🔴 나머지 다섯은 strict 다 — [실측] 네 집 다 package-lock.json 이 **한 줄도
#      안 바뀌었다**(5-ㄷ 가 값으로 잰다).
IMAGES='
trouble|dss-trouble|dss-rf-trouble:0.4|raw|dss-rf-trouble-0.3.tar|63245312|strict
leave|dss-leave|dss-leave:0.6|-|dss-leave-0.5.tar|75225088|strict
leavetools|dss-leave|dss-leave-tools:4|tools|dss-leave-tools-3.tar|190283776|strict
improvements|dss-improvements|dss-improvements:0.6|-|dss-improvements-0.5.tar|0|none
improvementstools|dss-improvements|dss-improvements-tools:3|tools|dss-improvements-tools-2.tar|0|none
auth|dss-auth|dss-auth:2.4|-|dss-auth-2.3.tar|113710592|strict
authtools|dss-auth|dss-auth-tools:7|tools|dss-auth-tools-6.tar|212413952|strict
'
HOWMANY=7
# 🔴 **태그 번호를 지어내지 않았다.** 읽은 자리:
#    dss-rf-trouble:0.3            → 40-build.sh:145 · 40-deploy.sh:114
#    dss-leave:0.5 · tools:3       → 62-deploy.sh:222 · 238
#    dss-auth:2.3 · tools:6        → 71-deploy.sh:265 · 276
#    dss-improvements:0.5          → 36-deploy.sh:38
#    dss-improvements-tools:2      → 12~29-deploy.sh
#    지난판 바이트 63245312        → 40-deploy.sh:123
#                 75225088 · 190283776 → 62-deploy.sh:317-318
#                 113710592 · 212413952 → 71-deploy.sh:386-387

# ── 🔴🔴 마이그레이션 — **네 집 전부 0건이다** ───────────────────────
#   열쇠|저장소 .sql 수|마지막 번호|생기면 안 되는 다음 번호|도는 자리
#   🔴🔴 **도는 자리가 A/S 와 정반대다** — A/S 만 **볼륨**이고 이 셋은 **이미지**다.
#      그래서 5절이 「도구 이미지 안에 .sql 이 **5·11·4장**」을 잰다(A/S 는 0장이었다).
#      🔴 한 잣대로 뭉뚱그리면 **둘 중 하나가 반드시 가짜 ✗** 가 된다.
#   🔴 번호는 **글자로** 적어 글자로 맞댄다 — $(( )) 는 0 으로 시작하는 수를
#      8진수로 읽는다.
#   🔵 **RF이슈는 이 표에 없다** — drizzle/ 폴더 자체가 없는 것이 전제다(4-ㅁ).
MIGS='
leave|5|0004|0005|image
improvements|4|0003|0004|image
auth|11|0010|0011|image
'
MIGS_WANT=3
# 🔴 이번 범위의 drizzle/ 변경은 네 집 다 **0줄**이다[실측 2026-12-02].
MIG_DIFF_WANT=0
# 🔵 **운영이 지금 들고 있어야 하는 수** — 개발 PC 에서는 못 잰다. 76-deploy.sh 가
#    DB 에 물어 확인하고, **바뀌었으면 거기서 멈춘다.**
PROD_MIGS_NOTE='A/S 135 · 재고 28 · 휴가 5 · 포털 11 · 계측기 3 · 개선요청 4 — **여섯 다 안 움직인다**'

# ══ 🔴 마이그레이션 안전 잣대 — 62·66·71·74·75번에서 글자 그대로 가져왔다 ══
#   🔴 **잣대가 죽어 있으면 「지우는 문장 0줄」이 아무것도 안 재는 ✓ 가 된다.**
#      그래서 4-ㄱ 이 표본 **여덟**으로 **잣대부터** 잰다.
#   🔴🔴 **이번 판은 잴 .sql 이 0장이다. 그래도 표본 여덟을 하나도 안 뺐다** —
#      여기서 재는 것은 **잣대 자신**이지 이번 범위가 아니다.
DESTRUCTIVE_RE='DROP[[:space:]]+(TABLE|COLUMN|SCHEMA)|TRUNCATE|DELETE[[:space:]]+FROM'
SQL_COMMENT_RE='^[[:space:]]*--'
MIG_DROP_WANT=0

# ══ 🔵 서브모듈 — **dss-ui 하나. 세 집. 안 움직인다** ═════════════════
#   [실측 2026-12-02 · git submodule status 와 git ls-tree 로 기준판·지금을 둘 다 쟀다]
#   🔵 **dss-core 가 없다** — 그것은 A/S·PO 만 쓴다(75번의 3-ㄹ·3-ㅁ 절이 그것이었다).
#   🔴 **RF 이슈관리에는 .gitmodules 자체가 없다** — 3-ㄹ 이 그것을 값으로 잰다.
#      그 집은 외부 패키지가 0개이고 vendor 도 없다(Dockerfile 머리말).
UI_PIN=1210d112f3d7d142942fa1811262dadaed293425
#   열쇠|서브모듈이 있나(yes|no)
SUBS='
trouble|no
leave|yes
improvements|yes
auth|yes
'
SUBS_WANT=4
SUBS_YES_WANT=3
# 🔴 **핀만 보면 빈 서브모듈도 통과한다** — 안의 파일과 그 안의 글자를 함께 본다.
UI_KEEP_FILE=src/index.ts
UI_KEEP_A=notification-bell
UI_KEEP_B=service-menu
UI_MIN_FILES=4

# ══ 🔴 바뀐 파일 수 — [실측 2026-12-02] ═══════════════════════════════
#   열쇠|전체|src/|scripts/|drizzle/|vendor+.gitmodules|새 파일|지운 파일|괄호|대괄호|시험
#   🔵 **지운 파일 칸만 ✗ 를 낸다** — 나머지는 ⚠️ 다(사람이 하나 더 밀 수 있다).
#   🔵 **지움이 네 집 다 0 이다.**
#   🔴 **RF이슈의 src/ 와 scripts/ 가 0 인 것이 맞다** — 그 집은 server.js 와 tools/ 로
#      돈다. 🔴 **그 집의 「시험 7」은 tools/*.test.**js** 다**(.ts 가 아니다) —
#      그래서 이 표를 읽는 쪽의 정규식이 **\.test\.(tsx?|js)$** 다.
#   🔴 **휴가의 「시험 0」도 맞다** — 그 집 시험은 **scripts/test-*.ts** 라
#      *.test.ts 꼴이 아니다. 그 집 등록은 5-ㅇ 이 **따로** 잰다.
#   🔵 **괄호가 3장**(휴가의 (internal)·(public)) · **대괄호는 0장**이다.
CHANGED='
trouble|9|0|0|0|0|2|0|0|0|7
leave|20|10|3|0|0|3|0|3|0|0
improvements|2|2|0|0|0|0|0|0|0|1
auth|18|18|0|0|0|0|0|0|0|12
'
CHANGED_WANT=4

# ══ 🔴 npm 명령 수 — [실측 2026-12-02] ════════════════════════════════
#   열쇠|기준|지금
#   🔴 「안 걸린다」도 **값으로 잰다.** 바뀌었는데 안 적어 두면 다음 판이 그 거짓을
#      근거로 「안 구워도 된다」를 꺼낸다(41번이 Missing script 로 데였다).
#   🔴🔴 **RF이슈가 이 표에 없다 — package.json 이 아예 없기 때문이다.**
#      🔴 「빠뜨린 것」이 아니다. 5-ㄷ 이 **「없다」를 값으로** 잰다.
#   🔴 **휴가가 32 → 33 으로 는다**(test:trips) — ㄱ 잣대가 걸리는 유일한 집이다.
NPMCOUNT='
leave|32|33
improvements|11|11
auth|26|26
'
NPMCOUNT_WANT=3

# ══ 🔴 **도구를 굽는 까닭** — 값으로 가린다 ═══════════════════════════
#   🔴🔴 **정규식을 | 로 나누는 표에 넣지 않는다 — 정규식 안에 | 가 들어 있다.**
#      [실측 2026-11-25 · 73번의 첫 --go] IFS='|' read 가 정규식을 토막 내어
#      grep 이 죽고 수가 **?** 가 됐다. 🔵 **정규식은 스칼라로 두고** 표에는
#      **열쇠와 기대 수만** 둔다.
#   🔴🔴 **집마다 담는 것이 다르다. 베끼지 마라:**
#      · 휴가       src · scripts · vendor · drizzle · 설정 셋
#      · 포털       src · scripts · drizzle · 설정 셋   (🔴 **vendor 를 안 담는다**)
#      · 개선요청   src · drizzle · 설정 셋             (🔴 **scripts 도 vendor 도 안 담는다**)
#      · RF이슈     🔵 도구가 없다 — 여기 수는 **앱 이미지가 담는 것**이다
#                   (server.js · tools/ · public/)
TROUBLE_PAYLOAD_RE='^(server\.js|tools/|public/)'
LEAVE_PAYLOAD_RE='^(src/|scripts/|vendor/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
AUTH_PAYLOAD_RE='^(src/|scripts/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
IMP_PAYLOAD_RE='^(src/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
payload_re() { # 1 집 열쇠
  case "$1" in
    trouble)      printf '%s' "$TROUBLE_PAYLOAD_RE" ;;
    leave)        printf '%s' "$LEAVE_PAYLOAD_RE" ;;
    auth)         printf '%s' "$AUTH_PAYLOAD_RE" ;;
    improvements) printf '%s' "$IMP_PAYLOAD_RE" ;;
  esac
}
TOOLS_PAYLOAD='
trouble|9
leave|14
improvements|2
auth|18
'
TOOLS_PAYLOAD_WANT=4
# 🔴 **잣대가 살아 있는가를 표본으로 먼저 잰다** — 이것이 있었으면 73번의 그 결함이
#    첫 --check 에서 잡혔다. 🔴 **RF이슈는 담기는 길이 달라 표본도 달라야 한다.**
PAYLOAD_PROBE_HIT='src/lib/x.ts'
PAYLOAD_PROBE_MISS='docs/x.md'
TROUBLE_PROBE_HIT='tools/x.js'
TROUBLE_PROBE_MISS='docs/x.md'

# ══ 🔴 Dockerfile 이 담는 길 — **집마다 정반대인 줄이 셋** ════════════
#   열쇠|정규식|있어야 하나(yes/no)|사람이 읽을 말
#   🔴🔴 **drizzle 줄의 기대값이 yes 다** — 이 셋은 .sql 이 **이미지 안**에서 돈다.
#      🔴 **A/S 는 그 줄이 no 였다**(볼륨이 정본 · 75-build.sh:695). **한 줄로 베끼면
#      둘 중 하나가 반드시 가짜 ✗** 가 된다(62-build.sh:34-35 의 경고).
#   🔴 **vendor 줄은 휴가만 yes 다.** 포털·개선요청은 **안 담는다**[실측].
#      🔵 포털이 안 담아도 사는 까닭: 도구가 타는 길(check:notify → check-notifications.ts
#         → gather·sources·merge)에 **@dss/ui 가 한 줄도 없다**[실측 2026-12-02].
#      🔴 **그 집 Dockerfile 주석은 「vendor/ 서브모듈이 없다」고 적고 있는데 지금은
#         .gitmodules 에 dss-ui 가 있다** — 주석이 낡았다(고치는 것은 그 저장소의 일이다).
#   🔴 **scripts 줄은 개선요청만 no 다.**
#   🔵 **RF이슈는 꼴이 아예 다르다** — COPY 가 셋(server.js · tools · public)이고
#      **tools 스테이지가 없다.** 그 「없음」을 값으로 잰다.
COPYRULES='
trouble|^COPY .*server\.js|yes|RF이슈 이미지가 server.js 를 담는다
trouble|^COPY .*tools \./tools|yes|🔴 RF이슈 이미지가 tools/ 를 담는다 — 바뀐 8장이 전부 여기다
trouble|^COPY .*public \./public|yes|RF이슈 이미지가 public/ 를 담는다
trouble|^FROM .* AS tools|no|🔴 RF이슈에는 **도구 스테이지가 없다** — 부를 npm 명령이 없다
leave|^COPY .*src \./src|yes|휴가 도구가 src/ 를 담는다 — 바뀐 10장이 여기다
leave|^COPY .*scripts \./scripts|yes|휴가 도구가 scripts/ 를 담는다 (seed:ranks 가 거기 있다)
leave|^COPY .*vendor \./vendor|yes|🔴 휴가 도구는 vendor/ 를 **담는다** — 포털·개선요청과 **정반대**다
leave|^COPY .*drizzle \./drizzle|yes|🔴 휴가 도구는 drizzle/ 을 **담는다** — A/S 와 **정반대**다(볼륨이 아니다)
improvements|^COPY .*src \./src|yes|개선요청 도구가 src/ 를 담는다 — 바뀐 2장이 여기다
improvements|^COPY .*drizzle \./drizzle|yes|🔴 개선요청 도구는 drizzle/ 을 **담는다**
improvements|^COPY .*scripts \./scripts|no|🔴 개선요청 도구는 scripts/ 를 **안 담는다** — 휴가·포털과 다르다
improvements|^COPY .*vendor \./vendor|no|🔴 개선요청 도구는 vendor/ 를 **안 담는다**
auth|^COPY .*src \./src|yes|포털 도구가 src/ 를 담는다 — 바뀐 18장이 전부 여기다
auth|^COPY .*scripts \./scripts|yes|포털 도구가 scripts/ 를 담는다 (비상구와 db:purge 가 거기 있다)
auth|^COPY .*drizzle \./drizzle|yes|🔴 포털 도구는 drizzle/ 을 **담는다**
auth|^COPY .*vendor \./vendor|no|🔴 포털 도구는 vendor/ 를 **안 담는다** — 휴가와 **정반대**다
'
COPYRULES_WANT=16

# ══ 🔴 앱 이미지에서 쓸 표식 ══════════════════════════════════════════
#   열쇠|갈래(feature|gone|keep|side)|글자|사람이 읽을 말
#   🔴 feature = 기준 0 → 지금 1 이상이어야 한다
#      gone    = 🔴 기준 1 이상 → 지금 **0** 이어야 한다(이름을 바꾼 판이다)
#      keep    = 기준에도 지금에도 1 이상(뒷걸음을 재는 자리)
#      side    = 🔵 **판정에 안 쓴다.** 값만 찍는다.
#   🔴 **공백이 든 표식과 한글이 있다** — 이 표는 tr -d ' ' 로 읽지 않고
#      **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴 **표식에 | 가 든 것은 하나도 없다**[값으로 확인].
#
#   🔴🔴 **아래 수는 전부 「소스에서 센 값」이다 — 번들 수가 아니다.**
#      🔴 --go 가 번들 수를 **처음** 찍는다.
#      🔵 **RF이슈만 다르다** — 그 집 이미지는 **날소스**라 소스 수와 이미지 수가
#         **같아야 한다**(minify 가 없다). 그래서 그 집은 번들 함정이 아예 없다.
#   🔴🔴 **포털의 기능 표식은 한글 하나뿐이고 번들에는 1건만 남는다**(kinds.ts:101).
#      나머지 37 은 주석·시험이라 번들에서 지워진다 — 🔴 **그래서 「합이 1 이상」으로만
#      잰다.** 그 집의 진짜 판정은 **도구 이미지**가 한다(TOOLMARKS).
APPMARKS='
trouble|feature|tripsFeed|🔵 **ASCII** · 통로 함수 이름 (3cfa01d) — 기준 0 → 지금 3파일(24건)
trouble|feature|TRIPS_FEED_PATH|🔵 **ASCII** · 통로 주소 상수 — 기준 0 → 지금 3파일(6건)
trouble|feature|/api/integration/trips|🔵 **ASCII** · 통로 주소 글자 — 기준 0 → 지금 2파일(3건) · 🔴 **함정 ⑪ 의 과녁이다**
trouble|side|TRIP_FIELDS|🔵 곁들이 — 🔴 **기준판에 2건 있다. 판정에 쓰지 마라**(아무것도 안 가른다)
trouble|keep|cookieAttrs|서른일곱째(40번)가 올린 쿠키 함수 — 기준 4 → 지금 4파일
trouble|keep|auth.cookieAttrs(req, maxAgeSec, TX_PATH)|40-build.sh 가 쟀던 그 줄 — 기준 1 → 지금 1파일
leave|feature|"unreachable"|🔵 **ASCII** · 못 받았을 때의 상태 글자 (7f3b6da) — 기준 0 → 지금 2파일
leave|feature|"not-configured"|🔵 **ASCII** · 못 물을 때의 상태 글자 — 기준 0 → 지금 2파일
leave|feature|/api/integration/trips|🔵 **ASCII** · 부르는 주소 — 기준 0 → 지금 2파일
leave|feature|DSS 휴가/외근 관리|🔴 **한글** · 새 이름 (982020b) — 기준 0 → 지금 4파일 · **런타임 리터럴**
leave|gone|DSS 휴가 관리|🔴 **음성** · 옛 이름 — 기준 4파일 → 지금 **0**
leave|keep|web_portal_approval_delegations|쉰여덟째가 올린 표 이름 — 기준 5 → 지금 5파일
leave|keep|web_approval_steps|쉰여덟째가 올린 표 이름 — 기준 4 → 지금 4파일
improvements|feature|DSS 휴가/외근 관리|🔴 **한글** · 새 이름 (43e4615) — 기준 0 → 지금 1파일 · **런타임 리터럴**
improvements|feature|휴가/외근 관리|🔴 **한글** · 같은 커밋의 짧은 꼴 — 기준 0 → 지금 2파일
improvements|gone|DSS 휴가 관리|🔴 **음성** · 옛 이름 — 기준 1파일 → 지금 **0**
improvements|side|SERVICE_CATALOG|🔵 곁들이 — 🔴 **export 이름이다**(service-catalog.ts:134). [실측 2026-12-02 · 구운 dss-improvements:0.6] 번들 **0 / 0**. 🔴 **판정에 쓰지 마라**
improvements|keep|dss-rf-trouble|🔵 **문자열 리터럴**(key: "dss-rf-trouble" · service-catalog.ts:305) — 기준 2 → 지금 2파일
improvements|keep|improvement_requests|🔵 **문자열 리터럴**(pgTable 의 표 이름) — 기준 6 → 지금 6파일 · 실측 번들 server 2
auth|feature|휴가/외근 관리|🔴 **한글** · 새 이름 (cc6e8cc) — 기준 0 → 지금 18파일(38건) · 🔴 **번들에는 1건뿐**
auth|gone|휴가 관리|🔴 **음성** · 옛 이름 — 기준 18파일 → 지금 **0**
auth|side|TONE_COUNT|🔵 곁들이 — 일흔한째의 **export 이름**. 기준 2 → 지금 2파일. 🔴 판정에 안 쓴다(웹팩이 줄인다)
auth|keep|dss.delegations.write|쉰여덟째가 올린 권한 열쇠 — 기준 4 → 지금 4파일
auth|keep|approval_mail_kinds|결재 메일 갈래 — 기준 3 → 지금 3파일
auth|keep|notification_dismissals|종 지움 표 이름 — 기준 6 → 지금 6파일
'
# 🔴 기능 10 + 음성 3 + 뒷걸음 9 + 곁들이 3 = **25**
#   🔴🔴 **2026-12-02 첫 --go 에서 ✗ 하나가 났고 그 자리를 여기서 고쳤다.**
#      [실측 · 구운 dss-improvements:0.6] SERVICE_CATALOG 가 번들에서 **0 / 0** 이었다.
#      까닭은 이 표 머리말이 **이미 적어 둔 그 함정**이다 — 그 글자는
#      service-catalog.ts:134 의 **export 이름**이고, 그것이 나오는 파일 둘 중 하나는
#      .test.ts(번들에 안 들어간다)라 **번들에 남을 자리가 export 이름 하나뿐**이었다.
#      🔴 웹팩이 production 에서 그것을 줄인다(mangleExports).
#      🟢 **같은 이미지의 옆줄이 그것을 증명했다** — 같은 꼴인 TONE_COUNT(포털)도
#         번들 **0 / 0** 인데, 그것은 처음부터 **side** 라 ✗ 가 안 났다.
#      🔵 **고친 방식**: SERVICE_CATALOG 를 **지우지 않고 side 로 내렸다**(다음 판이
#         「그때 번들에 남았나」를 이 로그에서 읽는다). 그 자리에 **문자열 리터럴**
#         dss-rf-trouble 을 넣었다.
#      🔴 **표식을 고를 때 글자의 「꼴」을 먼저 보라** — 뜻이 아니라 꼴이 판정을 가른다.
MARKS_WANT=25
MARKS_FEATURE_WANT=10
MARKS_GONE_WANT=3
MARKS_KEEP_WANT=9
MARKS_SIDE_WANT=3
# 🔴 **집마다 번들에서 판정에 쓰는 표식 수가 다르다** — 한 수로 뭉뚱그리면
#    셋 중 하나가 늘 ✗ 다. (기능 + 음성 + 뒷걸음. 곁들이는 안 센다)
#    열쇠|그 집에서 판정에 쓰는 표식 수
MARKS_JUDGE='
trouble|5
leave|7
improvements|5
auth|5
'
MARKS_JUDGE_WANT=4

# ══ 🔴🔴 **한글 표식 — 넷이다. 이 판에서 가장 중요한 절** ═════════════
#   🔴 **70→71→72→73→74→75 로 내려온 절이다.** 🔴🔴 **이 판은 그중에서도 제일
#      중요하다** — 포털과 개선요청의 **기능 표식이 전부 한글**이라, 경계가 깨지면
#      그 두 집이 **한꺼번에 ✗** 가 된다.
#   🔵 길은 「보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다」다.
#      🔴 8진 이스케이프로 우회하지 않았다 — 백슬래시 한 겹이 조용히 삼켜지는
#         함정이 이 PC 에 적혀 있어 **그 길이 더 위험**하다.
#   🔵 **넷이 두 쌍이다** — 「DSS」가 붙은 것과 안 붙은 것 · 「/외근」이 든 것과
#      안 든 것. 🔴 **한 쌍만 재면 「우연히 한 글자만 통과」를 못 가른다.**
#   [실측 2026-12-02 · 개발 PC] 보낼 바이트 수:
#     [휴가/외근 관리] **20** · [DSS 휴가/외근 관리] **24** ·
#     [휴가 관리] **13** · [DSS 휴가 관리] **17**
KO_MARKS='
휴가/외근 관리
DSS 휴가/외근 관리
휴가 관리
DSS 휴가 관리
'
KO_MARKS_WANT=4

# ══ 🔴🔴 도구 이미지에서 쓸 표식 — **다섯 (세 집을 다 가린다)** ═══════
#   열쇠|표식|그 표식이 있어야 하는 파일|기준 줄 수|지금 줄 수
#   🔴 도구 이미지에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탄다 —
#      번들에서 「없다」가 「코드가 없다」와 같은 말이 아니므로 여기서 한 번 더 가른다.
#   🔴🔴 **포털은 여기가 진짜 판정 자리다** — 번들에는 1건뿐이지만 도구에는 38건이
#      그대로 있다. 🔵 그중 **런타임 리터럴이 든 kinds.ts** 와 **주석만 든 sources.ts**
#      를 **둘 다** 묻는다 — 한쪽만 재면 「주석만 바뀐 판」과 못 가른다.
#   🔴 **다섯 다 기준판에도 있던 파일**이다[실측 2026-12-02 · git cat-file] — 새로
#      생긴 파일을 과녁으로 삼으면 「기준 0줄」이 **파일이 없어서 0** 인 것이라
#      아무것도 안 가른다(새 파일 다섯은 KEY_FILES 가 [ -f ] 로 묻는다).
#   🔵 **RF이슈는 이 표에 없다** — 도구 이미지가 없다. 그 집의 같은 일은 **앱
#      이미지의 raw 가지**가 한다(inside_check).
TOOLMARKS='
leavetools|TRIPS_API_BASE_URL|src/lib/env.ts|0|1
leavetools|DSS 휴가/외근 관리|src/app/layout.tsx|0|1
improvementstools|DSS 휴가/외근 관리|src/lib/domain/service-catalog.ts|0|1
authtools|휴가/외근 관리|src/lib/approvals/kinds.ts|0|1
authtools|휴가/외근 관리|src/lib/notifications/sources.ts|0|2
'
TOOLMARKS_WANT=5
# 🔴 도구 이미지 **하나가** 몇 개를 돌아야 하는가 — 고리가 한 바퀴만 돌면 잡힌다.
#    열쇠|그 이미지에서 돌 표식 수
TOOLMARKS_PER='
leavetools|2
improvementstools|1
authtools|2
'
TOOLMARKS_PER_WANT=3
# 🔴 그 표식이 가리키는 **짝 파일** — 이번에 생긴 새 파일 다섯이다.
#    열쇠|파일
#    🔵 과녁(옛 파일)이 「새 글자가 들어왔는가」를, 짝이 「**새 파일이 담겼는가**」를 잰다.
#    🔴 포털과 개선요청은 **새 파일이 0장**이라 이 표에 줄이 없다 — 그것이 맞다.
TOOLMARK_PAIRS='
trouble|tools/trips-api.js
trouble|tools/trips-api.test.js
leavetools|src/lib/trips/client.ts
leavetools|src/lib/trips/feed.ts
leavetools|scripts/test-trips.ts
'
TOOLMARK_PAIRS_WANT=5

# ══ 🔴 public/ 기대값 — **집마다 다르다** ═════════════════════════════
#   열쇠|폴더가 있나(yes|no)|이미지 안 파일 수(참고)|**판정에 쓰는 최솟값**
#   🔴🔴 **넷째 칸을 지우지 마라.** 73번이 그 칸을 만든 까닭은 **재고의 public/ 이
#      있는데 비어 보여서**다(.gitkeep 한 장뿐 · ls -1 은 숨은 파일을 안 센다).
#      🔴🔴 **이번 판에는 그런 집이 둘이다**(휴가 · 개선요청)[실측 2026-12-02 ·
#      ls -1 은 0 · ls -1a 는 3]. 포털 잣대(6개)를 거기 들이대면 **멀쩡한 이미지가 ✗** 다
#      (62번이 그 가짜 ✗ 를 냈고 69번이 고쳤다).
PUBLIC_WANT='
trouble|yes|5|1
leave|yes|0|0
improvements|yes|0|0
auth|yes|6|1
'
PUBLIC_WANT_N=4

# ══ 🔴 **핵심 파일 표본** — 이미지가 담고 있어야 한다 ═════════════════
#   🔴 **휴가의 끝 두 장이 글롭 잣대다**:
#        src/app/(internal)/page.tsx       ← 괄호
#        src/app/(public)/login/page.tsx   ← 괄호
#      🔴 그 둘은 「바뀌었는가」를 재는 것이 **아니다** — **목록을 넘기는 길이
#         끊겼는가**를 재는 잣대다. 끊기면 그 둘이 **먼저** no 로 떨어진다.
#      🔵 **이번 범위에 대괄호는 0장이다** — 75번의 [id] 잣대를 가져올 실물이 없다.
#         🔴 대괄호가 든 경로가 생기는 판에서는 **75-build.sh:890-903 의 꼴로** 넣어라.
#   🔴 **없는 경로 하나를 함께 묻는다** — 「무조건 yes」인 검사인지 가른다.
PROBE_MISS=src/__dss_probe_no_such_file__.ts
TROUBLE_KEY_FILES='
server.js
tools/trips-api.js
tools/trips-api.test.js
tools/auth.js
tools/sso.js
tools/portal.js
public/index.html
'
TROUBLE_KEY_FILES_WANT=7
LEAVE_KEY_FILES='
src/lib/trips/client.ts
src/lib/trips/feed.ts
src/lib/env.ts
src/components/AppHeader.tsx
src/app/layout.tsx
scripts/test-trips.ts
drizzle/0004_approval_history_indexes.sql
vendor/dss-ui/src/index.ts
src/app/(internal)/page.tsx
src/app/(public)/login/page.tsx
'
LEAVE_KEY_FILES_WANT=10
IMP_KEY_FILES='
src/lib/domain/service-catalog.ts
src/lib/domain/service-catalog.test.ts
drizzle/0003_sad_valkyrie.sql
scripts/test-lists/unit.txt
'
IMP_KEY_FILES_WANT=4
AUTH_KEY_FILES='
src/lib/approvals/kinds.ts
src/lib/notifications/sources.ts
src/lib/notifications/merge.ts
src/lib/approvals/screen-inbox.ts
scripts/check-notifications.ts
drizzle/0010_giant_victor_mancha.sql
'
AUTH_KEY_FILES_WANT=6
# 🔴 개선요청 도구는 scripts/ 를 **안 담는다** — 위 IMP_KEY_FILES 의 unit.txt 는
#    **작업본에서만** 묻는다(이미지 안에서는 안 묻는다). 아래가 그것을 가른다.
IMP_IMG_KEY_FILES='
src/lib/domain/service-catalog.ts
src/lib/domain/service-catalog.test.ts
drizzle/0003_sad_valkyrie.sql
'
IMP_IMG_KEY_FILES_WANT=3

# ══ 🔴🔴 시험 등록 — **집마다 방식이 넷 다 다르다** ══════════════════
#   🔴 **한 집의 방식을 다른 집에 베끼면 그 집의 시험 등록이 아무 검사도 안 받는다.**
#     · RF이슈  **시험 파일 머리말의 명령 줄**이 곧 등록이다(설정 파일이 없다).
#     · 휴가    **package.json 의 test:* 줄**이 scripts/test-*.ts 를 하나씩 가리킨다.
#     · 포털    **package.json 의 test 한 줄에 경로를 나열**한다(71번에서 되살렸다).
#     · 개선요청 **목록 파일**(scripts/test-lists/unit.txt) — 적어야 돈다.
#   🔴 그 파일들은 **CRLF** 라 \r 를 걷고 -Fx 로 줄 전체를 맞댄다.
#
# ── RF이슈 — 시험 파일 수와 머리말 명령
TROUBLE_TEST_GLOB='tools/*.test.js'
TROUBLE_TESTS_WAS=6
TROUBLE_TESTS_WANT=7
TROUBLE_NEW_TEST=tools/trips-api.test.js
# ── 휴가 — scripts/test-*.ts 수 == package.json 의 "test: 줄 수
LEAVE_TESTS_WAS=19
LEAVE_TESTS_WANT=20
LEAVE_NEW_TEST=scripts/test-trips.ts
# ── 포털 — test 줄의 경로 수 == src 안 *.test.ts 수
AUTH_TESTPATHS_WAS=64
AUTH_TESTPATHS_WANT=64
# ── 개선요청 — 목록 파일
IMP_TESTLIST=scripts/test-lists/unit.txt
IMP_TESTLIST_LINES_WAS=40
IMP_TESTLIST_LINES_WANT=40
IMP_TESTLIST_MIN=20
IMP_KEEP_TEST=src/lib/domain/service-catalog.test.ts

MODE=${1:---check}
OUTARG=${2:-}
if [ -n "$OUTARG" ]; then OUT=$(to_unix "$OUTARG"); else OUT="$DEV/_images-76"; fi
# 🔴🔴 **묶음을 안 만든다** — 네 집 다 올릴 .sql 이 0건이고, 셋은 .sql 이 **이미지
#    안**에서 돈다(A/S 만 볼륨이다). 🔴 그래도 **산출물 폴더에 옛 묶음이 섞여 있지
#    않은지**는 잰다 — 사람이 「보낼 것이 여덟인 줄」 알고 옛 판을 올린 적이 있다.
MIGTAR="$OUT/as-migrations.tar.gz"

case "$MODE" in
  --check|--go|--verify) ;;
  *) printf '쓰는 법: %s [--check|--go|--verify] [산출물폴더]\n' "$0"; exit 2 ;;
esac

printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' " 76-build.sh — 일흔두째 배포 · 이미지 굽기 ($MODE)"
printf '%s\n' "   저장소 뿌리 : $DEV"
printf '%s\n' "   산출물 자리 : $OUT"
printf '%s\n' "   굽는 것     : 이미지 $HOWMANY (앱 4 + 도구 3) · 🔵 **묶음은 안 만든다**"
printf '%s\n' "   집          : 🔴 **넷** (RF이슈 · 휴가/외근 · 개선요청 · 포털)"
printf '%s\n' "   마이그레이션: 🔵 **0건** (휴가 5 · 포털 11 · 개선요청 4 **그대로** · RF이슈는 DB 가 없다)"
printf '%s\n' "   서브모듈    : 🔵 dss-ui ${UI_PIN:0:8} **셋 다 그대로** (🔴 RF이슈는 .gitmodules 가 없다)"
printf '%s\n' "   🔴🔴 **포털·개선요청의 기능 표식이 한글이다** — 1-ㄷ 절이 ✗ 면 이미지가"
printf '%s\n' "        아니라 **검사가 깨진 것**입니다."
printf '%s\n' "══════════════════════════════════════════════════════════════"

# ══ 표를 읽는 길 ══════════════════════════════════════════════════════
#   🔴 **공백이 든 표(COPYRULES·APPMARKS)는 tr -d ' ' 로 읽지 않는다** — 말이 뭉개진다.
rows_of() { printf '%s\n' "$1" | grep -v '^[[:space:]]*$'; }
field() { printf '%s' "$1" | cut -d'|' -f"$2"; }
row_by_key() { # 1 표 2 열쇠
  rows_of "$1" | while IFS= read -r r; do
    [ "$(field "$r" 1)" = "$2" ] && printf '%s' "$r"
  done
}
repo_dir()  { printf '%s/%s' "$DEV" "$(field "$(row_by_key "$REPOS" "$1")" 2)"; }
repo_name() { field "$(row_by_key "$REPOS" "$1")" 3; }
repo_base() { field "$(row_by_key "$REPOS" "$1")" 4; }
# 🔴 도구 열쇠(leavetools)에서 저장소 열쇠(leave)를 뽑는다.
repo_key_of() { printf '%s' "${1%tools}"; }

# 🔴🔴 **표식을 세는 뿌리가 집마다 다르다** — RF이슈에는 src/ 가 **없다.**
#    그 집에서 src 를 보면 **늘 0** 이 나와 기능 표식 셋이 한꺼번에 ✗ 가 된다.
mark_root() { # 1 집 열쇠
  case "$1" in
    trouble) printf '%s' 'server.js tools public' ;;
    *)       printf '%s' 'src' ;;
  esac
}
# 「기준 SHA 때 그 글자가 든 파일 수」 — 🔴 pathspec 에 글롭이 든 경로를 안 넘긴다.
#    🔴 $4 를 일부러 따옴표 없이 쓴다(여러 경로로 쪼개져야 한다).
mark_was() { # 1 저장소 2 기준SHA 3 글자 4 뿌리
  git -C "$1" grep -lF -- "$3" "$2" -- $4 2>/dev/null </dev/null | wc -l | tr -d ' '
}
mark_now() { # 1 저장소 2 글자 3 뿌리
  ( cd "$1" 2>/dev/null && grep -rlF -- "$2" $3 2>/dev/null | wc -l | tr -d ' ' )
}

# 🔴 **자주 쓰는 자리는 여기서 한 번 계산한다** — check_all 안에서만 잡으면
#    --verify 가 그 함수를 건너뛰는 날 빈 값으로 돈다(아무것도 안 재는 ✓).
TRD="$DEV/dss-trouble"
LVD="$DEV/dss-leave"
IMD="$DEV/dss-improvements"
AUD="$DEV/dss-auth"

# ══════════════════════════════════════════════════════════════════════
check_all() {
PASS=0; FAIL=0; UNK=0

# ── 0. 🔴 Git Bash 인가 (WSL 이면 ✗ 가 흩어져 난다) ──────────────────
step "0. 🔴 Git Bash 에서 도는가 — WSL 이면 여기서 멈춘다"
say "뿌리 경로: $DEV"
case "$DEV" in
  /mnt/*)
    bad "🔴 **WSL 에서 돌고 있다**(뿌리가 /mnt/ 로 시작한다) — 여기서 구우면 유령 diff 가 난다"
    say "    → PowerShell 에서 이렇게 부르세요:"
    say "       & \"C:\\Program Files\\Git\\bin\\bash.exe\" ./76-build.sh $MODE"
    ;;
  /[a-z]/*)
    ok "Git Bash 다 (뿌리가 /c/ 꼴이다)"
    ;;
  *)
    unk "셸 갈래" "뿌리가 /mnt/ 도 /c/ 도 아니다 — $DEV"
    ;;
esac
u=$(uname -s 2>/dev/null)
say "uname -s: ${u:-못 읽음}"
case "${u:-}" in
  MINGW*|MSYS*) ok "uname 도 Git Bash 를 가리킨다 ($u)" ;;
  Linux)        bad "uname 이 Linux 다 — **WSL 이다**" ;;
  *)            note "uname 이 ${u:-못 읽음} 다 — 사람이 보세요" ;;
esac

# ── 1. 도커가 도는가 ──────────────────────────────────────────────────
step "1. 도커가 도는가"
if docker version --format '{{.Server.Version}}' >/dev/null 2>&1; then
  v=$(docker version --format '{{.Server.Version}}' 2>/dev/null)
  ok "도커가 돈다 (서버 ${v:-판 못 읽음})"
else
  bad "도커가 안 돈다 — Docker Desktop 을 켜세요"
fi

# ── 1-ㄴ. 🔴 **경로 번역이 정말 꺼졌는가** — 값으로 잰다 (함정 ⑪) ────
#   🔴 이 절이 없어서 쉰여덟째의 첫 굽기에 **가짜 ✗ 일곱**이 났다.
#   🔴🔴 **이번 판은 그 함정의 과녁이 실제로 있다** — 기능 표식
#      **/api/integration/trips** 가 「/ 로 시작하고 빈칸이 없는」 그 꼴이다.
#      그래서 **그 글자 자신으로 한 번 더** 잰다.
say ""
say "── 1-ㄴ. 🔴 Git Bash 의 경로 번역이 꺼졌는가 (MSYS_NO_PATHCONV)"
PROBE_IMG=""
PROBEIMG_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  PROBEIMG_SEEN=$((PROBEIMG_SEEN+1))
  t=$(field "$r" 3)
  if [ -z "${PROBE_IMG:-}" ] && docker image inspect "$t" >/dev/null 2>&1; then PROBE_IMG=$t; fi
  t2=$(field "$r" 5); t2=$(printf '%s' "${t2%.tar}" | sed 's/-\([0-9][0-9.]*\)$/:\1/')
  if [ -z "${PROBE_IMG:-}" ] && docker image inspect "$t2" >/dev/null 2>&1; then PROBE_IMG=$t2; fi
done <<ENDPROBEIMG
$(rows_of "$IMAGES")
ENDPROBEIMG
say "잴 후보로 본 줄 ${PROBEIMG_SEEN}개 (기대 $HOWMANY)"
if [ "$PROBEIMG_SEEN" != "$HOWMANY" ]; then
  bad "IMAGES 표를 ${PROBEIMG_SEEN}줄만 읽었다 — ${HOWMANY}줄을 기대했다. 표가 깨졌다"
fi
if [ -z "${PROBE_IMG:-}" ]; then
  unk "경로 번역" "잴 이미지가 하나도 없다 — 옛 판도 새 판도 이 PC 에 없다"
  say "      🔴 **이 줄이 ? 면 아래 이미지 안 검사를 믿지 마세요.**"
else
  say "재는 데 쓴 이미지: $PROBE_IMG"
  PATHCONV_OK=0
  v=$(dockr run --rm -e DSSPROBE="/app/dss-pathconv-probe" --entrypoint sh "$PROBE_IMG" -c 'printf "%s" "$DSSPROBE"' 2>/dev/null | tr -d '\r')
  say "넘긴 값 [/app/dss-pathconv-probe] → 컨테이너가 받은 값 [${v:-못 읽음}]"
  if [ "${v:-}" = "/app/dss-pathconv-probe" ]; then
    PATHCONV_OK=1
    ok "경로 번역이 **꺼져 있다** (아래 이미지 안 검사를 믿을 수 있다)"
  elif [ -z "${v:-}" ]; then
    unk "경로 번역" "컨테이너에서 값을 못 받았다"
  else
    bad "🔴 경로 번역이 **살아 있다** — 받은 값이 [${v}] 다"
    say "      🔴 이대로 두면 아래의 표식·파일 검사가 **가짜 ✗** 를 냅니다."
    say "      → PowerShell 에서 Git Bash 로 부르세요(이 파일 머리말의 돌리는 법)."
    say "      → 그래도 안 꺼지면 이 파일 맨 위의 dockr() 줄을 보세요."
  fi
  # 🔴🔴 **이번 판의 실제 과녁으로 한 번 더** — 위가 ✓ 여도 이것이 ✗ 면
  #    기능 표식 하나가 통째로 거짓이 된다.
  v2=$(dockr run --rm -e DSSPROBE="/api/integration/trips" --entrypoint sh "$PROBE_IMG" -c 'printf "%s" "$DSSPROBE"' 2>/dev/null | tr -d '\r')
  say "넘긴 값 [/api/integration/trips] → 받은 값 [${v2:-못 읽음}]  (🔴 **이번 판의 기능 표식 자신이다**)"
  if [ "${v2:-}" = "/api/integration/trips" ]; then
    ok "기능 표식 [/api/integration/trips] 가 **글자 그대로 건너간다**"
  else
    bad "🔴 기능 표식이 경계에서 **달라졌다** — 받은 값 [${v2:-못 읽음}]"
    say "      🔴 그 표식의 0 은 **이미지 탓이 아닙니다.** 되돌리지 마세요."
    doubt
  fi
fi

# ── 1-ㄷ. 🔴🔴 **한글이 컨테이너 경계를 글자 그대로 건너가는가** ─────
#   🔴🔴 **이 판에서 가장 중요한 절이다** — 포털과 개선요청의 **기능 표식이 전부
#      한글**이다. 경계가 깨지면 그 두 집이 **한꺼번에 ✗** 가 된다.
say ""
say "── 1-ㄷ. 🔴🔴 **한글이 컨테이너 안까지 글자 그대로 가는가** (기능 표식이 한글이다)"
say "🔴 이 줄이 ✗ 면 **이미지가 아니라 검사가 깨진 것**입니다 — 아래 한글 표식의"
say "   0 을 결함으로 읽지 마세요."
say "🔵 **대조는 ASCII 쪽이 맡습니다** — RF이슈·휴가의 ASCII 표식 넷이 ✓ 인데"
say "   **한글만 0** 이면 그것 자체가 「한글 grep 이 안 되는 것」이라는 증거입니다."
if [ -z "${PROBE_IMG:-}" ]; then
  unk "한글 경계" "잴 이미지가 없다 (1-ㄴ 과 같은 까닭)"
else
  KO_SEEN=0; KO_OK=0
  ko_probe() { # 1 글자
    local hb v got cb
    KO_SEEN=$((KO_SEEN+1))
    hb=$(printf '%s' "$1" | wc -c | tr -d ' ')
    v=$(dockr run --rm -e DSSKO="$1" --entrypoint sh "$PROBE_IMG" -c \
      'printf "%s|%s\n" "$DSSKO" "$(printf "%s" "$DSSKO" | wc -c | tr -d " ")"' 2>/dev/null | tr -d '\r')
    got=$(printf '%s' "$v" | cut -d'|' -f1)
    cb=$(printf '%s' "$v" | cut -d'|' -f2)
    printf '      보낸 [%s] %s바이트 → 받은 [%s] %s바이트\n' "$1" "$hb" "${got:-못 읽음}" "${cb:-?}"
    if [ "${got:-}" = "$1" ] && [ "${cb:-x}" = "$hb" ]; then
      KO_OK=$((KO_OK+1))
    else
      bad "한글이 경계에서 **달라졌다** — 받은 [${got:-못 읽음}] ${cb:-?}바이트 (보낸 ${hb}바이트)"
      say "      🔴 **이미지를 의심하지 마세요.** 로케일이나 인자 전달이 깨진 것입니다."
      doubt
    fi
  }
  while IFS= read -r km; do
    [ -n "$km" ] || continue
    ko_probe "$km"
  done <<ENDKO
$(rows_of "$KO_MARKS")
ENDKO
  say "본 한글 ${KO_SEEN}개 · 그대로 건너간 것 ${KO_OK}개 (기대 $KO_MARKS_WANT · $KO_MARKS_WANT)"
  if [ "$KO_SEEN" = "$KO_MARKS_WANT" ] && [ "$KO_OK" = "$KO_MARKS_WANT" ]; then
    ok "한글 ${KO_MARKS_WANT}개가 **컨테이너까지 글자 그대로 간다** (번들의 0 을 결함으로 읽어도 된다)"
    say "      🔵 [실측 2026-12-02 · 개발 PC] 보낸 바이트: [휴가/외근 관리] 20 ·"
    say "         [DSS 휴가/외근 관리] 24 · [휴가 관리] 13 · [DSS 휴가 관리] 17."
    say "      🔵 **넷이 두 쌍입니다** — DSS 가 붙은 것과 아닌 것 · /외근 이 든 것과"
    say "         아닌 것. 한 쌍만 재면 「우연히 한 글자만 통과」를 못 가릅니다."
  else
    bad "본 것 ${KO_SEEN} · 그대로인 것 ${KO_OK} 다 — ${KO_MARKS_WANT} 를 기대했다"
    say "      🔴 **아래 한글 표식의 ✗ 는 전부 이 줄의 결과입니다.** 이미지를 되돌리지 마세요."
  fi
fi

# ── 2. 🔴 저장소 **넷** ───────────────────────────────────────────────
step "2. 🔴 저장소 **넷** — 깨끗한가 · 올라가 있나 · 범위가 맞나"
say "🔴 구운 이미지는 **그때 그 작업 폴더의 사진**입니다. 커밋 안 된 줄이 섞이면"
say "   나중에 같은 이미지를 다시 못 만듭니다."
say "🔵 **75번은 집이 하나라 고리가 한 바퀴였습니다** — 🔴 **이번이 그 관문이 일하는"
say "   판입니다.** 고리가 끊기면 끝의 단언에서 바로 드러납니다."
REPO_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  RK=$(field "$r" 1); RD="$DEV/$(field "$r" 2)"; RN=$(field "$r" 3)
  RB=$(field "$r" 4); RC=$(field "$r" 5)
  REPO_SEEN=$((REPO_SEEN+1))
  printf '\n    ── %s (%s)\n' "$RN" "$RD"
  if [ ! -d "$RD/.git" ]; then
    bad "$RN — 저장소가 없다 ($RD)"
    continue
  fi
  br=$(git -C "$RD" rev-parse --abbrev-ref HEAD 2>/dev/null)
  [ "$br" = "main" ] && ok "$RN 가지가 main 이다" || bad "$RN 가지가 ${br:-못 읽음} 다 — main 이어야 한다"
  dirty=$(git -C "$RD" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  if [ "${dirty:-1}" = "0" ]; then ok "$RN 미커밋 0줄"
  else
    bad "$RN 에 미커밋이 ${dirty}줄 있다 — 굽기 전에 정리하세요"
    git -C "$RD" status --porcelain=v1 2>/dev/null | head -8 | sed 's/^/        /'
  fi
  h=$(git -C "$RD" rev-parse --short HEAD 2>/dev/null)
  o=$(git -C "$RD" rev-parse --short origin/main 2>/dev/null)
  say "HEAD $h · origin/main ${o:-없음}"
  if [ -n "${o:-}" ] && [ "$h" = "$o" ]; then
    ok "$RN main == origin/main (올라가 있다)"
  else
    ab=$(git -C "$RD" rev-list --left-right --count main...origin/main 2>/dev/null)
    bad "$RN main 과 origin/main 이 다르다 (왼쪽=안 올린 것 오른쪽=안 받은 것: ${ab:-못 읽음})"
    say "      🔴 **「미푸시 0」은 받았다는 뜻이 아닙니다** — 오른쪽 수도 보세요."
  fi
  if git -C "$RD" cat-file -e "$RB^{commit}" 2>/dev/null; then
    n=$(git -C "$RD" rev-list --count "$RB..main" 2>/dev/null)
    say "기준 $RB..main 커밋 ${n:-못 읽음}개 (적어 둔 값 $RC)"
    git -C "$RD" log --oneline "$RB..main" 2>/dev/null | head -12 | sed 's/^/        /'
    if [ "${n:-x}" = "$RC" ]; then
      ok "$RN 범위가 적어 둔 것과 같다 ($RC 커밋)"
    else
      note "$RN 커밋이 ${n:-?}개다 — $RC 을 적어 두었다. **사람이 보세요**"
      say "      🔵 ⚠️ 로만 셉니다 — 그 사이에 하나 더 밀었을 수 있습니다."
      say "      🔴 **표식·파일 수 기대값이 전부 그 범위에서 나온 값**입니다 —"
      say "         5-ㅁ 이 함께 어긋나면 **거기서 멈추고 사람에게 알리세요.**"
      say "      🔴🔴 **drizzle/ 이 함께 어긋나면 더 크게 멈추세요** — 이 판은"
      say "         **마이그레이션 0건**을 전제로 쓰였고, 한 장이 더 밀리면 그 집의"
      say "         **도구 이미지 안 .sql 수와 기대값이 통째로 틀립니다**(4-ㄴ 이 잡습니다)."
    fi
  else
    bad "$RN 기준 SHA $RB 가 이 저장소에 없다 — 표가 틀렸다"
  fi
done <<ENDREPO
$(rows_of "$REPOS")
ENDREPO
say ""
[ "$REPO_SEEN" = "$REPOS_WANT" ] && ok "저장소 ${REPOS_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "저장소를 ${REPO_SEEN}곳만 봤다 — ${REPOS_WANT}곳을 기대했다. REPOS 표가 깨졌다"

# ── 3. 🔴 서브모듈 — **dss-ui 하나 · 세 집 · 안 움직인다** ────────────
step "3. 🔴 서브모듈 — **dss-ui 가 세 집에서 안 움직인다**(RF이슈는 아예 없다)"
say "🔵 **75번은 dss-core 와 dss-ui 둘이었습니다** — 이 판에는 **dss-core 가 없습니다**"
say "   (그것은 A/S·PO 만 씁니다). 🔴 되살리는 법은 머리말의 「왜 없는가」 ① 에 있습니다."
say "🔴 **핀 글자가 맞아도 안이 비어 있을 수 있습니다** — 3-ㄷ 이 안의 파일과"
say "   그 안의 글자를 값으로 셉니다."
say ""
say "── 3-ㄱ. 핀 값 — 🔴 **셋 다 ${UI_PIN:0:8} 그대로여야 한다**"
pin_of() { git -C "$1" submodule status "$2" 2>/dev/null </dev/null | awk '{print $1}' | tr -d '+-'; }
SUB_SEEN=0; SUB_OK=0; SUB_YES=0
while IFS='|' read -r SK SHAS; do
  [ -n "${SK:-}" ] || continue
  SUB_SEEN=$((SUB_SEEN+1))
  RD=$(repo_dir "$SK"); RN=$(repo_name "$SK")
  if [ "$SHAS" = "no" ]; then
    # 🔴 **40-build.sh 의 꼴을 되살렸다** — 「없는 것이 정상」을 값으로 못 박는다.
    if [ -f "$RD/.gitmodules" ]; then
      bad "$RN 에 .gitmodules 가 **생겼다** — 이 집은 서브모듈이 없는 것이 전제였다. 멈추고 알릴 것"
      doubt
    else
      SUB_OK=$((SUB_OK+1))
      ok "$RN 에 .gitmodules 가 **없다** (외부 패키지도 vendor 도 없는 집 — 전제 그대로)"
    fi
    continue
  fi
  SUB_YES=$((SUB_YES+1))
  p=$(pin_of "$RD" vendor/dss-ui)
  b=$(git -C "$RD" ls-tree "$(repo_base "$SK")" vendor/dss-ui 2>/dev/null | awk '{print $3}')
  printf '      %-12s 지금 핀 %s · 기준판 핀 %s\n' "$RN" "${p:-못 읽음}" "${b:-못 읽음}"
  if [ -z "${p:-}" ]; then
    bad "$RN 의 vendor/dss-ui 포인터를 못 읽었다 — 서브모듈이 없거나 init 이 안 됐다"
  elif [ "$p" = "$UI_PIN" ] && [ "${b:-x}" = "$UI_PIN" ]; then
    SUB_OK=$((SUB_OK+1))
    ok "$RN vendor/dss-ui = ${UI_PIN:0:8} — **기준판과 같다**(안 움직였다)"
  elif [ "$p" != "$UI_PIN" ]; then
    bad "$RN 의 핀이 ${p:0:8} 다 — ${UI_PIN:0:8} 을 기대했다 (🔴 **이 배포본의 전제가 깨졌다**)"
    doubt
  else
    bad "$RN 의 기준판 핀이 ${b:-못 읽음} 다 — 그러면 「안 움직였다」가 아무것도 안 가른다"
    doubt
  fi
done <<ENDSUB
$(rows_of "$SUBS")
ENDSUB
say "본 집 ${SUB_SEEN} · 맞는 집 ${SUB_OK} · 서브모듈이 있는 집 ${SUB_YES} (기대 $SUBS_WANT · $SUBS_WANT · $SUBS_YES_WANT)"
if [ "$SUB_SEEN" = "$SUBS_WANT" ] && [ "$SUB_OK" = "$SUBS_WANT" ] && [ "$SUB_YES" = "$SUBS_YES_WANT" ]; then
  ok "서브모듈 상태를 ${SUBS_WANT}집에서 다 봤다 (표본이 비지 않았다)"
else
  bad "본 집 ${SUB_SEEN} · 맞는 집 ${SUB_OK} · 있는 집 ${SUB_YES} 다 — $SUBS_WANT · $SUBS_WANT · $SUBS_YES_WANT 를 기대했다"
fi

say ""
say "── 3-ㄴ. 🔴 **이번 범위가 vendor/ 를 건드렸는가** — 네 집 다 **0줄**이어야 한다"
say "🔴 1 이상이면 **누가 포인터를 움직인 것**이고, 그러면 굽는 까닭과 도구 표식의"
say "   전제가 함께 어긋납니다(5-ㄹ 이 같은 값으로 잽니다)."
VEN_SEEN=0; VEN_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  RK=$(field "$r" 1); RD="$DEV/$(field "$r" 2)"; RN=$(field "$r" 3); RB=$(field "$r" 4)
  VEN_SEEN=$((VEN_SEEN+1))
  WV=$(field "$(row_by_key "$CHANGED" "$RK")" 6)
  VL=$(git -C "$RD" diff --name-only "$RB..main" 2>/dev/null | tr -d '\r' | grep -E '^(vendor/|\.gitmodules)' || true)
  vn=$(printf '%s\n' "$VL" | grep -c . || true)
  say "$RN 의 vendor/ · .gitmodules 변경 ${vn:-?}줄 (기대 $WV)"
  [ -n "${VL:-}" ] && printf '%s\n' "$VL" | sed 's/^/        /'
  if [ "${vn:-x}" = "$WV" ]; then
    VEN_OK=$((VEN_OK+1))
    ok "$RN 범위가 vendor/ 를 **${WV}줄 건드렸다** (공용 묶음이 안 움직였다)"
  else
    bad "$RN 의 vendor/ 변경이 ${vn:-?}줄이다 — $WV 을 기대했다"
    say "      🔴 **멈추고 알리세요.**"
    doubt
  fi
done <<ENDVEN
$(rows_of "$REPOS")
ENDVEN
[ "$VEN_SEEN" = "$REPOS_WANT" ] && [ "$VEN_OK" = "$REPOS_WANT" ] \
  && ok "집 ${REPOS_WANT}곳의 vendor/ 를 다 봤다 (표본이 비지 않았다)" \
  || bad "본 집 ${VEN_SEEN} · 맞는 집 ${VEN_OK} 다 — ${REPOS_WANT} 을 기대했다"

say ""
say "── 3-ㄷ. 🔴 **핀만 보면 빈 서브모듈도 통과한다** — 안의 파일과 글자를 센다"
say "🔴 **dss-ui 가 비어 있으면 앱이 Module not found 로 안 구워집니다** —"
say "   메뉴바와 알림 종이 @dss/ui 에서 옵니다(세 집 다 씁니다[실측])."
SUBF_SEEN=0; SUBF_OK=0
while IFS='|' read -r SK SHAS; do
  [ -n "${SK:-}" ] || continue
  [ "$SHAS" = "yes" ] || continue
  SUBF_SEEN=$((SUBF_SEEN+1))
  RD=$(repo_dir "$SK"); RN=$(repo_name "$SK"); UI="$RD/vendor/dss-ui"
  n=$(ls -1 "$UI" 2>/dev/null | wc -l | tr -d ' ')
  d=$(git -C "$UI" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  a=$(grep -cF -- "$UI_KEEP_A" "$UI/$UI_KEEP_FILE" 2>/dev/null || true)
  b=$(grep -cF -- "$UI_KEEP_B" "$UI/$UI_KEEP_FILE" 2>/dev/null || true)
  printf '      %-12s 파일 %s개(기대 %s 이상) · 미커밋 %s줄(기대 0) · [%s] %s줄 · [%s] %s줄 (둘 다 1 이상)\n' \
    "$RN" "${n:-?}" "$UI_MIN_FILES" "${d:-?}" "$UI_KEEP_A" "${a:-?}" "$UI_KEEP_B" "${b:-?}"
  if [ "${n:-0}" -ge "$UI_MIN_FILES" ] 2>/dev/null && [ "${d:-1}" = "0" ] \
     && [ "${a:-0}" -ge 1 ] 2>/dev/null && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
    SUBF_OK=$((SUBF_OK+1))
    ok "$RN 의 dss-ui 작업본이 온전하다 (파일 ${n}개 · 미커밋 0 · 내보내는 글자 둘)"
  else
    bad "$RN 의 dss-ui 가 온전하지 않다 — 파일 ${n:-?} · 미커밋 ${d:-?} · [$UI_KEEP_A] ${a:-?} · [$UI_KEEP_B] ${b:-?}"
    say "      → git -C \"$RD\" submodule update --init --recursive"
    say "      🔴 서브모듈 안을 고치지 마세요 — 포인터만 옮기는 자리입니다."
    doubt
  fi
done <<ENDSUBF
$(rows_of "$SUBS")
ENDSUBF
say "본 집 ${SUBF_SEEN} · 온전한 집 ${SUBF_OK} (기대 $SUBS_YES_WANT · $SUBS_YES_WANT)"
[ "$SUBF_SEEN" = "$SUBS_YES_WANT" ] && [ "$SUBF_OK" = "$SUBS_YES_WANT" ] \
  && ok "dss-ui 작업본 ${SUBS_YES_WANT}개를 다 봤다" \
  || bad "본 것 ${SUBF_SEEN} · 온전한 것 ${SUBF_OK} 다 — ${SUBS_YES_WANT} 을 기대했다"

say ""
say "── 3-ㄹ. 🔵 **RF 이슈관리에는 vendor 폴더 자체가 없어야 한다**"
say "🔴 **40-build.sh 의 꼴을 되살렸습니다** — 그 집은 외부 패키지가 0개입니다."
say "   생겼다면 Dockerfile 이 담는 길(COPY 셋)과 어긋나 **이미지에 안 들어갑니다.**"
if [ -d "$TRD/vendor" ]; then
  bad "dss-trouble 에 vendor/ 가 **생겼다** — Dockerfile 이 그것을 안 담는다. 멈추고 알릴 것"
  doubt
else
  ok "dss-trouble 에 vendor/ 가 없다 (전제 그대로)"
fi

# ── 4. 🔴🔴 마이그레이션 — **네 집 전부 0건** ────────────────────────
step "4. 🔴🔴 마이그레이션 — **0건** (휴가 5 · 포털 11 · 개선요청 4 **그대로**)"
say "🔴 **절을 하나도 안 뺐습니다** — 기대값만 0 으로 두었습니다."
say "🔴🔴 **도는 자리가 A/S 와 정반대입니다** — A/S 만 **볼륨**이고 이 셋은 **도구"
say "   이미지 안**에서 돕니다. 그래서 5절이 「이미지 안 .sql 이 5·11·4장」을 잽니다"
say "   (A/S 는 **0장**이어야 했습니다 — 한 잣대로 뭉뚱그리면 가짜 ✗ 가 납니다)."
say "🔵 **drizzle 는 밀린 것을 한 트랜잭션에 넣습니다** — 밀린 것이 0건이라 그 함정"
say "   자체가 안 걸립니다."

# 4-ㄱ. 🔴 **잣대가 살아 있는가를 먼저 잰다** — 표본 여덟
say ""
say "── 4-ㄱ. 🔴 지우는 문장 잣대가 **살아 있는가** (표본 여덟으로 먼저 잰다)"
say "🔴 표본이 비어서 공짜로 통과하는 일을 막는 절입니다. 잣대가 죽어 있으면"
say "   다음 판의 「지우는 문장 0줄」이 **아무것도 안 재는 ✓** 가 됩니다."
say "🔴🔴 **이번 판은 잴 .sql 이 0장입니다. 그래도 표본 여덟을 하나도 안 뺐습니다** —"
say "   여기서 재는 것은 **잣대 자신**이지 이번 범위가 아닙니다."
PROBE_SEEN=0
probe_destructive() { # 1 글 2 기대(hit|miss) 3 이름
  local n
  PROBE_SEEN=$((PROBE_SEEN+1))
  n=$(printf '%s\n' "$1" | grep -v "$SQL_COMMENT_RE" | grep -ciE "$DESTRUCTIVE_RE" || true)
  case "$2" in
    hit)  if [ "${n:-0}" -ge 1 ] 2>/dev/null; then ok "잣대가 $3 를 **잡는다**"; else bad "잣대가 $3 를 **못 잡는다** — 잣대가 죽었다"; fi ;;
    miss) if [ "${n:-1}" = "0" ]; then ok "잣대가 $3 를 **안 센다** (맞다)"; else bad "잣대가 $3 를 **센다** — 멀쩡한 판이 ✗ 가 된다"; fi ;;
  esac
}
probe_destructive 'DROP TABLE "x";'                          hit  "DROP TABLE"
probe_destructive 'TRUNCATE "x";'                            hit  "TRUNCATE"
probe_destructive 'DELETE FROM "x" WHERE id = 1;'            hit  "DELETE FROM"
probe_destructive '-- DELETE FROM "x" 는 안 한다'            miss "주석 속 DELETE FROM"
probe_destructive 'ALTER TABLE "x" ADD COLUMN "y" text;'     miss "ADD COLUMN (71번의 실물)"
probe_destructive 'ALTER TABLE "x" DROP COLUMN "y";'         hit  "DROP COLUMN (뒤집은 짝)"
probe_destructive 'REFERENCES "u"("id") ON DELETE restrict'  miss "ON DELETE restrict (0133 의 실물)"
probe_destructive 'ALTER TYPE "p"."c" ADD VALUE (quote)D(quote) BEFORE (quote)O(quote);' miss "🔴 ADD VALUE (0134 의 실물)"
say "본 표본 ${PROBE_SEEN}개 (기대 8)"
[ "$PROBE_SEEN" = "8" ] && ok "잣대 표본 여덟을 다 돌았다 (표본이 비지 않았다)" \
  || bad "잣대 표본을 ${PROBE_SEEN}개만 돌았다 — 8개를 기대했다"
say "🔵 다섯째·여섯째가 **짝**입니다 — ADD COLUMN 은 안 세고, 글자 하나 다른"
say "   DROP COLUMN 은 잡습니다. 하나만 두면 잣대가 어느 쪽으로 죽었는지 모릅니다."
say "   🔵 작은따옴표는 (quote) 로 적었습니다 — 판정이 안 달라집니다."

# 4-ㄴ. 수 세기 — **집마다**
say ""
say "── 4-ㄴ. 저장소 drizzle/ 을 센다 (.sql 수 == meta/_journal.json 의 idx 수)"
say "🔴 **.sql 과 idx 가 다르면** 목록에 없는 파일이 있다는 뜻이고, drizzle 이 그것을"
say "   **아예 모릅니다**(적용이 0건으로 조용히 끝납니다)."
MIGCK_SEEN=0; MIGCK_OK=0
while IFS='|' read -r MK MN MLAST MNEXT MWHERE; do
  [ -n "${MK:-}" ] || continue
  MIGCK_SEEN=$((MIGCK_SEEN+1))
  RD=$(repo_dir "$MK"); RN=$(repo_name "$MK"); RB=$(repo_base "$MK")
  s=$(ls -1 "$RD/drizzle"/*.sql 2>/dev/null | wc -l | tr -d ' ')
  j=$(grep -o '"idx"' "$RD/drizzle/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
  dn=$(git -C "$RD" diff --name-only "$RB..main" -- drizzle 2>/dev/null | tr -d '\r' | grep -c . || true)
  lastn=$(ls -1 "$RD/drizzle/${MLAST}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  nx=$(ls -1 "$RD/drizzle/${MNEXT}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  printf '      %-12s .sql %-3s · idx %-3s (기대 %s · %s) · 범위의 drizzle/ 변경 %s줄(기대 %s) · 도는 자리 %s\n' \
    "$RN" "${s:-?}" "${j:-?}" "$MN" "$MN" "${dn:-?}" "$MIG_DIFF_WANT" "$MWHERE"
  printf '      %-12s %s 이 있는가 %s(기대 1) · %s 이 생겼는가 %s(기대 0)\n' \
    "" "$MLAST" "${lastn:-?}" "$MNEXT" "${nx:-?}"
  if [ "${s:-x}" = "$MN" ] && [ "${j:-x}" = "$MN" ] && [ "${dn:-x}" = "$MIG_DIFF_WANT" ] \
     && [ "${lastn:-0}" = "1" ] && [ "${nx:-1}" = "0" ]; then
    MIGCK_OK=$((MIGCK_OK+1))
    ok "$RN 가 ${MN}장 그대로이고 범위가 drizzle/ 을 **0줄 건드렸다** (올릴 것이 없다)"
  else
    bad "$RN 이 .sql ${s:-?} · idx ${j:-?} · 변경 ${dn:-?}줄 · $MLAST ${lastn:-?} · $MNEXT ${nx:-?} 다"
    say "      🔴 이 배포본은 **0건**을 전제로 쓰였습니다. 1 이상이면 그 집의 **도구"
    say "         이미지 안 .sql 기대값**(5절)과 운영 DB 기대값이 통째로 달라집니다."
    say "      🔴 **멈추고 알리세요.**"
    git -C "$RD" diff --name-only "$RB..main" -- drizzle 2>/dev/null | sed 's/^/        /'
    doubt
  fi
done <<ENDMIG
$(rows_of "$MIGS")
ENDMIG
say "본 집 ${MIGCK_SEEN} · 맞는 집 ${MIGCK_OK} (기대 $MIGS_WANT · $MIGS_WANT)"
[ "$MIGCK_SEEN" = "$MIGS_WANT" ] && [ "$MIGCK_OK" = "$MIGS_WANT" ] \
  && ok "마이그레이션을 ${MIGS_WANT}집에서 다 봤다 (표본이 비지 않았다)" \
  || bad "본 집 ${MIGCK_SEEN} · 맞는 집 ${MIGCK_OK} 다 — ${MIGS_WANT} 을 기대했다"
say "🔴 **「없다」만 재면 번호가 빗나가도 통과합니다** — 반대쪽 「있는가」를 **같은"
say "   줄에서** 함께 셌습니다(70번이 AS_NEXT_MIG 가 한 칸 빗나가 **두 판 연속**"
say "   **아무것도 안 막은** 것을 잡아낸 뒤로 생긴 규율입니다)."

# 4-ㄷ. 🔴 **새 .sql 의 생김새** — 🔵 이번 판은 **0장**이다
say ""
say "── 4-ㄷ. 🔴 **새 .sql 의 생김새** — 🔵 이번 판은 **네 집 다 0장**이다"
say "🔴 **고리 꼴을 한 글자도 안 건드렸습니다** — 71번은 두 장, 74번은 한 장이었고"
say "   이번은 **0장**입니다. 🔴 **「0 이니 빼자」가 아닙니다** — 빼면 1건이 생기는 날"
say "   아무도 다시 안 넣습니다. 🔵 아래가 「0장을 다 봤다」를 값으로 단언합니다."
MIGSHAPE_SEEN=0
while IFS='|' read -r MK MN MLAST MNEXT MWHERE; do
  [ -n "${MK:-}" ] || continue
  RD=$(repo_dir "$MK"); RB=$(repo_base "$MK")
  NEWSQL=$(git -C "$RD" diff --diff-filter=A --name-only "$RB..main" -- drizzle 2>/dev/null | tr -d '\r' | grep -E '\.sql$' || true)
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    MIGSHAPE_SEEN=$((MIGSHAPE_SEEN+1))
    raw=$(grep -ciE "$DESTRUCTIVE_RE" "$RD/$p" 2>/dev/null || true)
    net=$(grep -v "$SQL_COMMENT_RE" "$RD/$p" 2>/dev/null | grep -ciE "$DESTRUCTIVE_RE" || true)
    rn=$(grep -ciE 'RENAME' "$RD/$p" 2>/dev/null || true)
    printf '      %s — 지우는 문장 날것 %s / 걷은 뒤 %s (기대 %s) · RENAME %s (기대 0)\n' \
      "$p" "${raw:-?}" "${net:-?}" "$MIG_DROP_WANT" "${rn:-?}"
    if [ "${net:-x}" = "$MIG_DROP_WANT" ] && [ "${rn:-1}" = "0" ]; then
      ok "$p 이 자료를 안 건드린다"
    else
      bad "$p 이 기대와 다르다 — 지우는 문장 ${net:-?} · RENAME ${rn:-?}"
      say "      🔴 RENAME 이 0 이 아니면 **칸이 둔갑하는 판**입니다 — db:generate 가 TTY"
      say "         없이 물어볼 수 없을 때 「이름 바꾸기」로 답한 판이 그런 꼴로 나옵니다."
      doubt
    fi
  done <<ENDNEWSQL
$NEWSQL
ENDNEWSQL
done <<ENDMIGSHAPE
$(rows_of "$MIGS")
ENDMIGSHAPE
say "본 새 .sql ${MIGSHAPE_SEEN}장 (기대 0)"
if [ "$MIGSHAPE_SEEN" = "0" ]; then
  ok "**0장을 다 봤다** (고리가 0바퀴 돌았고 그것이 맞다)"
  say "      🔴 **고리를 지우지 않았습니다** — 1건이 생기는 날 그대로 돕니다."
else
  bad "새 .sql 이 ${MIGSHAPE_SEEN}장이다 — 0장을 기대했다. **이 배포본의 전제가 깨졌다**"
  doubt
fi

# 4-ㄹ. 🔴 **RF 이슈관리에는 drizzle/ 폴더가 없어야 한다**
say ""
say "── 4-ㄹ. 🔵 **RF 이슈관리는 DB 가 없다** — drizzle/ 폴더가 **생기면 ✗**"
say "🔴 **40-build.sh:275-281 에서 글자 그대로 가져왔습니다.** 그 집은 JSON 파일과"
say "   config.json 으로 돕니다 — 폴더가 생겼다면 전제가 통째로 바뀐 것입니다."
if [ -d "$TRD/drizzle" ]; then
  bad "dss-trouble 에 drizzle/ 폴더가 **생겼다** — DB 가 없는 저장소가 전제였다. 멈추고 알릴 것"
  doubt
else
  ok "dss-trouble 에 drizzle/ 폴더가 없다 (DB 가 없는 저장소 — 전제 그대로)"
fi

# 4-ㅁ. 🔵 묶음 — **이번 판은 아예 안 만든다**
say ""
say "── 4-ㅁ. 🔵 **묶음** — 이번 판은 **안 만듭니다**(A/S 가 범위에 없다)"
say "🔴 **묶음은 A/S 전용입니다** — 그 집만 .sql 이 볼륨에서 돕니다. 이 넷 중 셋은"
say "   **도구 이미지 안**에 .sql 이 구워져 가고, RF이슈는 DB 가 아예 없습니다."
say "🔴 **여기서 ✗ 를 내는 자리는 하나입니다** — 산출물 폴더에 **묶음이 남아 있는 것**."
say "   🔵 그것이 있으면 사람이 **보낼 것이 여덟인 줄 알고** 옛 판을 올립니다"
say "      (쉰여섯째·쉰일곱째가 두 판 연속 그 자리를 밟았습니다)."
if [ -f "$MIGTAR" ]; then
  msz0=$(stat -c %s "$MIGTAR" 2>/dev/null || wc -c < "$MIGTAR")
  mm50=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  bad "🔴 산출물 폴더에 묶음이 **있다** — ${msz0:-?}바이트 · md5 ${mm50:-?}. 지우세요"
  say "      🔴 두고 보내면 **엉뚱한 판**이 A/S 볼륨을 덮습니다(이번 범위에 A/S 는 없습니다)."
  say "      → rm \"$MIGTAR\""
else
  ok "산출물 폴더에 묶음이 **없다** (🔵 이번 판은 안 만드는 것이 맞다)"
fi
say ""
say "🔵 **운영이 지금 들고 있어야 하는 수** — $PROD_MIGS_NOTE"
say "   🔴 **개발 PC 에서는 못 잽니다.** 76-deploy.sh --check 가 DB 에 물어 확인하고,"
say "      어긋나면 **거기서 멈춥니다.** 어긋나면 그것은 **이 배포와 무관한 다른 사고**입니다."

# ══════════════════════════════════════════════════════════════════════
# ── 5. 🔴 담는 길 · 굽는 까닭 · 소스가 새 코드를 담고 있나 ────────────
# ══════════════════════════════════════════════════════════════════════
step "5. 🔴 담는 길 · 굽는 까닭 · 소스가 새 코드를 담고 있나"

# 5-ㄱ. Dockerfile 이 담는 길
say "── 5-ㄱ. Dockerfile 의 COPY 줄 — 🔴 **집마다 정반대인 줄이 셋**"
say "🔴 **drizzle 줄의 기대값이 yes 입니다** — 이 셋은 .sql 이 **이미지 안**에서 돕니다."
say "   🔴 **A/S 는 그 줄이 no 였습니다**(볼륨이 정본 · 75-build.sh:695). 한 줄로 베끼면"
say "      둘 중 하나가 **가짜 ✗** 가 됩니다(62-build.sh:34-35 의 경고)."
say "🔴 **vendor 줄은 휴가만 yes** · **scripts 줄은 개선요청만 no** 입니다."
say "🔵 **RF이슈는 꼴이 아예 다릅니다** — COPY 가 셋이고 **tools 스테이지가 없습니다.**"
COPY_SEEN=0; COPY_OK=0
while IFS='|' read -r RK RE WANT MSG; do
  [ -n "${RK:-}" ] || continue
  COPY_SEEN=$((COPY_SEEN+1))
  DF="$(repo_dir "$RK")/Dockerfile"
  if [ ! -f "$DF" ]; then bad "$(repo_name "$RK") 의 Dockerfile 이 없다 ($DF)"; continue; fi
  n=$(grep -cE "$RE" "$DF" 2>/dev/null || true)
  ln=$(grep -nE "$RE" "$DF" 2>/dev/null | head -1 | cut -d: -f1)
  if [ "$WANT" = "yes" ]; then
    if [ "${n:-0}" -ge 1 ] 2>/dev/null; then COPY_OK=$((COPY_OK+1)); ok "$MSG (${ln:-?}줄)"
    else bad "$(repo_name "$RK") 의 Dockerfile 에 그 줄이 **없다** — $MSG"; doubt; fi
  else
    if [ "${n:-1}" = "0" ]; then COPY_OK=$((COPY_OK+1)); ok "$MSG"
    else bad "$(repo_name "$RK") 의 Dockerfile 에 그 줄이 **있다**(${ln}줄) — $MSG"; doubt; fi
  fi
done <<ENDCOPY
$(rows_of "$COPYRULES")
ENDCOPY
say "본 줄 ${COPY_SEEN} · 맞는 줄 ${COPY_OK} (기대 $COPYRULES_WANT · $COPYRULES_WANT)"
[ "$COPY_SEEN" = "$COPYRULES_WANT" ] && [ "$COPY_OK" = "$COPYRULES_WANT" ] \
  && ok "COPY 규칙 ${COPYRULES_WANT}줄을 다 봤다 (표본이 비지 않았다)" \
  || bad "본 줄 ${COPY_SEEN} · 맞는 줄 ${COPY_OK} 다 — ${COPYRULES_WANT} 을 기대했다. 표가 깨졌다"

# 5-ㄴ. .dockerignore — **집마다 다르다**
say ""
say "── 5-ㄴ. .dockerignore — 🔴 **RF이슈만 기대값이 다르다**"
say "🔵 Next 세 집은 .next 를 막아야 **dev 서버를 안 내리고** 구울 수 있습니다."
say "🔴 **RF이슈에는 그 줄이 없습니다** — Next 가 아니라 .next 폴더 자체가 없기"
say "   때문입니다[실측]. 그 집에 Next 잣대를 들이대면 **가짜 ✗** 가 납니다."
say "🔴 **RF이슈에서 봐야 할 것은 다른 셋입니다** — data/ 를 막는가(🔴 trips.json 과"
say "   .session-secret 이 거기 있습니다) · config.json 을 막는가 · tools/ 를 **안**"
say "   막는가(막으면 이미지가 빈 채로 구워집니다 — 40-build.sh:309-314)."
DI_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  RK=$(field "$r" 1); RN=$(field "$r" 3)
  DI_SEEN=$((DI_SEEN+1))
  DI="$(repo_dir "$RK")/.dockerignore"
  if [ ! -f "$DI" ]; then bad "$RN 에 .dockerignore 가 없다 — 🔴 비밀값이 이미지로 따라 들어간다"; continue; fi
  if [ "$RK" = "trouble" ]; then
    d1=$(grep -cE '^data/?$' "$DI" 2>/dev/null || true)
    d2=$(grep -cE '^config\.json$' "$DI" 2>/dev/null || true)
    d3=$(grep -cE '^tools/?$' "$DI" 2>/dev/null || true)
    say "$RN — data 줄 ${d1:-?}(기대 1 이상) · config.json 줄 ${d2:-?}(기대 1 이상) · tools 줄 ${d3:-?}(기대 0)"
    if [ "${d1:-0}" -ge 1 ] 2>/dev/null && [ "${d2:-0}" -ge 1 ] 2>/dev/null && [ "${d3:-1}" = "0" ]; then
      ok "$RN .dockerignore 가 data/ 와 config.json 을 막고 tools/ 는 **안 막는다**"
      say "      🟢 **data/ 는 볼륨이라 안 덮입니다**(/volume1/dss/rf-trouble-data) —"
      say "         🔴 trips.json 과 .session-secret 이 거기 있습니다."
    else
      bad "$RN .dockerignore 가 기대와 다르다 — data ${d1:-?} · config.json ${d2:-?} · tools ${d3:-?}"
      say "      🔴 tools 를 막으면 **이미지가 빈 채로 구워집니다**(40-build.sh 의 그 검사)."
      doubt
    fi
  else
    n=$(grep -c '^\.next' "$DI" 2>/dev/null || true)
    say "$RN 의 .dockerignore 에 ^.next 줄 ${n:-?}개 (기대 1 이상)"
    [ "${n:-0}" -ge 1 ] 2>/dev/null && ok "$RN .dockerignore 가 .next 를 막는다" \
      || bad "$RN .dockerignore 가 .next 를 **안 막는다** — dev 서버를 내리고 구워야 한다"
  fi
done <<ENDDI
$(rows_of "$REPOS")
ENDDI
[ "$DI_SEEN" = "$REPOS_WANT" ] && ok ".dockerignore 를 ${REPOS_WANT}집에서 다 봤다" \
  || bad ".dockerignore 를 ${DI_SEEN}집만 봤다"

# 5-ㄷ. 🔴 **굽는 까닭 ㄱ** — npm 명령 수
say ""
say "── 5-ㄷ. 🔴 굽는 까닭 **ㄱ** — npm 명령이 늘었나 (scripts 블록 안만 센다)"
say "🔴 「안 걸린다」도 **값으로 잽니다.** 바뀌었는데 안 적어 두면 다음 판이 그"
say "   거짓을 근거로 「안 구워도 된다」를 꺼냅니다(41번이 Missing script 로 데였습니다)."
say "🔴🔴 **휴가가 32 → 33 으로 늡니다**(test:trips) — ㄱ 잣대가 걸리는 유일한 집입니다."
NPM_SEEN=0; NPM_OK=0
while IFS='|' read -r RK WAS NOW; do
  [ -n "${RK:-}" ] || continue
  NPM_SEEN=$((NPM_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  a=$(git -C "$RD" show "$RB:package.json" 2>/dev/null </dev/null | count_scripts)
  b=$(count_scripts < "$RD/package.json")
  say "$RN npm 명령 — 기준 ${a:-?} → 지금 ${b:-?} (적어 둔 값 $WAS → $NOW)"
  if [ "${a:-x}" = "$WAS" ] && [ "${b:-x}" = "$NOW" ]; then
    NPM_OK=$((NPM_OK+1))
    if [ "$WAS" = "$NOW" ]; then ok "$RN npm 명령이 안 늘었다 — **ㄱ 잣대가 안 걸린다**"
    else ok "$RN npm 명령이 $WAS → $NOW 로 늘었다 — 🔴 **ㄱ 잣대가 걸린다**"; fi
  else
    bad "$RN npm 명령이 ${a:-?} → ${b:-?} 다 — $WAS → $NOW 를 기대했다"
    say "      🔴 늘었으면 **도구를 안 구우면 Missing script** 가 납니다."
    doubt
  fi
  pk=$(git -C "$RD" diff --numstat "$RB..main" -- package.json package-lock.json tsconfig.json drizzle.config.ts 2>/dev/null | wc -l | tr -d ' ')
  pl=$(git -C "$RD" diff --numstat "$RB..main" -- package-lock.json 2>/dev/null | wc -l | tr -d ' ')
  say "   $RN 의 의존성·설정 파일 넷 중 바뀐 것 ${pk:-?}장 · 그중 package-lock.json ${pl:-?}장 (기대 0)"
  if [ "${pl:-1}" = "0" ]; then
    ok "$RN 의 **package-lock.json 이 한 줄도 안 바뀌었다** (라이브러리가 안 늘었다 — strict 의 근거)"
  else
    note "$RN 의 package-lock.json 이 바뀌었다 — **이미지 크기가 뜁니다.** 사람이 보세요"
  fi
done <<ENDNPM
$(rows_of "$NPMCOUNT")
ENDNPM
say "본 집 ${NPM_SEEN} · 맞는 집 ${NPM_OK} (기대 $NPMCOUNT_WANT · $NPMCOUNT_WANT)"
[ "$NPM_SEEN" = "$NPMCOUNT_WANT" ] && [ "$NPM_OK" = "$NPMCOUNT_WANT" ] \
  && ok "npm 명령 수를 ${NPMCOUNT_WANT}집에서 다 봤다" \
  || bad "본 집 ${NPM_SEEN} · 맞는 집 ${NPM_OK} 다 — ${NPMCOUNT_WANT} 을 기대했다"
# 🔴🔴 **RF이슈에는 package.json 이 없다** — 「빠뜨린 것」이 아니라 **그것이 전제**다.
say ""
say "   🔴🔴 **RF 이슈관리는 위 표에 없습니다 — package.json 이 아예 없기 때문입니다.**"
say "      🔴 「빠뜨린 것」이 아닙니다. 아래가 **「없다」를 값으로** 잽니다."
if [ -f "$TRD/package.json" ]; then
  bad "dss-trouble 에 package.json 이 **생겼다** — 외부 패키지 0개가 전제였다. 멈추고 알릴 것"
  say "      🔴 생겼다면 **도구 이미지를 하나 더 구워야 하는 판**일 수 있습니다."
  doubt
else
  ok "dss-trouble 에 package.json 이 **없다** (도구 이미지가 없는 까닭 — 전제 그대로)"
fi

# 5-ㄹ. 🔴 **굽는 까닭 ㄴ** — 담기는 것 중 바뀐 파일
say ""
say "── 5-ㄹ. 🔴 굽는 까닭 **ㄴ** — 담기는 것 중 바뀐 파일"
say "🔴 **정규식은 표가 아니라 스칼라에서 꺼냅니다**(정규식 안에 | 가 있어 표가 토막납니다)."
say "🔴 **잣대부터 잽니다** — 정규식이 깨져 있으면 아래 수가 통째로 거짓이 됩니다."
PAY_SEEN=0; PAY_OK=0
while IFS='|' read -r RK WANT; do
  [ -n "${RK:-}" ] || continue
  PAY_SEEN=$((PAY_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  RE=$(payload_re "$RK")
  if [ -z "${RE:-}" ]; then bad "$RN 의 담기는 길 정규식을 못 꺼냈다 — payload_re 에 그 열쇠가 없다"; continue; fi
  if [ "$RK" = "trouble" ]; then PH=$TROUBLE_PROBE_HIT; PM=$TROUBLE_PROBE_MISS
  else PH=$PAYLOAD_PROBE_HIT; PM=$PAYLOAD_PROBE_MISS; fi
  ph=$(printf '%s\n' "$PH" | grep -cE "$RE" 2>/dev/null || true)
  pm=$(printf '%s\n' "$PM" | grep -cE "$RE" 2>/dev/null || true)
  say "$RN 잣대 표본 — [$PH] ${ph:-?}(기대 1) · [$PM] ${pm:-?}(기대 0)"
  if [ "${ph:-x}" != "1" ] || [ "${pm:-x}" != "0" ]; then
    bad "$RN 의 정규식이 **깨졌다** — 표본이 ${ph:-?}·${pm:-?} 다 (1·0 을 기대했다)"
    say "      🔴 grep 이 Unmatched ( 로 죽으면 아래 수가 **?** 가 됩니다."
    doubt
    continue
  fi
  ok "$RN 의 담기는 길 정규식이 **살아 있다** (아래 수를 믿을 수 있다)"
  L=$(git -C "$RD" diff --name-only "$RB..main" 2>/dev/null | tr -d '\r')
  all=$(printf '%s\n' "$L" | grep -c . || true)
  pay=$(printf '%s\n' "$L" | grep -cE "$RE" || true)
  say "$RN — 담기는 것 중 바뀐 파일 ${pay:-?} / ${all:-?} 장 (적어 둔 값 $WANT)"
  if [ "${pay:-x}" = "$WANT" ]; then
    PAY_OK=$((PAY_OK+1))
    if [ "${pay:-0}" -ge 1 ] 2>/dev/null; then ok "🔴 $RN 의 **ㄴ 잣대가 걸린다** — ${pay}장이 이미지 안으로 들어간다"
    else ok "$RN 의 ㄴ 잣대가 안 걸린다 (담기는 것 중 바뀐 것이 0장이다)"; fi
  else
    note "$RN 의 ㄴ 수가 ${pay:-?} 다 — $WANT 을 기대했다. **사람이 보세요**"
    say "      🔵 커밋이 하나 더 밀렸으면 여기가 먼저 어긋납니다(2절의 ⚠️ 와 짝입니다)."
  fi
done <<ENDPAY
$(rows_of "$TOOLS_PAYLOAD")
ENDPAY
say "본 집 ${PAY_SEEN} · 맞는 집 ${PAY_OK} (기대 $TOOLS_PAYLOAD_WANT · $TOOLS_PAYLOAD_WANT)"
[ "$PAY_SEEN" = "$TOOLS_PAYLOAD_WANT" ] && [ "$PAY_OK" = "$TOOLS_PAYLOAD_WANT" ] \
  && ok "ㄴ 잣대를 ${TOOLS_PAYLOAD_WANT}집에서 다 봤다" \
  || bad "본 집 ${PAY_SEEN} · 맞는 집 ${PAY_OK} 다 — ${TOOLS_PAYLOAD_WANT} 을 기대했다"
say ""
say "🔴 **결론: 일곱을 굽는다. 묶음은 안 만든다.** 집마다 까닭이 다릅니다:"
say "   · RF이슈  — **앱 9장**. 🔵 도구 이미지가 없다(package.json 이 없다)."
say "   · 휴가    — **ㄱ(32→33) 과 ㄴ(14장)** 둘 다 걸린다."
say "   · 포털    — **ㄴ(18장)** 과 🔴 **ㄷ**: merge.ts 가 바뀌었고 **check:notify 가"
say "                그 소스로 돈다**(71번이 같은 까닭으로 도구 6 을 구웠다)."
say "   · 개선요청 — **ㄴ(2장)** 하나. 🔵 운영에서 그 도구로 도는 명령은 db:migrate"
say "                하나이고 이번에 올릴 것이 없다 — 🔴 **그래도 굽는다**(도구가 옛"
say "                몸통으로 남으면 다음 판의 기준이 흐려진다)."

# 5-ㅁ. 바뀐 파일 수
say ""
say "── 5-ㅁ. 바뀐 파일 수 (🔴 2절의 ⚠️ 와 짝인 자리다)"
say "🔴 **시험 칸의 정규식이 \\.test\\.(tsx?|js)\$ 입니다** — RF이슈의 시험은 **.js** 라"
say "   75번의 정규식(tsx? 만)으로는 **7장이 통째로 0 으로 보입니다.**"
say "🔴 **휴가의 시험 칸이 0 인 것도 맞습니다** — 그 집 시험은 scripts/test-*.ts 라"
say "   *.test.ts 꼴이 아닙니다. 그 집 등록은 5-ㅇ 이 **따로** 잽니다."
CH_SEEN=0
while IFS='|' read -r RK WALL WSRC WSCR WDRZ WVEN WNEW WDEL WPAR WBRK WTST; do
  [ -n "${RK:-}" ] || continue
  CH_SEEN=$((CH_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  L=$(git -C "$RD" diff --name-only "$RB..main" 2>/dev/null | tr -d '\r')
  all=$(printf '%s\n' "$L" | grep -c . || true)
  src=$(printf '%s\n' "$L" | grep -c '^src/' || true)
  scr=$(printf '%s\n' "$L" | grep -c '^scripts/' || true)
  drz=$(printf '%s\n' "$L" | grep -c '^drizzle/' || true)
  ven=$(printf '%s\n' "$L" | grep -cE '^(vendor/|\.gitmodules)' || true)
  par=$(printf '%s\n' "$L" | grep -cF '(' || true)
  brk=$(printf '%s\n' "$L" | grep -cF '[' || true)
  tst=$(printf '%s\n' "$L" | grep -cE '\.test\.(tsx?|js)$' || true)
  new=$(git -C "$RD" diff --diff-filter=A --name-only "$RB..main" 2>/dev/null | grep -c . || true)
  del=$(git -C "$RD" diff --diff-filter=D --name-only "$RB..main" 2>/dev/null | grep -c . || true)
  printf '      %-12s 전체 %-4s src %-4s scripts %-3s drizzle %-3s vendor %-2s 새 %-3s 지움 %-2s 괄호 %-2s 대괄호 %-2s 시험 %s\n' \
    "$RN" "${all:-?}" "${src:-?}" "${scr:-?}" "${drz:-?}" "${ven:-?}" "${new:-?}" "${del:-?}" "${par:-?}" "${brk:-?}" "${tst:-?}"
  printf '      %-12s (적어 둔 값) %-4s     %-4s         %-3s         %-3s        %-2s    %-3s      %-2s      %-2s        %-2s      %s\n' \
    "" "$WALL" "$WSRC" "$WSCR" "$WDRZ" "$WVEN" "$WNEW" "$WDEL" "$WPAR" "$WBRK" "$WTST"
  if [ "${all:-x}" = "$WALL" ] && [ "${src:-x}" = "$WSRC" ] && [ "${scr:-x}" = "$WSCR" ] \
     && [ "${drz:-x}" = "$WDRZ" ] && [ "${ven:-x}" = "$WVEN" ] && [ "${new:-x}" = "$WNEW" ] \
     && [ "${par:-x}" = "$WPAR" ] && [ "${brk:-x}" = "$WBRK" ] && [ "${tst:-x}" = "$WTST" ]; then
    ok "$RN 바뀐 파일 수가 적어 둔 것과 전부 같다"
  else
    note "$RN 바뀐 파일 수가 적어 둔 것과 다르다 — **사람이 보세요**"
    say "      🔴 **2절에서 커밋 수가 어긋났고 여기까지 어긋나면 멈추세요** — 그때는"
    say "         **코드가 더 밀린 것**이고, 아래 표식 기대값이 전부 그 범위에서 나온"
    say "         값이라 함께 어긋납니다."
  fi
  if [ "${del:-1}" = "$WDEL" ]; then ok "$RN 지운 파일 ${WDEL}장"
  else bad "🔴 $RN 이 파일을 ${del}장 **지웠다** — $WDEL 을 기대했다. 멈추고 알릴 것"; fi
done <<ENDCH
$(rows_of "$CHANGED")
ENDCH
[ "$CH_SEEN" = "$CHANGED_WANT" ] && ok "바뀐 파일 수를 ${CHANGED_WANT}집에서 다 봤다" \
  || bad "바뀐 파일 수를 ${CH_SEEN}집만 봤다 — ${CHANGED_WANT}집을 기대했다"
say "🔵 **괄호가 든 경로는 휴가에 셋뿐이고 대괄호는 0장입니다**(아래):"
git -C "$LVD" diff --name-only "$(repo_base leave)..main" 2>/dev/null | tr -d '\r' | grep -F '(' | sed 's/^/        /'
say "   🔴 **그 셈을 빼지 않았습니다** — 67번이 0 이었는데 안 빼서 68번의 [id] 를"
say "      잡았습니다. 🔵 그 셋 중 둘을 **이미지 안 글롭 잣대**로 씁니다(LEAVE_KEY_FILES)."
say "   🔴 **대괄호가 든 경로가 생기는 판에서는 75-build.sh:890-903 의 꼴로 넣으세요** —"
say "      목록 파일에는 **별표로**, 이미지 안에서는 **실제 경로로** 적는 두 꼴이 다릅니다."

# 5-ㅂ. 🔴 표식 — 소스에서 먼저 센다
say ""
say "── 5-ㅂ. 🔴 표식 — **소스에서 먼저 센다** (기능 0→N · 음성 N→0 · 뒷걸음 N→N)"
say "🔴🔴 **갈래가 하나 늘었습니다 — gone(음성)**. 이름을 바꾼 판이 셋이라 「새 글자가"
say "   들어왔는가」만으로는 **옛 글자가 남아 있는 판**을 못 가릅니다."
say "🔴 **음성 표식은 좁게 골랐습니다** — 휴가에서 「휴가 관리」는 지금도 22파일에"
say "   있습니다(다른 뜻과 주석). 그래서 **DSS 를 붙여** 골랐습니다[실측]."
say "🔴 **표식을 「코드 줄」에서 따오지 않았습니다** — minify 가 지역 이름을 갈아 치우고"
say "   웹팩이 production 에서 **export 이름까지 줄입니다**(mangleExports). 71번이 그"
say "   함정에 데었습니다(소스 1줄 · 번들 0/0)."
say "🔵 **RF이슈만 다릅니다** — 그 집 이미지는 **날소스**라 소스 수와 이미지 수가"
say "   **같아야** 합니다(minify 가 없습니다)."
say "🔴 **아래 수는 전부 소스에서 센 값입니다** — 번들 수는 --go 가 처음 찍습니다."
MK_SEEN=0; MK_FEAT=0; MK_GONE=0; MK_KEEP=0; MK_SIDE=0
while IFS='|' read -r RK KIND MK NOTE1; do
  [ -n "${RK:-}" ] || continue
  MK_SEEN=$((MK_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK"); RT=$(mark_root "$RK")
  a=$(mark_was "$RD" "$RB" "$MK" "$RT"); b=$(mark_now "$RD" "$MK" "$RT")
  printf '      %-12s %-7s %-44s 기준 %-4s → 지금 %-4s  (%s)\n' "$RN" "$KIND" "[$MK]" "${a:-?}" "${b:-?}" "$NOTE1"
  case "$KIND" in
    feature)
      MK_FEAT=$((MK_FEAT+1))
      if [ "${a:-x}" = "0" ] && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
        ok "$RN 기능 표식 [$MK] 이 **이번 판에만 있다**"
      else
        bad "$RN 기능 표식 [$MK] 이 기준 ${a:-?} → 지금 ${b:-?} 다 — 0 → 1 이상을 기대했다"
        say "      🔴 기준판에도 있으면 그 표식은 **아무것도 안 가릅니다**(TRIP_FIELDS 가 그 실물입니다)."
        doubt
      fi
      ;;
    gone)
      MK_GONE=$((MK_GONE+1))
      if [ "${a:-0}" -ge 1 ] 2>/dev/null && [ "${b:-x}" = "0" ]; then
        ok "$RN 음성 표식 [$MK] 이 **기준에는 있었고 지금은 없다** (이름이 실제로 바뀌었다)"
      else
        bad "$RN 음성 표식 [$MK] 이 기준 ${a:-?} → 지금 ${b:-?} 다 — 1 이상 → 0 을 기대했다"
        say "      🔴 지금이 0 이 아니면 **옛 이름이 남아 있는 판**입니다."
        say "      🔴 기준이 0 이면 그 글자는 **아무것도 안 가릅니다** — 더 좁게 고르세요."
        doubt
      fi
      ;;
    keep)
      MK_KEEP=$((MK_KEEP+1))
      if [ "${a:-0}" -ge 1 ] 2>/dev/null && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
        ok "$RN 뒷걸음 표식 [$MK] 이 기준에도 지금에도 있다 (뒷걸음을 잴 수 있다)"
      else
        bad "$RN 뒷걸음 표식 [$MK] 이 기준 ${a:-?} · 지금 ${b:-?} 다 — 둘 다 1 이상이어야 한다"
        doubt
      fi
      ;;
    side)
      MK_SIDE=$((MK_SIDE+1))
      say "      🔵 **판정에 안 씁니다** — 번들에서 함께 찍어 ✗ 의 까닭을 가르는 데만 씁니다."
      ;;
  esac
done <<ENDMK
$(rows_of "$APPMARKS")
ENDMK
say "본 표식 ${MK_SEEN} (기대 $MARKS_WANT) · 기능 ${MK_FEAT}(기대 $MARKS_FEATURE_WANT) · 음성 ${MK_GONE}(기대 $MARKS_GONE_WANT) · 뒷걸음 ${MK_KEEP}(기대 $MARKS_KEEP_WANT) · 곁들이 ${MK_SIDE}(기대 $MARKS_SIDE_WANT)"
if [ "$MK_SEEN" = "$MARKS_WANT" ] && [ "$MK_FEAT" = "$MARKS_FEATURE_WANT" ] \
   && [ "$MK_GONE" = "$MARKS_GONE_WANT" ] && [ "$MK_KEEP" = "$MARKS_KEEP_WANT" ] \
   && [ "$MK_SIDE" = "$MARKS_SIDE_WANT" ]; then
  ok "표식 ${MARKS_WANT}개를 갈래별로 다 봤다 (표본이 비지 않았다)"
else
  bad "표식 수가 어긋난다 — APPMARKS 표가 깨졌다"
fi
say "🔴🔴 **포털의 기능 표식이 한글 하나뿐이고 번들에는 1건만 남습니다**(kinds.ts:101)."
say "   나머지 37 은 주석·시험이라 번들에서 지워집니다 — 🔴 **그 집의 진짜 판정은**"
say "   **도구 이미지**가 합니다(5-ㅅ)."

# 5-ㅅ. 🔴 도구 이미지용 표식
say ""
say "── 5-ㅅ. 🔴 **도구 이미지용 표식 다섯** — 세 집을 다 가린다 · 소스에서 먼저 센다"
say "🔴 도구에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탑니다 — 번들에서"
say "   「없다」가 「코드가 없다」와 같은 말이 아니므로 **여기서 한 번 더** 가릅니다."
say "🔴 **기준에 0줄이었다는 것도 git 에서 직접 셉니다**(적어 둔 값을 안 믿습니다)."
say "🔴 **과녁 다섯 다 기준판에도 있던 파일**입니다 — 새로 생긴 파일을 과녁으로 삼으면"
say "   「기준 0줄」이 **파일이 없어서 0** 인 것이라 아무것도 안 가릅니다."
say "🔵 **포털은 둘을 묻습니다** — 런타임 리터럴이 든 kinds.ts 와 **주석만 든**"
say "   sources.ts. 한쪽만 재면 「주석만 바뀐 판」과 못 가릅니다."
TM_SEEN=0; TM_OK=0
while IFS='|' read -r TK MK FILE WAS_WANT NOW_WANT; do
  [ -n "${TK:-}" ] || continue
  TM_SEEN=$((TM_SEEN+1))
  RK=$(repo_key_of "$TK")
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  if [ ! -f "$RD/$FILE" ]; then bad "$RN — $FILE 이 없다 (표식을 둘 자리가 없다)"; continue; fi
  if git -C "$RD" cat-file -e "$RB:$FILE" 2>/dev/null; then
    :
  else
    bad "$RN 의 과녁 파일이 기준판에 **없었다** — 그러면 기준 0줄은 아무것도 안 가른다"
    say "      🔴 기준판에도 있던 파일을 과녁으로 고르세요."
    doubt
    continue
  fi
  was=$(git -C "$RD" show "$RB:$FILE" 2>/dev/null </dev/null | grep -cF -- "$MK" || true)
  n=$(grep -cF -- "$MK" "$RD/$FILE" 2>/dev/null || true)
  say "$RN [$MK] in $FILE — 기준 ${was:-?}줄 → 지금 ${n:-?}줄 (기대 $WAS_WANT → $NOW_WANT)"
  if [ "${was:-x}" = "$WAS_WANT" ] && [ "${n:-x}" = "$NOW_WANT" ]; then
    TM_OK=$((TM_OK+1))
    ok "$RN 의 도구 표식이 **판을 가른다** (기준 ${WAS_WANT}줄 → 지금 ${NOW_WANT}줄)"
  elif [ "${was:-x}" != "$WAS_WANT" ]; then
    bad "$RN 의 기준판 그 파일에 그 글자가 ${was:-?}줄 있다 — $WAS_WANT 을 기대했다"
    say "      🔴 0 이 아니면 그 표식은 **이 판을 안 가릅니다.** 다른 글자를 고르세요."
    doubt
  else
    note "$RN 에서 그 글자가 ${n:-?}줄이다 — $NOW_WANT 을 기대했다. 사람이 보세요"
  fi
done <<ENDTM
$(rows_of "$TOOLMARKS")
ENDTM
say "본 표식 ${TM_SEEN} · 맞는 표식 ${TM_OK} (기대 $TOOLMARKS_WANT · $TOOLMARKS_WANT)"
[ "$TM_SEEN" = "$TOOLMARKS_WANT" ] && [ "$TM_OK" = "$TOOLMARKS_WANT" ] \
  && ok "도구 표식 ${TOOLMARKS_WANT}개를 다 봤다 (세 집을 다 가렸다)" \
  || bad "본 것 ${TM_SEEN} · 맞는 것 ${TM_OK} 다 — ${TOOLMARKS_WANT} 을 기대했다. TOOLMARKS 표가 깨졌다"
# 🔴 그 표식이 가리키는 **짝 파일**(새 파일 다섯)이 작업본에 있는가
TP_SEEN=0; TP_OK=0
while IFS='|' read -r TK PF; do
  [ -n "${TK:-}" ] || continue
  TP_SEEN=$((TP_SEEN+1))
  RD=$(repo_dir "$(repo_key_of "$TK")")
  if [ -f "$RD/$PF" ]; then TP_OK=$((TP_OK+1)); ok "짝 파일이 작업본에 있다 ($PF)"
  else bad "$PF 이 작업본에 **없다** — 화면이 import 에서 죽는다"; fi
done <<ENDTP
$(rows_of "$TOOLMARK_PAIRS")
ENDTP
say "짝 파일 — 본 것 ${TP_SEEN} · 있는 것 ${TP_OK} (기대 $TOOLMARK_PAIRS_WANT · $TOOLMARK_PAIRS_WANT)"
[ "$TP_SEEN" = "$TOOLMARK_PAIRS_WANT" ] && [ "$TP_OK" = "$TOOLMARK_PAIRS_WANT" ] \
  && ok "새 파일 ${TOOLMARK_PAIRS_WANT}장을 다 봤다" \
  || bad "본 것 ${TP_SEEN} · 있는 것 ${TP_OK} 다 — ${TOOLMARK_PAIRS_WANT} 을 기대했다"
say "🔵 **짝 파일 다섯이 전부 이번에 생긴 새 파일**입니다 — 과녁(옛 파일)이 「새 글자가"
say "   들어왔는가」를 재고, 짝이 「**새 파일이 담겼는가**」를 잽니다."
say "   🔵 **포털과 개선요청은 새 파일이 0장**이라 이 표에 줄이 없습니다 — 그것이 맞습니다."

# 5-ㅇ. 🔴🔴 시험 등록 — **집마다 방식이 넷 다 다르다**
say ""
say "── 5-ㅇ. 🔴🔴 시험 등록 — **집마다 방식이 넷 다 다르다**"
say "🔴 한 집의 방식을 다른 집에 베끼면 그 집의 시험 등록이 **아무 검사도 안 받습니다.**"
TESTWAY_SEEN=0

# ── ① RF이슈 — 시험 파일 머리말의 명령 줄이 곧 등록이다
say ""
say "   ── ① RF이슈 — **시험 파일 머리말의 명령 줄**이 곧 등록이다(설정 파일이 없다)"
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
tn=$(ls -1 "$TRD"/tools/*.test.js 2>/dev/null | wc -l | tr -d ' ')
tb=$(git -C "$TRD" ls-tree "$(repo_base trouble)" tools/ --name-only 2>/dev/null | grep -c '\.test\.js$' || true)
say "      시험 파일 — 기준 ${tb:-?}장 → 지금 ${tn:-?}장 (적어 둔 값 $TROUBLE_TESTS_WAS → $TROUBLE_TESTS_WANT)"
if [ "${tb:-x}" = "$TROUBLE_TESTS_WAS" ] && [ "${tn:-x}" = "$TROUBLE_TESTS_WANT" ]; then
  ok "RF이슈 시험 파일이 $TROUBLE_TESTS_WAS → $TROUBLE_TESTS_WANT 장으로 늘었다 (새 시험 하나)"
else
  bad "RF이슈 시험 파일이 ${tb:-?} → ${tn:-?} 장이다 — $TROUBLE_TESTS_WAS → $TROUBLE_TESTS_WANT 를 기대했다"
  doubt
fi
# 🔴 **등록은 머리말의 명령 줄이다** — 새 시험이 거기 적혀 있어야 돈다.
reg=0; regseen=0
for f in "$TRD"/tools/*.test.js; do
  [ -f "$f" ] || continue
  regseen=$((regseen+1))
  n=$(grep -cF -- "$TROUBLE_NEW_TEST" "$f" 2>/dev/null || true)
  [ "${n:-0}" -ge 1 ] 2>/dev/null && reg=$((reg+1)) || printf '        🔴 안 적힘 %s\n' "$f"
done
say "      새 시험 [$TROUBLE_NEW_TEST] 이 적힌 파일 ${reg} / 본 파일 ${regseen} (기대 $TROUBLE_TESTS_WANT · $TROUBLE_TESTS_WANT)"
if [ "$regseen" = "$TROUBLE_TESTS_WANT" ] && [ "$reg" = "$TROUBLE_TESTS_WANT" ]; then
  ok "🔴 **새 시험이 모든 시험 파일의 머리말 명령에 적혀 있다** (조용히 안 도는 시험이 없다)"
  say "        🔵 이 저장소에는 시험 목록을 들고 있는 설정 파일이 없습니다 — **그 명령이"
  say "           곧 등록**입니다(trips-api.test.js 머리말이 그렇게 적어 두었습니다)."
else
  bad "본 파일 ${regseen} · 적힌 파일 ${reg} 다 — ${TROUBLE_TESTS_WANT} 을 기대했다"
  say "        🔴 **빠뜨리면 그 시험은 오류 없이 조용히 안 돕니다.**"
  doubt
fi

# ── ② 휴가 — package.json 의 test:* 줄이 scripts/test-*.ts 를 하나씩 가리킨다
say ""
say "   ── ② 휴가 — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다"
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
lf=$(ls -1 "$LVD"/scripts/test-*.ts 2>/dev/null | wc -l | tr -d ' ')
lfb=$(git -C "$LVD" ls-tree "$(repo_base leave)" scripts/ --name-only 2>/dev/null | grep -c '^scripts/test-.*\.ts$' || true)
lr=$(grep -c '"test:' "$LVD/package.json" 2>/dev/null || true)
lrb=$(git -C "$LVD" show "$(repo_base leave):package.json" 2>/dev/null </dev/null | grep -c '"test:' || true)
say "      scripts/test-*.ts — 기준 ${lfb:-?} → 지금 ${lf:-?} (적어 둔 값 $LEAVE_TESTS_WAS → $LEAVE_TESTS_WANT)"
say "      package.json 의 \"test: 줄 — 기준 ${lrb:-?} → 지금 ${lr:-?} (🔴 **파일 수와 같아야 한다**)"
if [ "${lf:-x}" = "$LEAVE_TESTS_WANT" ] && [ "${lr:-x}" = "$LEAVE_TESTS_WANT" ] \
   && [ "${lfb:-x}" = "$LEAVE_TESTS_WAS" ] && [ "${lrb:-x}" = "$LEAVE_TESTS_WAS" ]; then
  ok "휴가 — 시험 파일 수와 등록 줄 수가 **둘 다 $LEAVE_TESTS_WAS → $LEAVE_TESTS_WANT** 로 함께 늘었다"
else
  bad "휴가 — 파일 ${lfb:-?}→${lf:-?} · 등록 ${lrb:-?}→${lr:-?} 다 (기대 $LEAVE_TESTS_WAS → $LEAVE_TESTS_WANT)"
  say "        🔴 **둘이 어긋나면 등록이 빠진 시험이 있다는 뜻**입니다."
  doubt
fi
# 🔴 **새 시험 하나가 실제로 적혀 있는가** — 줄 수만으로는 모른다.
n=$(grep -cF -- "$LEAVE_NEW_TEST" "$LVD/package.json" 2>/dev/null || true)
say "      새 시험 [$LEAVE_NEW_TEST] 이 package.json 에 ${n:-?}줄 (기대 1 이상)"
[ "${n:-0}" -ge 1 ] 2>/dev/null && ok "🔴 **새 시험이 등록돼 있다**" \
  || { bad "새 시험이 package.json 에 **없다** — 조용히 안 돈다"; doubt; }
# 🔴 **등록이 빠진 파일이 있는가** — 한 장씩 묻는다(줄 수가 같아도 짝이 어긋날 수 있다).
miss=0; seen=0
for f in "$LVD"/scripts/test-*.ts; do
  [ -f "$f" ] || continue
  seen=$((seen+1))
  rel="scripts/$(basename "$f")"
  n=$(grep -cF -- "$rel" "$LVD/package.json" 2>/dev/null || true)
  [ "${n:-0}" -ge 1 ] 2>/dev/null || { miss=$((miss+1)); printf '        🔴 안 적힘 %s\n' "$rel"; }
done
say "      한 장씩 물은 것 ${seen}장 · 안 적힌 것 ${miss}장 (기대 $LEAVE_TESTS_WANT · 0)"
[ "$seen" = "$LEAVE_TESTS_WANT" ] && [ "$miss" = "0" ] \
  && ok "휴가의 시험 ${LEAVE_TESTS_WANT}장이 **하나도 빠짐없이 적혀 있다**" \
  || bad "본 것 ${seen} · 안 적힌 것 ${miss} 다 — ${LEAVE_TESTS_WANT} · 0 을 기대했다"

# ── ③ 포털 — package.json 의 test 한 줄에 경로를 나열한다
say ""
say "   ── ③ 포털 — **package.json 의 test 한 줄에 경로를 나열**한다 (71번에서 되살렸다)"
say "      🔴 A/S 의 목록 파일 방식이나 재고의 글롭 방식으로 착각해 빼면 그 집의"
say "         시험 등록이 **아무 검사도 안 받습니다.**"
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
ap=$(count_test_paths < "$AUD/package.json")
apb=$(git -C "$AUD" show "$(repo_base auth):package.json" 2>/dev/null </dev/null | count_test_paths)
af=$(find "$AUD/src" -name "*.test.ts" 2>/dev/null | wc -l | tr -d ' ')
say "      test 줄의 경로 수 — 기준 ${apb:-?} → 지금 ${ap:-?} (적어 둔 값 $AUTH_TESTPATHS_WAS → $AUTH_TESTPATHS_WANT)"
say "      src 안 *.test.ts 파일 수 ${af:-?} (🔴 **경로 수와 같아야 한다**)"
if [ "${apb:-x}" = "$AUTH_TESTPATHS_WAS" ] && [ "${ap:-x}" = "$AUTH_TESTPATHS_WANT" ] && [ "${af:-x}" = "$AUTH_TESTPATHS_WANT" ]; then
  ok "포털 — 나열된 경로 ${AUTH_TESTPATHS_WANT}개와 실제 시험 파일 ${AUTH_TESTPATHS_WANT}장이 **딱 맞는다**"
  say "        🔵 **이번 범위에 새 시험이 0장**이라 수가 안 늘어난 것이 맞습니다"
  say "           (바뀐 12장은 전부 **이미 등록된** 시험입니다)."
else
  bad "포털 — 경로 ${apb:-?}→${ap:-?} · 파일 ${af:-?} 다 (기대 $AUTH_TESTPATHS_WAS → $AUTH_TESTPATHS_WANT · $AUTH_TESTPATHS_WANT)"
  say "        🔴 파일이 더 많으면 **등록이 빠진 시험**이 있다는 뜻입니다."
  doubt
fi
# 🔴 **바뀐 12장이 그 줄에 적혀 있는가** — 한 장씩 묻는다.
miss=0; seen=0
CHT=$(git -C "$AUD" diff --name-only "$(repo_base auth)..main" 2>/dev/null | tr -d '\r' | grep -E '\.test\.ts$' || true)
while IFS= read -r t; do
  [ -n "$t" ] || continue
  seen=$((seen+1))
  n=$(grep -cF -- "$t" "$AUD/package.json" 2>/dev/null || true)
  [ "${n:-0}" -ge 1 ] 2>/dev/null || { miss=$((miss+1)); printf '        🔴 안 적힘 %s\n' "$t"; }
done <<ENDAUTHT
$CHT
ENDAUTHT
say "      이번에 바뀐 시험 ${seen}장 · 안 적힌 것 ${miss}장 (기대 12 · 0)"
[ "$seen" = "12" ] && [ "$miss" = "0" ] \
  && ok "포털에서 **이번에 바뀐 시험 12장이 전부 그 줄에 적혀 있다**" \
  || bad "본 것 ${seen} · 안 적힌 것 ${miss} 다 — 12 · 0 을 기대했다"

# ── ④ 개선요청 — 목록 파일
say ""
say "   ── ④ 개선요청 — **목록 파일**(scripts/test-lists/unit.txt) · 적어야 돈다"
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
TL=$(cat "$IMD/$IMP_TESTLIST" 2>/dev/null | tr -d '\r')
il=$(printf '%s\n' "$TL" | grep -c . || true)
ilb=$(git -C "$IMD" show "$(repo_base improvements):$IMP_TESTLIST" 2>/dev/null </dev/null | tr -d '\r' | grep -c . || true)
say "      목록 줄 수 — 기준 ${ilb:-?} → 지금 ${il:-?} (적어 둔 값 $IMP_TESTLIST_LINES_WAS → $IMP_TESTLIST_LINES_WANT)"
if ! isnum "${il:-}" || [ "${il:-0}" -lt "$IMP_TESTLIST_MIN" ]; then
  bad "목록을 ${il:-못 읽음}줄밖에 못 읽었다 — 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 아래를 못 믿는다"
elif [ "${il}" -lt "${ilb:-0}" ] 2>/dev/null; then
  bad "목록이 ${ilb} → ${il} 로 **줄었다** — 🔴 누가 시험 등록을 **지웠다**"
  doubt
elif [ "${il:-x}" = "$IMP_TESTLIST_LINES_WANT" ] && [ "${ilb:-x}" = "$IMP_TESTLIST_LINES_WAS" ]; then
  ok "개선요청 목록이 ${IMP_TESTLIST_LINES_WANT}줄 **그대로다** (🔵 이번 범위에 새 시험이 0장이다)"
else
  note "개선요청 목록이 ${ilb:-?} → ${il:-?} 줄이다 — $IMP_TESTLIST_LINES_WAS → $IMP_TESTLIST_LINES_WANT 를 기대했다. 사람이 보세요"
fi
# 🔴 **바뀐 그 시험이 줄 전체로 적혀 있는가** · **없는 경로를 함께 묻는다**
if [ "${il:-0}" -ge "$IMP_TESTLIST_MIN" ] 2>/dev/null; then
  a=$(printf '%s\n' "$TL" | grep -cFx -- "$IMP_KEEP_TEST" || true)
  probe=$(printf '%s\n' "$TL" | grep -cFx -- "$PROBE_MISS" || true)
  say "      [$IMP_KEEP_TEST] 줄 전체 일치 ${a:-?}(기대 1 이상) · 없는 경로 ${probe:-?}줄(기대 0)"
  if [ "${probe:-1}" != "0" ]; then
    bad "**없는 경로가 목록에 있다고 나왔다** — 줄 전체 일치가 깨졌다. 위 수도 못 믿는다"
  elif [ "${a:-0}" -ge 1 ] 2>/dev/null; then
    ok "🔴 **이번에 바뀐 시험이 목록에 적혀 있다** (조용히 안 도는 시험이 없다)"
  else
    bad "그 시험이 목록에 **없다** — 🔴 **오류 없이 조용히 안 돈다**"
    doubt
  fi
  # 🔴 목록의 모든 경로가 실제로 있는가 — 없는 파일이 적혀 있으면 npm test 가 깨진다.
  miss=0; seen=0
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "$p" in '#'*) continue ;; esac
    seen=$((seen+1))
    [ -f "$IMD/$p" ] || { miss=$((miss+1)); printf '        🔴 파일 없음 %s\n' "$p"; }
  done <<ENDIMPL
$TL
ENDIMPL
  say "      목록의 경로 ${seen}개 · 파일이 없는 것 ${miss}개 (기대 23 · 0)"
  [ "$seen" = "23" ] && [ "$miss" = "0" ] \
    && ok "목록의 경로 23개가 **전부 실제로 있다**" \
    || note "경로 ${seen}개 · 없는 것 ${miss}개다 — 23 · 0 을 기대했다. 사람이 보세요"
fi
say ""
say "   본 등록 방식 ${TESTWAY_SEEN}가지 (기대 4)"
[ "$TESTWAY_SEEN" = "4" ] && ok "시험 등록을 **네 가지 방식으로 다 봤다** (표본이 비지 않았다)" \
  || bad "등록 방식을 ${TESTWAY_SEEN}가지만 봤다 — 4가지를 기대했다"

# ── 6. 태그 ───────────────────────────────────────────────────────────
#   🔴 **기대값이 모드마다 뒤집힌다.**
if [ "$MODE" = "--verify" ]; then
  step "6. 태그가 **있나** — --verify 는 이미 구운 것을 다시 재는 모드다"
else
  step "6. 태그가 이미 있나 — 같은 태그를 다시 구우면 **되돌릴 판이 사라진다**"
fi
IMG_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  TAG=$(field "$r" 3)
  IMG_SEEN=$((IMG_SEEN+1))
  if docker image inspect "$TAG" >/dev/null 2>&1; then
    if [ "$MODE" = "--verify" ]; then ok "$TAG 가 있다 (이것을 다시 잰다)"
    else
      bad "$TAG 가 **이미 있다** — 다른 판을 그 태그로 덮으면 되돌릴 것이 없어진다"
      say "      🔵 이미 구우셨다면 **다시 굽지 말고** --verify 로 그것을 재세요."
      say "      → 정말 지우려면: docker image rm $TAG"
    fi
  else
    if [ "$MODE" = "--verify" ]; then bad "$TAG 가 **없다** — --verify 는 구운 뒤에 쓰는 모드다"
    else ok "$TAG 가 아직 없다 (새로 굽는다)"; fi
  fi
done <<ENDIMG1
$(rows_of "$IMAGES")
ENDIMG1
[ "$IMG_SEEN" = "$HOWMANY" ] && ok "태그 ${HOWMANY}개를 다 봤다 (표본이 비지 않았다)" \
  || bad "태그를 ${IMG_SEEN}개만 봤다 — ${HOWMANY}개를 기대했다. IMAGES 표가 깨졌다"
say ""
say "🔵 되돌릴 옛 판이 개발 PC 에 있는지도 찍습니다(없어도 막지 않습니다 — NAS 에 있으면 됩니다)."
OLD_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  OLD_SEEN=$((OLD_SEEN+1))
  PT=$(field "$r" 5)
  OLDTAG=$(printf '%s' "${PT%.tar}" | sed 's/-\([0-9][0-9.]*\)$/:\1/')
  if docker image inspect "$OLDTAG" >/dev/null 2>&1; then say "옛 판 있음 $OLDTAG"
  else say "옛 판 없음 $OLDTAG (개발 PC 에만 없는 것일 수 있습니다)"; fi
done <<ENDIMG2
$(rows_of "$IMAGES")
ENDIMG2
[ "$OLD_SEEN" = "$HOWMANY" ] && ok "옛 판 ${HOWMANY}개를 다 찍었다" \
  || bad "옛 판을 ${OLD_SEEN}개만 찍었다"

# ── 7. 산출물을 둘 자리 + 🔴 dev 서버 ────────────────────────────────
step "7. 산출물을 둘 자리"
if [ -d "$OUT" ]; then
  n=$(ls -1 "$OUT" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$MODE" = "--verify" ]; then
    say "$OUT 안 ${n}개 (--verify 는 **이미 구운 뒤**라 차 있는 것이 정상입니다)"
    ls -1 "$OUT" 2>/dev/null | head -15 | sed 's/^/        /'
    if [ "${n:-0}" -ge 1 ] 2>/dev/null; then ok "산출물 폴더에 파일이 ${n}개 있다"
    else bad "산출물 폴더가 비었다 — --verify 는 구운 뒤에 쓰는 모드다"; fi
  elif [ "${n:-0}" = "0" ]; then ok "$OUT 가 있고 비어 있다"
  else
    note "$OUT 에 이미 파일이 ${n}개 있다 — 아래를 보세요"
    ls -1 "$OUT" | head -15 | sed 's/^/        /'
    say "      🔴 **옛 tar 가 섞여 있으면 보낼 때 헷갈립니다.** 보내기 전에 지우세요."
    say "      🔴🔴 **이번 판은 묶음을 안 만듭니다** — as-migrations.tar.gz 가 보이면 지우세요."
  fi
else
  say "$OUT 가 아직 없다 — --go 때 만든다 (--check 는 아무것도 안 만든다)"
  ok "산출물 자리를 쓸 수 있다"
fi
# 🔴 7-ㄴ. dev 서버 — 🔵 **떠 있는 것이 정상이다**
say ""
say "── 7-ㄴ. dev 서버 — **막지는 않는다. 값으로 찍는다**"
say "🔵 docker build 는 dev 서버를 안 내려도 됩니다(5-ㄴ)."
say "🔵 **넷(7331·3700·3500·3100)과 DB 둘(5442·5444)이 떠 있는 것이 정상입니다** —"
say "   🔴 **끄지 마세요.**"
PORT_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  PORT_SEEN=$((PORT_SEEN+1))
  pn=$(field "$r" 6); nm=$(field "$r" 3)
  if netstat -an 2>/dev/null | grep -q "[:.]$pn[^0-9].*LISTEN"; then
    say "$nm dev 서버 ($pn) — **떠 있다** (🔵 정상입니다)"
  else
    say "$nm dev 서버 ($pn) — 안 떠 있다"
  fi
done <<ENDPORT
$(rows_of "$REPOS")
ENDPORT
for pn in $DB_PORTS; do
  PORT_SEEN=$((PORT_SEEN+1))
  if netstat -an 2>/dev/null | grep -q "[:.]$pn[^0-9].*LISTEN"; then
    say "개발 DB ($pn) — **떠 있다** (🔵 정상입니다)"
  else
    say "개발 DB ($pn) — 안 떠 있다"
  fi
done
[ "$PORT_SEEN" = "$PORTS_WANT" ] && ok "포트 ${PORTS_WANT}개를 다 봤다" \
  || bad "포트를 ${PORT_SEEN}개만 봤다 — ${PORTS_WANT}개를 기대했다"
say "🔴 **next dev 는 포트가 차면 조용히 옆으로 비켜섭니다** — 위 수만으로 「안 떠 있다」를"
say "   단정하지 마세요. 이 줄은 판정에 쓰이지 않습니다."

printf '\n%s\n' "────────────────────────────────────────────────────────────"
printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
}

# ══════════════════════════════════════════════════════════════════════
# ══ 이미지 안을 재는 길 — 🔴 **갈래마다 다른 것을 잰다** ══════════════
# ══════════════════════════════════════════════════════════════════════
#   🔴 **세 갈래다**(75번은 둘이었다):
#     · -     Next 앱 — **번들**이다(소스가 없다 · minify 를 탄다)
#     · raw   RF이슈 앱 — 🔴 **날소스**다(server.js·tools/ 가 글자 그대로 있다)
#     · tools 도구 — 소스가 글자 그대로 있고 **drizzle/ 가 들어 있다**
#   🔴🔴 **drizzle 의 기대값이 A/S 와 정반대다** — A/S 도구는 **0장**이어야 했고
#      이 셋은 **5·11·4장**이어야 한다. 한 잣대로 뭉뚱그리면 가짜 ✗ 가 난다.
IMGFAIL=0
INSIDE_RAN=0
dock() { dockr run --rm --entrypoint sh "$@" 2>/dev/null | tr -d '\r'; }

# 🔴 이미지 안 .sql 기대값 — **집마다 다르다**(MIGS 표에서 꺼낸다).
img_sql_want() { # 1 저장소 열쇠
  field "$(row_by_key "$MIGS" "$1")" 2
}
# 🔴 핵심 파일 표본 — **이미지마다 다르다.**
key_files() { # 1 이미지 열쇠
  case "$1" in
    trouble)           printf '%s' "$TROUBLE_KEY_FILES" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES" ;;
    improvementstools) printf '%s' "$IMP_IMG_KEY_FILES" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES" ;;
  esac
}
key_files_want() { # 1 이미지 열쇠
  case "$1" in
    trouble)           printf '%s' "$TROUBLE_KEY_FILES_WANT" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES_WANT" ;;
    improvementstools) printf '%s' "$IMP_IMG_KEY_FILES_WANT" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES_WANT" ;;
  esac
}

# 🔴 목록 하나를 이미지 안에서 한 장씩 묻는다 — **없는 경로 하나를 함께** 묻는다.
#    🔴 set -f 로 글롭을 끈다. **휴가 목록에는 괄호가 든 경로가 둘 있다** —
#       set -f 가 없으면 그 줄이 파일 이름 확장으로 읽혀 **없는 것으로 나온다.**
ask_files() { # 1 태그 2 목록 3 기대 수 4 사람이 부르는 말
  local v got seen probe
  v=$(dockr run --rm -e DSS_FILES="$2" -e DSS_MISS="$PROBE_MISS" --entrypoint sh "$1" -c \
    'set -f; printf "%s\n%s\n" "$DSS_FILES" "$DSS_MISS" | while IFS= read -r f; do [ -n "$f" ] || continue; if [ -f "/app/$f" ]; then echo "yes $f"; else echo "no  $f"; fi; done' 2>/dev/null | tr -d '\r')
  printf '%s\n' "$v" | sed 's/^/        /'
  seen=$(printf '%s\n' "$v" | grep -c '^\(yes\|no \)' || true)
  got=$(printf '%s\n' "$v" | grep -c '^yes ' || true)
  probe=$(printf '%s\n' "$v" | grep -c "^no  $PROBE_MISS" || true)
  printf '      %s — 본 것 %s · 있는 것 %s (기대 %s · %s) · 없는 경로가 no 로 나왔나 %s(기대 1)\n' \
    "$4" "${seen:-0}" "${got:-0}" "$(( $3 + 1 ))" "$3" "${probe:-0}"
  if [ "${probe:-0}" != "1" ]; then
    printf '  ✗ **없는 경로가 no 로 안 나왔다** — 「무조건 yes」인 검사다. 위 yes 도 못 믿는다\n'; IMGFAIL=1
  elif [ "${seen:-0}" = "$(( $3 + 1 ))" ] && [ "${got:-0}" = "$3" ]; then
    printf '  ✓ %s %s장이 다 담겼다 (표본이 비지 않았다)\n' "$4" "$3"
  else
    printf '  ✗ 본 것 %s · 있는 것 %s 다 — %s 를 기대했다\n' "${seen:-0}" "${got:-0}" "$3"; IMGFAIL=1
    printf '%s\n' "      🔴 본 것이 모자라면 **목록을 넘기는 길이 끊긴 것**(글롭 함정)이고,"
    printf '%s\n' "         있는 것만 모자라면 **옛 소스가 담긴 이미지**입니다."
  fi
}

# 🔴 번들 안에서 글자 하나를 센다 — **.next/server 와 .next/static 을 둘 다** 본다.
bundle_count() { # 1 태그 2 글자 → "server static"
  dockr run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF "$M" /app/.next/static 2>/dev/null | wc -l)"' 2>/dev/null | tr -d '\r'
}
# 🔵 **RF이슈 전용** — 그 이미지는 날소스라 /app 을 통째로 센다.
raw_count() { # 1 태그 2 글자 → "파일수 0"
  dockr run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s 0\n" "$(grep -rlF "$M" /app/server.js /app/tools /app/public 2>/dev/null | wc -l)"' 2>/dev/null | tr -d '\r'
}
# 🔴 갈래에 따라 「있어야 한다」와 「없어야 한다」가 뒤집힌다.
mark_in_image() { # 1 태그 2 갈래(-|raw) 3 kind 4 글자 5 사람이 읽을 말
  local v s t sum
  if [ "$2" = "raw" ]; then v=$(raw_count "$1" "$4"); else v=$(bundle_count "$1" "$4"); fi
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  if ! isnum "${s:-}" || ! isnum "${t:-}"; then
    printf '      [%s] — 못 읽었다 (받은 값 [%s])\n' "$4" "${v:-}"
    printf '  ✗ %s — **못 쟀다.** 1-ㄴ 절(경로 번역)이 ✓ 였는지 보세요\n' "$5"; IMGFAIL=1
    return
  fi
  sum=$((s + t))
  if [ "$2" = "raw" ]; then
    printf '      [%s] — /app 안 %s개 (날소스)\n' "$4" "$s"
  else
    printf '      [%s] — .next/server %s개 · .next/static %s개 (합 %s)\n' "$4" "$s" "$t" "$sum"
  fi
  case "$3" in
    gone)
      if [ "$sum" = "0" ]; then printf '  ✓ %s — **없다**(옛 이름이 사라졌다)\n' "$5"
      else
        printf '  ✗ %s — **아직 %s개 있다.** 이름이 덜 바뀐 판이다\n' "$5" "$sum"; IMGFAIL=1
        printf '%s\n' "      🔵 **@dss/ui 에는 그 글자가 없습니다**[실측 2026-12-02 · 주석 둘뿐]"
        printf '%s\n' "         — 그러니 그 수는 **이 집의 코드**에서 온 것입니다."
      fi ;;
    *)
      if [ "$sum" -ge 1 ]; then printf '  ✓ %s\n' "$5"
      else
        printf '  ✗ %s — **없다.** 올리지 마세요\n' "$5"; IMGFAIL=1
        printf '%s\n' "      🔵 **검사 자신을 먼저 의심하세요.** 🔴 **이 파일의 표식은 번들에서 한 번도"
        printf '%s\n' "         안 세어 봤습니다** — 이 판은 굽기 전에 쓰였고 여기가 **처음** 세는 자리입니다."
        printf '%s\n' "      🔴 **그 글자가 한글이면 1-ㄷ 절부터 보세요** — ASCII 표식(tripsFeed ·"
        printf '%s\n' "         TRIPS_FEED_PATH · \"unreachable\")이 ✓ 인데 **한글만 0** 이면 그것은"
        printf '%s\n' "         **검사 탓**입니다(이미지를 되돌리지 마세요)."
        printf '%s\n' "      🔴 **포털은 번들에 1건뿐입니다**(kinds.ts:101) — 나머지 37 은 주석·시험이라"
        printf '%s\n' "         지워집니다. 그 집의 진짜 판정은 **도구 이미지**가 합니다."
        printf '%s\n' "      🔴 **코드 줄에서 따온 글자는 번들에 안 남습니다** — 지역 이름은 minify 가"
        printf '%s\n' "         갈아 치우고 export 이름은 웹팩이 줄입니다(71번의 그 실물)."
      fi ;;
  esac
}
# 🔵 **판정에 안 쓰고 찍기만 하는 곁들이.**
mark_note() { # 1 태그 2 갈래 3 글자 4 말
  local v s t
  if [ "$2" = "raw" ]; then v=$(raw_count "$1" "$3"); else v=$(bundle_count "$1" "$3"); fi
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '      [%s] — %s / %s (🔵 **판정에 안 씀** — %s)\n' "$3" "${s:-?}" "${t:-?}" "$4"
}

# 🔴 npm 명령을 **값으로 받아 본다** — Missing script 와 Cannot find module 을 가른다.
npm_probe() { # 1 태그 2 명령
  local v
  v=$(dockr run --rm --entrypoint sh "$1" -c "cd /app && npm run $2 2>&1 | head -40" 2>&1 | tr -d '\r')
  if printf '%s' "$v" | grep -qE 'Missing script|missing script'; then
    printf '  ✗ npm run %s — **Missing script** (41번과 같은 실패다)\n' "$2"; IMGFAIL=1
    printf '%s\n' "$v" | head -15 | sed 's/^/        /'
  elif printf '%s' "$v" | grep -qE 'Cannot find module|ERR_MODULE_NOT_FOUND|Cannot find package'; then
    printf '  ✗ npm run %s 가 모듈을 못 찾는다 — 이미지에 담긴 것이 모자란다\n' "$2"; IMGFAIL=1
    printf '%s\n' "$v" | head -15 | sed 's/^/        /'
  elif printf '%s' "$v" | grep -qiE 'DATABASE_URL|환경변수|connection string|ECONNREFUSED|getaddrinfo|AUTH_|PORTAL_|SSO_|required params for Postgres driver'; then
    printf '  ✓ npm run %s 가 import 까지 갔고 바깥에는 안 닿았다 (기대한 답)\n' "$2"
    # 🔴🔴 **2026-12-02 · 첫 --verify 에서 ⚠️ 둘이 났고 그것은 검사 쪽이 좁았던 것이다.**
    #    [실측] 휴가·개선요청 도구는 「Error  Please provide required params for Postgres
    #    driver: [x] url: ''」 로 멈추고, 포털 도구만 「DATABASE_URL is not set」 로 멈춘다 —
    #    **같은 뜻의 다른 말**이다(앞의 둘은 drizzle-kit 이, 뒤의 하나는 그 집
    #    drizzle.config.ts 가 먼저 던진다). 🔵 그래서 앞의 말을 기대값에 더했다.
    # 🔵 **이 답이 증명하는 것과 아닌 것을 갈라 둔다:**
    #    증명한다 — tools 스테이지가 돌고 · 그 npm 명령이 있고 · drizzle-kit 이 있고 ·
    #               /app/drizzle.config.ts 를 **읽었다**(Missing script 도 Cannot find
    #               module 도 아니다).
    #    🔴 **증명 못 한다** — 스키마 전체의 import 가 닫혔는지는 **모른다**(migrate 는
    #       url 이 없으면 거기서 돌아선다). 그 판정은 **NAS 의 --migrate** 가 한다 —
    #       거기서는 진짜 주소가 있어 끝까지 돈다(76-deploy.sh 6-ㄹ).
  else
    printf '  ⚠️ npm run %s 의 답이 기대와 다르다 — 아래 15줄을 사람이 보세요\n' "$2"
    printf '%s\n' "$v" | head -15 | sed 's/^/        /'
  fi
}

# ══════════════════════════════════════════════════════════════════════
# ══ 🔴 이미지 **안**을 세는 함수 — 굽기와 --verify 가 **함께 쓴다** ══
# ══════════════════════════════════════════════════════════════════════
#   🔴 **두 벌로 적지 않는다.** 두 벌이면 한쪽만 고쳐져 어긋난다.
#   🔵 바깥에 IMGFAIL 을 남긴다(local 로 가리지 않는다).
inside_check() { # 1 이미지 열쇠 2 태그 3 타깃(-|raw|tools)
  # 🔴 **몇 번 실제로 돌았는지 센다.** [실측 2026-11-18] 이 함수를 쓰는 자리보다
  #    **뒤에** 정의해 두었더니 「command not found」만 찍히고 --verify 가
  #    **✗ 0 으로 통과**했다. 아무것도 안 재는 ✓ 의 실물이다.
  INSIDE_RAN=$((INSIDE_RAN + 1))
  KEY=$1; TAG=$2; TGT=$3
  IMGFAIL=0
  RK=$(repo_key_of "$KEY")
  PR=$(row_by_key "$PUBLIC_WANT" "$RK")
  PW=$(field "$PR" 2); PN_WANT=$(field "$PR" 3); PMIN=$(field "$PR" 4)

  if [ "$TGT" = "tools" ]; then
    # ── 도구 이미지 (소스가 글자 그대로 있다 · drizzle/ 가 들어 있다)
    printf '\n    ── %s 안을 센다 (**소스가 글자 그대로** 있다)\n' "$TAG"
    v=$(dock "$TAG" -c "test -f /app/package.json && echo yes || echo no")
    printf '      /app/package.json: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ tools 스테이지가 맞다\n'
    else printf '  ✗ /app/package.json 이 없다 — **runner 를 구웠다.** --target tools 를 빠뜨렸다\n'; IMGFAIL=1; fi
    v=$(dock "$TAG" -c "test -d /app/node_modules/drizzle-kit && echo yes || echo no")
    printf '      /app/node_modules/drizzle-kit: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ drizzle-kit 이 있다 (db:migrate 가 이것으로 돈다)\n'
    else printf '  ✗ drizzle-kit 이 없다 — **db:migrate 가 그 자리에서 죽는다.** 올리지 마세요\n'; IMGFAIL=1; fi
    # 🔴🔴 **drizzle 안 .sql 수 — A/S 와 정반대다.**
    W=$(img_sql_want "$RK")
    v=$(dock "$TAG" -c "ls /app/drizzle/*.sql 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
    j=$(dock "$TAG" -c "grep -o '\"idx\"' /app/drizzle/meta/_journal.json 2>/dev/null | wc -l"); j=$(printf '%s' "$j" | tr -d ' ')
    printf '      /app/drizzle 안 .sql: %s장 · idx %s개 (기대 %s · %s — 🔴 **이미지가 정본이다**)\n' "${v:-?}" "${j:-?}" "$W" "$W"
    if [ "${v:-x}" = "$W" ] && [ "${j:-x}" = "$W" ]; then
      printf '  ✓ 마이그레이션 %s장이 **이미지 안에** 구워졌다 (목록도 %s개다)\n' "$W" "$W"
      printf '%s\n' "      🔴 **A/S 는 여기가 0장이어야 했습니다**(볼륨이 정본) — 한 잣대로 뭉뚱그리면"
      printf '%s\n' "         둘 중 하나가 반드시 가짜 ✗ 입니다(69-deploy.sh 의 그 경고)."
    else
      printf '  ✗ .sql %s장 · idx %s개다 — %s 를 기대했다\n' "${v:-?}" "${j:-?}" "$W"; IMGFAIL=1
      printf '%s\n' "      🔴 .dockerignore 가 drizzle/ 을 막으면 **빈 폴더가 담기고** 적용이 0건으로"
      printf '%s\n' "         조용히 끝납니다. 🔴 수가 다르면 **옛 소스를 구운 것**입니다."
    fi
    # 🔴 도구 표식 — 이 이미지 몫만 고리로 돈다.
    TMRAN=0
    TMW=$(field "$(row_by_key "$TOOLMARKS_PER" "$KEY")" 2)
    while IFS='|' read -r TK TMK TMF TMWAS TMNOW; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$KEY" ] || continue
      TMRAN=$((TMRAN+1))
      v=$(dockr run --rm -e M="$TMK" -e F="$TMF" --entrypoint sh "$TAG" -c \
        'p="/app/$F"; if [ -f "$p" ]; then printf "hit %s\n" "$(grep -cF -- "$M" "$p")"; else printf "missing 0\n"; fi' 2>/dev/null | tr -d '\r')
      tst=$(printf '%s' "$v" | awk '{print $1}'); tn=$(printf '%s' "$v" | awk '{print $2}')
      printf '      도구 표식 [%s] in %s — 파일 %s · 그 글자 %s줄 (기대 hit · %s)\n' \
        "$TMK" "$TMF" "${tst:-못 읽음}" "${tn:-?}" "$TMNOW"
      if [ "${tst:-}" = "hit" ] && [ "${tn:-0}" -ge 1 ] 2>/dev/null; then
        printf '  ✓ **그 갈래의 코드가 담겼다** (%s줄)\n' "$tn"
        [ "${tn}" = "$TMNOW" ] || printf '  ⚠️ 그 글자가 %s줄입니다 — %s 를 기대했습니다. 사람이 보세요\n' "$tn" "$TMNOW"
      elif [ "${tst:-}" = "hit" ]; then
        printf '  ✗ 그 파일은 있는데 그 글자가 **0줄**이다 — **옛 소스가 담긴 이미지다**\n'; IMGFAIL=1
      elif [ "${tst:-}" = "missing" ]; then
        printf '  ✗ 그 파일 자체가 이미지에 없다 — src/ 가 온전히 안 담겼다\n'; IMGFAIL=1
        printf '%s\n' "      🔵 **경로 번역부터 의심하세요** — 1-ㄴ 절이 ✓ 였는지 보세요."
      else
        printf '  ✗ 못 읽었다 (받은 값 [%s])\n' "${v:-}"; IMGFAIL=1
      fi
    done <<ENDTMIMG
$(rows_of "$TOOLMARKS")
ENDTMIMG
    printf '      이 이미지에서 돈 도구 표식 %s개 (기대 %s)\n' "$TMRAN" "${TMW:-?}"
    if [ "$TMRAN" = "${TMW:-x}" ]; then
      printf '  ✓ 도구 표식 %s개를 다 돌았다\n' "$TMW"
    else
      printf '  ✗ 도구 표식을 %s개만 돌았다 — %s개를 기대했다. **한 자리가 아무 검사도 안 받았다**\n' "$TMRAN" "${TMW:-?}"; IMGFAIL=1
    fi
    # 🔴 핵심 파일 표본
    ask_files "$TAG" "$(key_files "$KEY")" "$(key_files_want "$KEY")" "$(repo_name "$RK") 의 핵심 파일"
    # 🔴🔴 **vendor 기대값이 집마다 정반대다.**
    v=$(dock "$TAG" -c 'if [ -d /app/vendor/dss-ui/src ]; then printf "yes %s\n" "$(ls -1 /app/vendor/dss-ui/src 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    vst=$(printf '%s' "$v" | awk '{print $1}'); vn=$(printf '%s' "$v" | awk '{print $2}')
    case "$KEY" in
      leavetools)
        printf '      /app/vendor/dss-ui/src: %s (파일 %s개 · 🔴 **휴가 도구는 담아야 한다**)\n' "${vst:-못 읽음}" "${vn:-?}"
        if [ "${vst:-}" = "yes" ] && [ "${vn:-0}" -ge 1 ] 2>/dev/null; then
          printf '  ✓ 휴가 도구에 @dss/ui 가 담겼다 (src 가 그것을 import 한다)\n'
        else
          printf '  ✗ 휴가 도구에 vendor/dss-ui 가 **없다** — Cannot find module 이 난다\n'; IMGFAIL=1
        fi ;;
      *)
        printf '      /app/vendor/dss-ui/src: %s (🔴 **이 집은 없는 것이 정상이다**)\n' "${vst:-못 읽음}"
        if [ "${vst:-}" = "no" ]; then
          printf '  ✓ vendor 를 안 담았다 (그 도구가 타는 길에 @dss/ui 가 없다[실측])\n'
        else
          printf '  ⚠️ vendor 가 담겼다 — 이 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요\n'
        fi ;;
    esac
    npm_probe "$TAG" db:migrate
    printf '%s\n' "      🔵 **이번 판은 db:migrate 가 올릴 것이 0건입니다.** 🔴 여기서 재는 것은"
    printf '%s\n' "         「그 명령이 **import 까지 가는가**」뿐입니다 — 개발 PC 에서는 운영 DB 에"
    printf '%s\n' "         못 닿습니다. DATABASE_URL 쪽 답이 **기대한 답**입니다."
  elif [ "$TGT" = "raw" ]; then
    # ── RF이슈 앱 이미지 (🔴 날소스다 — .next 가 없다)
    printf '\n    ── %s 안을 센다 (🔴 **날소스**다 — 번들이 아니다)\n' "$TAG"
    v=$(dock "$TAG" -c "test -f /app/server.js && echo yes || echo no")
    printf '      /app/server.js: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ server.js 가 있다 (node server.js 로 돈다)\n'
    else printf '  ✗ /app/server.js 가 없다 — **엉뚱한 것을 구웠다.** 올리지 마세요\n'; IMGFAIL=1; fi
    # 🔴 **package.json 이 없어야 한다** — 그것이 이 집의 생김새다.
    v=$(dock "$TAG" -c "test -f /app/package.json && echo yes || echo no")
    printf '      /app/package.json: %s (🔴 **기대 no** — 이 집은 외부 패키지가 0개다)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "no" ]; then printf '  ✓ package.json 이 없다 (도구 이미지가 없는 까닭 — 전제 그대로)\n'
    else printf '  ✗ package.json 이 **있다** — 이 집의 전제가 바뀌었다. 사람이 보세요\n'; IMGFAIL=1; fi
    # 🔴 tools/ 가 통째로 담겼는가 — .dockerignore 가 막으면 빈 채로 구워진다.
    v=$(dock "$TAG" -c "ls -1 /app/tools 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
    printf '      /app/tools 안 파일: %s개 (기대 30 이상)\n' "${v:-?}"
    if isnum "${v:-}" && [ "${v:-0}" -ge 30 ]; then printf '  ✓ tools/ 가 통째로 담겼다 (%s개)\n' "$v"
    else printf '  ✗ tools/ 가 %s개다 — .dockerignore 가 막았거나 COPY 가 어긋났다\n' "${v:-?}"; IMGFAIL=1; fi
    # 🔴🔴 **data/ 가 이미지에 들어가면 안 된다** — 운영에서는 볼륨이 붙는다.
    v=$(dock "$TAG" -c "ls -1 /app/data 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
    printf '      /app/data 안 파일: %s개 (🔴 **기대 0** — 운영에서는 볼륨이 붙는다)\n' "${v:-?}"
    if isnum "${v:-}" && [ "${v:-1}" = "0" ]; then
      printf '  ✓ data/ 가 비어 있다 (볼륨이 정본이다)\n'
      printf '%s\n' "      🟢 **운영의 그 볼륨은 안 덮입니다**(/volume1/dss/rf-trouble-data) —"
      printf '%s\n' "         🔴 trips.json 과 .session-secret 이 거기 있습니다. 그 폴더가 사라지면"
      printf '%s\n' "         **로그인한 사람이 한꺼번에 풀립니다.**"
    else printf '  ✗ /app/data 에 %s개가 들어 있다 — 업무 자료가 이미지에 구워졌다. 올리지 마세요\n' "${v:-?}"; IMGFAIL=1; fi
    # public/
    v=$(dock "$TAG" -c 'if [ -d /app/public ]; then printf "yes %s\n" "$(ls -1 /app/public 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    pst=$(printf '%s' "$v" | awk '{print $1}'); pn=$(printf '%s' "$v" | awk '{print $2}')
    printf '      /app/public: %s (파일 %s개 · 기대 %s · 참고 %s개 · 판정 최솟값 %s)\n' \
      "${pst:-못 읽음}" "${pn:-?}" "${PW:-?}" "${PN_WANT:-?}" "${PMIN:-?}"
    if [ "${pst:-}" = "${PW:-}" ] && [ "${pn:-0}" -ge "${PMIN:-1}" ] 2>/dev/null; then
      printf '  ✓ public/ 이 담겼다 (%s개)\n' "$pn"
    else
      printf '  ✗ /app/public 이 %s · %s개다 — %s · %s개 이상을 기대했다\n' "${pst:-?}" "${pn:-?}" "${PW:-?}" "${PMIN:-1}"; IMGFAIL=1
    fi
    # 🔴 표식 — **날소스라 소스 수와 같아야 한다**
    MKRAN=0
    MW=$(field "$(row_by_key "$MARKS_JUDGE" "$RK")" 2)
    while IFS='|' read -r R K M N; do
      [ -n "${R:-}" ] || continue
      [ "$R" = "$RK" ] || continue
      case "$K" in
        feature) MKRAN=$((MKRAN+1)); mark_in_image "$TAG" raw feature "$M" "날소스에 **이번 판의 글자**가 있다 ($N)" ;;
        gone)    MKRAN=$((MKRAN+1)); mark_in_image "$TAG" raw gone    "$M" "옛 글자가 **사라졌다** ($N)" ;;
        keep)    MKRAN=$((MKRAN+1)); mark_in_image "$TAG" raw keep    "$M" "지난 판이 올린 글자가 그대로 있다 ($N)" ;;
        side)    mark_note "$TAG" raw "$M" "$N" ;;
      esac
    done <<ENDRAWM
$(rows_of "$APPMARKS")
ENDRAWM
    printf '      이 집에서 **판정에 쓴 표식** %s개 (기대 %s)\n' "$MKRAN" "${MW:-?}"
    if [ "$MKRAN" = "${MW:-x}" ]; then
      printf '  ✓ %s 표식 %s개를 다 돌았다 (표본이 비지 않았다)\n' "$RK" "$MW"
      printf '%s\n' "      🔵 **이 집은 minify 가 없습니다** — 소스에서 센 수와 이미지에서 센 수가"
      printf '%s\n' "         **같아야** 합니다(5-ㅂ 의 수와 맞대 보세요)."
    else
      printf '  ✗ %s 표식을 %s개만 돌았다 — %s개를 기대했다. APPMARKS 표가 깨졌다\n' "$RK" "$MKRAN" "${MW:-?}"; IMGFAIL=1
    fi
    ask_files "$TAG" "$(key_files "$KEY")" "$(key_files_want "$KEY")" "$(repo_name "$RK") 의 핵심 파일"
  else
    # ── Next 앱 이미지 (번들이다 — 소스가 없다)
    printf '\n    ── %s 안을 센다 (**번들**이다 — 소스가 없다)\n' "$TAG"
    v=$(dock "$TAG" -c "test -f /app/server.js && echo yes || echo no")
    printf '      /app/server.js: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ runner 스테이지가 맞다 (node server.js 를 안다)\n'
    else printf '  ✗ /app/server.js 가 없다 — **runner 가 아닌 것을 구웠다.** 올리지 마세요\n'; IMGFAIL=1; fi
    # 🔴🔴 **public/ 의 기대값이 집마다 다르다** — 휴가·개선요청은 **비어 보이는 것이 정상**이다.
    v=$(dock "$TAG" -c 'if [ -d /app/public ]; then printf "yes %s\n" "$(ls -1 /app/public 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    pst=$(printf '%s' "$v" | awk '{print $1}'); pn=$(printf '%s' "$v" | awk '{print $2}')
    printf '      /app/public: %s (파일 %s개 · 기대 %s · 참고 %s개 · 판정 최솟값 %s)\n' \
      "${pst:-못 읽음}" "${pn:-?}" "${PW:-?}" "${PN_WANT:-?}" "${PMIN:-?}"
    if [ "${pst:-}" != "${PW:-}" ]; then
      printf '  ✗ /app/public 이 %s 다 — %s 를 기대했다\n' "${pst:-못 읽음}" "${PW:-?}"; IMGFAIL=1
      printf '%s\n' "      🔵 없으면 정적 파일이 404 가 되고 COPY 가 멈춘 것입니다."
    elif [ "${pn:-0}" -ge "${PMIN:-1}" ] 2>/dev/null; then
      if [ "${PMIN:-1}" = "0" ]; then
        printf '  ✓ public/ 폴더가 있다 (%s개 — 🔵 **이 집은 비어 보이는 것이 정상**이다)\n' "$pn"
        printf '%s\n' "      🔵 .gitkeep 한 장뿐이고 ls -1 은 숨은 파일을 안 셉니다 — 포털의 6개를"
        printf '%s\n' "         여기 들이대면 **가짜 ✗** 가 납니다(69-build.sh 의 그 자리)."
      else
        printf '  ✓ public/ 이 담겼다 (%s개 · 참고 %s개)\n' "$pn" "${PN_WANT:-?}"
      fi
    else
      printf '  ✗ public/ 은 있는데 파일이 %s개다 — %s개 이상(참고 %s)을 기대했다\n' \
        "${pn:-?}" "${PMIN:-1}" "${PN_WANT:-?}"; IMGFAIL=1
    fi
    MKRAN=0
    MW=$(field "$(row_by_key "$MARKS_JUDGE" "$RK")" 2)
    while IFS='|' read -r R K M N; do
      [ -n "${R:-}" ] || continue
      [ "$R" = "$RK" ] || continue
      case "$K" in
        feature) MKRAN=$((MKRAN+1)); mark_in_image "$TAG" - feature "$M" "번들에 **이번 판의 글자**가 있다 ($N)" ;;
        gone)    MKRAN=$((MKRAN+1)); mark_in_image "$TAG" - gone    "$M" "옛 이름이 **번들에서 사라졌다** ($N)" ;;
        keep)    MKRAN=$((MKRAN+1)); mark_in_image "$TAG" - keep    "$M" "지난 판이 올린 글자가 그대로 있다 ($N)" ;;
        side)    mark_note "$TAG" - "$M" "$N" ;;
      esac
    done <<ENDBM
$(rows_of "$APPMARKS")
ENDBM
    printf '      이 집에서 **판정에 쓴 표식** %s개 (기대 %s)\n' "$MKRAN" "${MW:-?}"
    if [ "$MKRAN" = "${MW:-x}" ]; then
      printf '  ✓ %s 번들 표식 %s개를 다 돌았다 (표본이 비지 않았다)\n' "$RK" "$MW"
    else
      printf '  ✗ %s 번들 표식을 %s개만 돌았다 — %s개를 기대했다. APPMARKS 표가 깨졌다\n' "$RK" "$MKRAN" "${MW:-?}"; IMGFAIL=1
    fi
  fi
}

# ══ 재기 ══════════════════════════════════════════════════════════════
check_all
if [ "$MODE" = "--check" ]; then
  if [ "$FAIL" = "0" ] && [ "$UNK" = "0" ]; then
    printf '\n%s\n' "✅ 전부 ✓ 입니다. 구우려면 --go 로 다시 부르세요."
    exit 0
  fi
  printf '\n%s\n' "🔴 ✗ 나 ? 가 있습니다. 위를 보세요 — 고친 뒤 --go 로 가세요."
  printf '%s\n' "   🔵 **검사 자신을 먼저 의심하세요** — 처음 도는 코드라 기대값이 틀릴 확률이"
  printf '%s\n' "      굽기만큼 높습니다. 기대값의 출처는 이 파일 머리말에 적혀 있습니다."
  exit 1
fi

# ══════════════════════════════════════════════════════════════════════
# ── 🔴 --verify : **이미 구운 일곱을 다시 재기만 한다** ──────────────
# ══════════════════════════════════════════════════════════════════════
#   🔴 **아무것도 굽지 않고 아무 파일도 만들지 않는다.** docker build 도
#      docker save 도 한 줄 없다 — 구운 지문(md5)이 바뀌면 안 되기 때문이다.
if [ "$MODE" = "--verify" ]; then
  printf '\n%s\n' "════════ --verify — 이미 구운 $HOWMANY 을 **다시 잰다** (굽지 않는다) ════════"
  printf '%s\n' "🔴 docker build 도 docker save 도 돌리지 않습니다 — 지문이 바뀌면 안 됩니다."
  VFAIL=0; VSEEN=0; TARTABLE=""; INSIDE_RAN=0
  # 🔴 **함수가 정말 있는가** — 없으면 「command not found」 한 줄만 찍히고
  #    나머지가 통째로 건너뛰어진다(2026-11-18 에 실제로 그렇게 통과했다).
  if ! command -v inside_check >/dev/null 2>&1; then
    printf '  ✗ inside_check 함수가 **없다** — 이 파일의 차례가 깨졌다. 아무것도 안 쟀다\n'
    exit 1
  fi
  while IFS= read -r row; do
    [ -n "$row" ] || continue
    KEY=$(field "$row" 1); TAG=$(field "$row" 3); TGT=$(field "$row" 4)
    VSEEN=$((VSEEN+1))
    printf '\n── %s\n' "$TAG"
    if ! docker image inspect "$TAG" >/dev/null 2>&1; then
      printf '  ✗ %s 가 없다 — 굽지 않았거나 지웠다\n' "$TAG"; VFAIL=$((VFAIL+1)); continue
    fi
    IMGFAIL=0
    inside_check "$KEY" "$TAG" "$TGT"
    if [ "$IMGFAIL" != 0 ]; then
      printf '%s\n' "🔴 $TAG 의 안이 온전하지 않다."
      VFAIL=$((VFAIL+1))
    fi
    # 🔵 tar 가 아직 있으면 지문 줄을 **다시 찍어 준다** — 굽지 않고도 TARS 를 채울 수 있다.
    FILE=$(tar_name "$TAG")
    if [ -f "$OUT/$FILE" ]; then
      sz=$(stat -c %s "$OUT/$FILE" 2>/dev/null || wc -c < "$OUT/$FILE")
      m5=$(md5sum "$OUT/$FILE" | awk '{print $1}')
      cfg=$(tar_config_id "$OUT/$FILE")
      TARTABLE="$TARTABLE$FILE|$sz|$m5|${cfg:-없음}
"
    fi
  done <<ENDVERIFY
$(rows_of "$IMAGES")
ENDVERIFY
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  본 이미지 %s / %s · **안을 실제로 센 횟수 %s** · 안이 온전하지 않은 것 %s\n' \
    "$VSEEN" "$HOWMANY" "$INSIDE_RAN" "$VFAIL"
  if [ "$VSEEN" != "$HOWMANY" ]; then
    printf '  ✗ 이미지를 %s개만 봤다 — %s개를 기대했다. IMAGES 표가 깨졌다\n' "$VSEEN" "$HOWMANY"
    VFAIL=$((VFAIL+1))
  fi
  # 🔴 **표본이 비어서 공짜로 통과하지 않게** 한다.
  if [ "$INSIDE_RAN" != "$HOWMANY" ]; then
    printf '  ✗ 이미지 안을 %s번만 쟀다 — %s번을 기대했다. **아무것도 안 잰 통과다**\n' "$INSIDE_RAN" "$HOWMANY"
    VFAIL=$((VFAIL+1))
  else
    printf '  ✓ 이미지 안을 %s번 다 쟀다 (표본이 비지 않았다)\n' "$INSIDE_RAN"
  fi
  if [ -n "${TARTABLE:-}" ]; then
    printf '\n%s\n' "════════ 76-deploy.sh 의 TARS 에 넣을 줄 (tar 에서 다시 쟀습니다) ════════"
    printf '%s' "$TARTABLE"
  fi
  printf '\n'
  if [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && [ "$VFAIL" = "0" ]; then
    printf '%s\n' "✅ --verify 전부 통과입니다. **아무것도 안 굽고 안 바꿨습니다.**"
    exit 0
  fi
  printf '%s\n' "🔴 ✗ 가 남아 있습니다 (앞 절 ✗ $FAIL · ? $UNK · 이미지 $VFAIL)"
  printf '%s\n' "   🔵 **검사 자신을 먼저 의심하세요** — 1-ㄴ(경로 번역)과 1-ㄷ(한글 경계)이"
  printf '%s\n' "      ✓ 였는지 보세요. 🔴 **포털·개선요청의 표식은 한글입니다.**"
  exit 1
fi

if [ "$FAIL" != "0" ] || [ "$UNK" != "0" ]; then
  printf '\n%s\n' "🔴 ✗ 나 ? 가 있어 **굽지 않습니다.** (✗ $FAIL · ? $UNK)"
  printf '%s\n' "   구운 이미지는 그때 그 작업 폴더의 사진입니다 — 어긋난 채로 구우면"
  printf '%s\n' "   나중에 같은 이미지를 다시 못 만듭니다."
  exit 1
fi

mkdir -p "$OUT" || { printf '%s\n' "🔴 $OUT 를 못 만들었다"; exit 1; }

# ══ 굽기 ══════════════════════════════════════════════════════════════
printf '\n%s\n' "════════ 굽는다 ($HOWMANY) ════════"
printf '%s\n' "🔵 **일곱입니다.** 30~60분쯤 걸릴 수 있습니다 — 중간에 끊지 마세요."
printf '%s\n' "🔵 **묶음은 안 만듭니다** — A/S 가 이번 범위에 없습니다."
printf '%s\n' "🔵 dev 서버 넷과 DB 둘은 **켜 둔 채로 둬도 됩니다** — .dockerignore 가 .next 를"
printf '%s\n' "   막고(5-ㄴ), 이 파일은 호스트의 npm run build 를 한 번도 안 부릅니다."
BUILT=0; BFAIL=0; TARTABLE=""; BUILD_SEEN=0
while IFS= read -r row; do
  [ -n "$row" ] || continue
  KEY=$(field "$row" 1); REPO=$(field "$row" 2); TAG=$(field "$row" 3)
  TGT=$(field "$row" 4); PREVTAR=$(field "$row" 5); PREVSZ=$(field "$row" 6)
  STRICT=$(field "$row" 7)
  DIR="$DEV/$REPO"
  BUILD_SEEN=$((BUILD_SEEN+1))
  FILE=$(tar_name "$TAG")
  LOG="$OUT/build-$(printf '%s' "$TAG" | tr ':' '-').log"
  printf '\n── %s/%s  %s  (%s)\n' "$BUILD_SEEN" "$HOWMANY" "$TAG" "$REPO"

  # 🔴 도구 이미지만 --target tools 다. 안 주면 **runner 가 구워지고** 그 안에는
  #    scripts/ 도 package.json 도 없어 오류 없이 쓸모없는 이미지가 된다.
  #    🔵 raw 도 --target 을 안 준다 — RF이슈의 Dockerfile 은 **단일 스테이지**다.
  if [ "$TGT" = "tools" ]; then
    printf '    스테이지: --target %s\n' "$TGT"
    ( cd "$DIR" && docker build --target "$TGT" -t "$TAG" . ) </dev/null 2>&1 | tee "$LOG" | tail -3
    RC=${PIPESTATUS[0]}
  else
    if [ "$TGT" = "raw" ]; then printf '    스테이지: 단일(RF이슈 — --target 이 없는 Dockerfile 이다)\n'
    else printf '    스테이지: 기본(runner)\n'; fi
    ( cd "$DIR" && docker build -t "$TAG" . ) </dev/null 2>&1 | tee "$LOG" | tail -3
    RC=${PIPESTATUS[0]}
  fi
  if [ "${RC:-1}" = "0" ]; then
    printf '  ✓ 구웠다\n'
  else
    printf '  ✗ 굽기 실패 — %s 를 보세요\n' "$LOG"; BFAIL=$((BFAIL+1))
    printf '%s\n' "      🔵 **vendor 를 먼저 의심하세요** — vendor/dss-ui 가 비어 있으면"
    printf '%s\n' "         Module not found 로 죽습니다(3-ㄷ)."
    printf '%s\n' "         → git -C \"$DIR\" submodule update --init --recursive"
    continue
  fi

  # 🔴 docker save 는 작업 폴더로 들어가 **상대경로**로 쓴다(tar 의 드라이브 문자 함정).
  if ( cd "$OUT" && docker save "$TAG" -o "$FILE" ) </dev/null; then
    sz=$(stat -c %s "$OUT/$FILE" 2>/dev/null || wc -c < "$OUT/$FILE")
    printf '  ✓ tar %s (%s바이트)\n' "$FILE" "$sz"
  else
    printf '  ✗ tar 내보내기 실패\n'; BFAIL=$((BFAIL+1)); continue
  fi

  # 🔴 tar 의 Config 를 **빌드 로그의 exporting config** 와 맞댄다.
  #    'docker image inspect' 의 .Id 와는 **애초에 다른 값**이다.
  cfg=$(tar_config_id "$OUT/$FILE")
  exp=$(tr -d '\000' < "$LOG" | grep -oE "exporting config sha256:[0-9a-f]+" | tail -1 | grep -oE "sha256:[0-9a-f]+")
  printf '    tar  %s\n' "${cfg:-못 읽음}"
  printf '    로그 %s\n' "${exp:-없음}"
  if [ -n "$cfg" ] && [ -n "$exp" ] && [ "$cfg" = "$exp" ]; then printf '  ✓ 지문이 빌드 로그와 같다\n'
  elif [ -z "$exp" ]; then printf '  ⚠️ 빌드 로그에 exporting config 가 없다 (buildx 판에 따라 안 찍힌다)\n'
  else printf '  ✗ 지문이 다르다\n'; BFAIL=$((BFAIL+1)); continue; fi

  # ── 🔴 크기 견주기 ① — **지난 판 tar 와** ────────────────────────────
  if [ "$STRICT" = "none" ]; then
    printf '  ⚠️ 지난 판 %s 의 바이트가 **이 저장소에 적힌 곳이 없다** — ①번 견주기를 건너뛴다\n' "$PREVTAR"
    printf '%s\n' "      🔵 0 을 기대값으로 쓰면 「차이 무한%」로 **가짜 ✗** 가 납니다."
    printf '%s\n' "      🔵 **이번에 구운 바이트를 README 에 적어 두세요** — 다음 판이 strict 로 올립니다."
  else
    p=$(pct_diff "$sz" "$PREVSZ")
    if [ -n "${p:-}" ]; then
      printf '    지난 판 %s %s바이트 → 이번 %s바이트 (차이 %s%%)\n' "$PREVTAR" "$PREVSZ" "$sz" "$p"
      if [ "$p" -le 25 ]; then
        printf '  ✓ 지난 판 tar 와 크기가 비슷하다 (차이 %s%% · 25%% 이내)\n' "$p"
      elif [ "$STRICT" = "loose" ] && [ "$p" -le 60 ]; then
        printf '  ⚠️ 지난 판 tar 와 %s%% 다르다 — 이 줄은 loose 라 막지 않습니다\n' "$p"
      else
        printf '  ✗ 지난 판 tar 와 크기가 %s%% 다르다 — %s 에서는 그만큼이면 멈춘다\n' "$p" "$STRICT"
        printf '%s\n' "      🔵 **검사 자신을 먼저 의심하세요.** 라이브러리가 늘거나 베이스 이미지가"
        printf '%s\n' "         바뀌면 정상적으로도 이만큼 뜁니다. 🔴 다만 이번 판은 네 집 다"
        printf '%s\n' "         package-lock.json 이 **한 줄도** 안 바뀌었습니다(5-ㄷ)."
        printf '%s\n' "      🔴🔴 **지난 판 바이트가 오래된 것이 있습니다** — RF이슈는 2026-10-28,"
        printf '%s\n' "         휴가는 2026-11-13 것입니다. 그 사이 베이스 이미지(node:24-alpine ·"
        printf '%s\n' "         node:22-bookworm-slim)가 바뀌었을 수 있습니다. **까닭을 모르면 멈추고 알리세요.**"
        BFAIL=$((BFAIL+1)); continue
      fi
    else
      printf '  ✗ 크기를 못 쟀다 (이번 %s · 지난 판 %s)\n' "${sz:-없음}" "${PREVSZ:-없음}"
      BFAIL=$((BFAIL+1)); continue
    fi
  fi

  # ── 🔴 크기 견주기 ② — **그 이미지 자신과** (가지를 둘로 나눈다) ───
  isz=$(docker image inspect "$TAG" --format '{{.Size}}' 2>/dev/null)
  if isnum "${isz:-}" && [ "${isz:-0}" -gt 0 ]; then
    rr=$((sz * 100 / isz))
    printf '    이미지 inspect .Size %s바이트 · tar 는 그 %s%%\n' "$isz" "$rr"
    if [ "$rr" -ge 90 ] && [ "$rr" -le 110 ]; then
      printf '  ✓ tar 가 이미지 내용 크기와 거의 같다 (%s%% — containerd 저장소다)\n' "$rr"
    elif [ "$rr" -ge 10 ] && [ "$rr" -le 45 ]; then
      printf '  ✓ tar 가 이미지의 1/4 쯤이다 (%s%% — 고전 저장소다)\n' "$rr"
    else
      printf '  ✗ tar 가 이미지의 %s%% 다 — 90~110%% 나 10~45%% 를 기대했다\n' "$rr"
      printf '%s\n' "      🔵 **검사 자신을 먼저 의심하세요.** 이 비는 docker 의 저장소 방식이 정합니다."
      BFAIL=$((BFAIL+1)); continue
    fi
  else
    printf '  ? 이미지 크기를 못 쟀다 — docker image inspect 가 수를 안 돌려줬다\n'
    BFAIL=$((BFAIL+1)); continue
  fi

  m5=$(md5sum "$OUT/$FILE" | awk '{print $1}')
  printf '    md5  %s\n' "$m5"
  TARTABLE="$TARTABLE$FILE|$sz|$m5|${cfg:-없음}
"
  BUILT=$((BUILT+1))

  # ══ 🔴 이미지 **안**을 센다 — 겉이 아니라 결과 ═══════════════════════
  inside_check "$KEY" "$TAG" "$TGT"
  if [ "$IMGFAIL" != 0 ]; then
    printf '%s\n' "🔴 $TAG 의 안이 온전하지 않다. 올리지 마세요."
    BFAIL=$((BFAIL+1))
  fi
done <<ENDBUILD
$(rows_of "$IMAGES")
ENDBUILD

printf '\n%s\n' "────────────────────────────────────────────────────────────"
printf '  본 줄 %s / %s · 구운 것 %s / %s · **안을 실제로 센 횟수 %s** · 실패 %s\n' \
  "$BUILD_SEEN" "$HOWMANY" "$BUILT" "$HOWMANY" "$INSIDE_RAN" "$BFAIL"
# 🔴 **표본이 비어서 공짜로 통과하지 않게** 한다 — 고리가 한 바퀴만 돌아도 잡힌다.
if [ "$BUILD_SEEN" != "$HOWMANY" ]; then
  printf '  ✗ IMAGES 표를 %s줄만 돌았다 — %s줄을 기대했다. **고리가 끊겼다**\n' "$BUILD_SEEN" "$HOWMANY"
  BFAIL=$((BFAIL+1))
fi
if [ "$INSIDE_RAN" != "$HOWMANY" ]; then
  printf '  ✗ 이미지 안을 %s번만 쟀다 — %s번을 기대했다. **아무것도 안 잰 통과다**\n' "$INSIDE_RAN" "$HOWMANY"
  BFAIL=$((BFAIL+1))
fi

# ══ 🔴 **✗ 가 나도 지문 줄만은 찍는다** ═══════════════════════════════
#   🔴 쉰세째·쉰네째에 **두 번 연속으로 지문을 못 받았다.** 그래서 **세 자리**에서 찍는다.
if [ "$BFAIL" != "0" ]; then
  printf '\n%s\n' "🔴🔴🔴 **실패가 있지만 지금까지 만든 산출물의 지문은 아래가 전부입니다**"
  printf '%s\n' "       (이름|바이트|md5|Config 지문 — 76-deploy.sh 의 TARS 에 넣을 꼴입니다)"
  if [ -n "${TARTABLE:-}" ]; then printf '%s' "$TARTABLE"
  else printf '%s\n' "       (tar 가 한 줄도 없습니다 — 하나도 안 구워졌다는 뜻입니다.)"; fi
  printf '%s\n' "🔴🔴🔴 **실패를 고친 뒤 다시 구우면 지문이 바뀝니다** — 위 값을 그대로 쓰지"
  printf '%s\n' "       마시고, 다시 구운 뒤의 값을 쓰세요."
  printf '%s\n' "       🔵 **검사 쪽이 틀린 것이면 다시 굽지 말고 --verify 를 쓰세요** —"
  printf '%s\n' "          지문이 바뀌지 않습니다."
  printf '\n%s\n' "🔴 실패가 있다. 위를 보세요."
  exit 1
fi

# 🔴 **굽고 나서 저장소가 더러워졌는가** — next build 가 tsconfig.json 을 다시 접는다.
printf '\n%s\n' "════════ 구운 뒤 저장소가 그대로인가 ════════"
printf '%s\n' "🔴 next build 가 tsconfig.json 을 다시 접은 적이 있습니다(눈에 안 띕니다)."
DIRTY_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  DIRTY_SEEN=$((DIRTY_SEEN+1))
  RD="$DEV/$(field "$r" 2)"; RN=$(field "$r" 3)
  d=$(git -C "$RD" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  if [ "${d:-1}" = "0" ]; then printf '  ✓ %s 미커밋 0줄\n' "$RN"
  else
    printf '  ⚠️ %s 에 미커밋이 %s줄 생겼다 — **사람에게 알리세요**\n' "$RN" "$d"
    git -C "$RD" status --porcelain=v1 2>/dev/null | head -6 | sed 's/^/        /'
  fi
done <<ENDDIRTY
$(rows_of "$REPOS")
ENDDIRTY
printf '  (본 저장소 %s / %s)\n' "$DIRTY_SEEN" "$REPOS_WANT"
# 🔴 **서브모듈 셋도 본다** — dss-ui 가 더러워지면 다음에 안 구워진다.
for p in "$LVD/vendor/dss-ui:dss-ui(휴가)" "$IMD/vendor/dss-ui:dss-ui(개선요청)" "$AUD/vendor/dss-ui:dss-ui(포털)"; do
  pd=${p%%:*}; pn=${p#*:}
  d=$(git -C "$pd" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  if [ "${d:-1}" = "0" ]; then printf '  ✓ %s 미커밋 0줄\n' "$pn"
  else printf '  ⚠️ %s 에 미커밋이 %s줄 생겼다 — 사람에게 알리세요\n' "$pn" "$d"; fi
done
printf '%s\n' "  🔵 **tar 는 이미 구워졌습니다** — 되돌릴지 그대로 둘지는 사람이 정하세요."

# ══ 🔴 76-deploy.sh 에 붙여 넣을 표 ═══════════════════════════════════
printf '\n%s\n' "════════ 76-deploy.sh 에 붙여 넣을 것 (TARS **일곱 줄**) ════════"
printf '%s' "$TARTABLE"
printf '%s\n' "  🔴 위 **일곱 줄**로 TARS 를 통째로 갈아 끼웁니다 — 지금은 **비어 있습니다.**"
printf '%s\n' "  🔴 **NAS 에서 재서 채우지 마세요** — 자기가 잰 값으로 자기를 재면 영영 통과합니다."
printf '%s\n' "  🔵 그리고 위 **일곱 줄의 바이트를 README 에 적어 두세요** — 다음 판이 ①번"
printf '%s\n' "     크기 견주기에 그 값을 씁니다. 🔴 **개선요청 둘은 이번이 처음 적히는 값입니다.**"
printf '\n%s\n' "✅ 일곱을 다 구웠습니다(묶음은 안 만듭니다). 산출물이 여기 있습니다:"
printf '%s\n' "    $OUT"
ls -1 "$OUT" 2>/dev/null | sed 's/^/      /'
printf '\n%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' "🔴 **올리는 차례 — tar 일곱** (묶음은 **없다** · 양식도 **없다**)"
printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' "  🔴 PowerShell 경로는 **슬래시**로 적습니다. 역슬래시는 bash·scp 가 먹습니다."
printf '%s\n' "  🔴 **Tee-Object 로 로그를 받지 마세요** — PowerShell 이 UTF-16 으로 써서"
printf '%s\n' "     나중에 grep 이 한 줄도 못 찾습니다. NAS 쪽 로그 파일을 보세요."
printf '%s\n' "  🔴 **-O 를 빼지 마세요** — DSM 에 sftp 서버가 없어 -O 없이는 실패합니다."
printf '%s\n' ""
printf '%s\n' "  ① (개발 PC · PowerShell) **스크립트부터 올린다**"
printf '%s\n' "       cd \"C:/Users/희만/Desktop/Development/dss-deploy/nas/setup\""
printf '%s\n' "       scp -O 76-deploy.sh dss-nas:/volume1/dss/setup/"
printf '%s\n' "       Get-FileHash -Algorithm MD5 76-deploy.sh"
printf '%s\n' "     🔴 **TARS 일곱 줄을 먼저 채운 뒤에 올리세요.**"
printf '%s\n' "     🔴 **DSM 터미널은 긴 명령을 잘라 먹습니다** — 76-deploy.sh 가 돌 때 제 md5 를"
printf '%s\n' "        스스로 찍으니 위 Get-FileHash 값과 **눈으로 맞대세요.**"
printf '%s\n' ""
printf '%s\n' "  ② (NAS 터미널(SSH)) 지금 상태를 잰다 — 아직 아무것도 안 바뀐다"
printf '%s\n' "       sudo -i"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh            ← --check"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --count    ← 올리기 전 수"
printf '%s\n' ""
printf '%s\n' "  ③ (개발 PC · PowerShell) **tar 일곱을 보낸다 — 한 줄에 하나씩**"
printf '%s\n' "       cd \"$(printf '%s' "$OUT" | sed 's|^/c/|C:/|')\""
SCP_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  SCP_SEEN=$((SCP_SEEN+1))
  printf '%s\n' "       scp -O $(tar_name "$(field "$r" 3)") dss-nas:/volume1/dss/images/"
done <<ENDSCP
$(rows_of "$IMAGES")
ENDSCP
printf '%s\n' "     (보낼 tar $SCP_SEEN / $HOWMANY · 🔵 **묶음 0 · 양식 0**)"
printf '%s\n' "     🔴 **옛 폴더의 as-migrations.tar.gz 를 보내지 마세요** — 이번 범위에 A/S 가"
printf '%s\n' "        없습니다. 보내면 **엉뚱한 판이 A/S 볼륨을 덮습니다.**"
printf '%s\n' ""
printf '%s\n' "  ④ (NAS 터미널(SSH)) **들여놓고 → 다시 재고 → 설정을 심고 → 갈아 끼운다**"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --preload"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh            ← 다시 --check"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --migrate  🔵 **DB 는 안 바뀐다** · 도구 셋을 간다"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --env-keys 🔴 **설정 셋을 심는다**"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --portal-name 🔴 **포털 DB 한 줄**"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --go       ⏱ 정지 창 (앱 **넷**)"
printf '%s\n' "       bash /volume1/dss/setup/76-deploy.sh --count    ← 올린 뒤 수"
printf '%s\n' "     🔴🔴 **차례가 뜻을 갖습니다:**"
printf '%s\n' "        · **설정이 앱보다 먼저** — 토큰이 없으면 통로가 503 으로 막히고 휴가"
printf '%s\n' "          달력에 「통로가 설정되지 않았다」가 섭니다."
printf '%s\n' "        · **포털 DB 가 앱보다 먼저**(사용자 결정) — 어긋나 보이는 창이 짧아집니다."
printf '%s\n' "        · **포털 앱이 맨 마지막** — 내려가 있는 동안 **일곱 사이트의 로그인이**"
printf '%s\n' "          **멈춥니다.** 🔴 그리고 **RF 이슈관리에는 비상구가 없습니다**(팀 공용"
printf '%s\n' "          비밀번호 길이 2026-10-21 에 걷혔습니다) — 포털이 멈추면 아무도 못 들어옵니다."
printf '%s\n' ""
printf '%s\n' "🔴 **되돌리기**: --rollback 은 앱 넷을 옛 태그로 되돌립니다."
printf '%s\n' "   🔵 도구는 새 판 그대로 둡니다(39·41~75번과 같은 판단)."
printf '%s\n' "   🔵 **DB 는 이번 판이 한 글자도 안 바꿉니다** — 되돌릴 것이 없습니다."
printf '%s\n' "   🔴 **설정 줄과 포털 DB 이름은 --rollback 으로 안 돌아갑니다** — 손으로 지우세요."
printf '%s\n' "────────────────────────────────────────────────────────────"
printf '\n%s\n' "🔴🔴🔴 **76-deploy.sh 에 넣을 값 (다시 찍습니다 — 여기만 복사해도 됩니다)**"
printf '%s\n' "── TARS 일곱 줄"
printf '%s' "$TARTABLE"
printf '%s\n' "🔴🔴🔴 위를 76-deploy.sh 에 **그대로** 적은 뒤 scp 하세요."
