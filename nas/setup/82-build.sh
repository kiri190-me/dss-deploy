#!/bin/bash
# dss-deploy/nas/setup/82-build.sh — 일흔여덟째 배포 · 이미지 굽기 (2026-12-07)
#
# 🔵 **배포 회차와 파일 번호가 어긋나는 것은 이 저장소에서 원래 그렇다** —
#    76번이 일흔두째, 77번이 일흔셋째, 78번이 일흔넷째, 79번이 일흔다섯째,
#    80번이 일흔여섯째, 81번이 일흔일곱째였다. **82번이 일흔여덟째**다.
#
# 🔴 **NAS 에서 돌리는 스크립트가 아니다.** 개발 PC 의 **Git Bash** 에서 돈다.
#    NAS 에 접속하지 않는다. ssh 도 scp 도 한 줄 없다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **맨 먼저 — 어느 판을 왜 베꼈는가**
# ══════════════════════════════════════════════════════════════════════
#   이 파일은 **81-build.sh(일흔일곱째 · 2026-12-04)를 복사해 값을 고친 것**이고,
#   **집이 여럿일 때의 꼴**(REPOS 여러 줄 · MIGS·SUBS 표 · key_files() · 집마다
#   다른 시험 등록)은 **76-build.sh(일흔두째 · 네 집)에서 되살린 것**이다
#   (2026-11-19 결정 — 「배포본은 복사하고 값만 고친다. 검사는 하나도 안 뺀다.
#   diff 가 곧 검수다」).
#   🔴 **검수하는 길은 「diff 81-build.sh 82-build.sh」 와 「diff 76-build.sh
#      82-build.sh」 둘이다.**
#
#   ── 🔴 81번과 **다른 것 일곱** ───────────────────────────────────────
#        | 81번(일흔일곱째)        | 82번(이번)
#     집  | **하나**(A/S)           | 🔴🔴 **여덟** — 역대 최대
#     굽는것| 이미지 **둘**(앱1+도구1)| 🔴 **이미지 열다섯**(앱 8 + 도구 7)
#     마이그| **0건**                 | 🔵 **0건** — **같다**(여덟 집 **전부**)
#     서브모듈| dss-core 가 움직였다*  | 🔵 **하나도 안 움직인다**(아래 ③)
#     묶음 | 안 만든다               | 🔵 안 만든다 — **같다**
#     기능표식| 전부 **한글**           | 🔵 **열넷 ASCII · 하나 한글**(아래 ⑤·⑤-2)
#     도구 | 하나                    | 🔴 **일곱**(승인함만 도구가 없다)
#     * 🔴 81번 머리말의 「서브모듈이 움직인다」는 **77판에서 따라온 낡은 글**이었다.
#       실측으로는 81번도 안 움직였다(dss-core dadb200b 그대로). 이 판에서 고쳤다.
#
#   ── 🔴🔴 **집이 하나에서 여덟이 됐다 — 그래서 달라지는 것** ───────────
#   🔴 81번은 「집이 하나라 **고리가 한 바퀴만 돌아도 티가 안 난다**」를 여러 번
#      적어 두고 관문을 남겼다. **이번 판이 그 관문이 일하는 판이다** — 고리마다
#      「몇 집을 봤는가」가 8(또는 15·7·6·10)이어야 한다.
#   🔴 **집마다 정반대인 자리가 다섯이다. 한 잣대로 뭉뚱그리지 마라:**
#        · drizzle/  — A/S 는 **볼륨**(도구 이미지 안 **0장**) ·
#                      포털 11 · 휴가 5 · 개선요청 4 · 게시판 1 · 재고 28 은
#                      **도구 이미지 안**에 구워져 간다 ·
#                      🔴 **계측기는 도구가 drizzle/ 을 아예 안 담는다**(0장) ·
#                      🔴 **승인함은 drizzle/ 폴더 자체가 없다**(DB 가 없는 집)
#        · vendor/   — A/S·휴가·게시판은 도구에 **담고** ·
#                      포털·개선요청·재고·계측기는 **안 담는다**
#        · scripts/  — A/S·포털·휴가·게시판·재고·계측기는 도구에 **담고** ·
#                      🔴 **개선요청만 안 담는다**
#        · public/   — A/S 9개 · 포털 6개 · 계측기 5개 ·
#                      🔵 휴가·개선요청·게시판·재고는 **있는데 비어 보인다**
#                      (.gitkeep 한 장뿐 · ls -1 은 숨은 파일을 안 센다) ·
#                      🔴🔴 **승인함은 public/ 폴더가 아예 없다**(Dockerfile 의
#                      runner 가 그 COPY 를 안 한다 — 실측 2026-12-07)
#        · 도구 이미지 — 🔴 **승인함에는 tools 스테이지가 없다.** 그 집의 npm 명령은
#                      여섯뿐이고 db:migrate 도 없다(DB 가 없다).
#      🔴 62번이 그 가짜 ✗ 를 냈고 69번이 고쳤다. **판정 최솟값 칸을 지우지 마라.**
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 파일에 「왜 없는가」를 적어 두는 절 넷**
#    (81·76·73·70·68·67·65·64·63 이 그렇게 했다 — 그 글이 없으면 다음 판이
#     「원래 없는 절」로 읽고, 되살려야 할 때 아무도 되살리지 않는다)
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴 **PO(dss-po)와 RF 이슈관리(dss-trouble)가 없다.** 두 집은 **이번 범위에
#      한 줄도 없다**[실측 2026-12-07 · 기준 SHA 이후 커밋 0].
#      🔴 RF 이슈관리를 다시 올리는 판에서는 **76-build.sh 에서 통째로 되살려라** —
#         그 집은 **Next 가 아니고**(server.js 하나) **package.json 이 없고**
#         **도구 이미지가 없고** **이미지가 날소스**다. 되살릴 것은 표 몇 줄이
#         아니라 **절 다섯**이다(76-build.sh 의 머리말 ①~④).
#      🔵 PO 는 **운영에서 직원 접근이 닫혀 있다**(2026-11-08) — 여는 날 이식할
#         것이 일곱이다(81-deploy.sh 머리말의 「알고도 안 고친 것」).
#   ② 🔴🔴 **마이그레이션 묶음(as-migrations.tar.gz)을 안 만든다.**
#      A/S 의 drizzle/ 이 **이번 범위에 0줄**이고 볼륨은 이미 136장이다.
#      🔴 **절은 하나도 안 지웠다** — MIGTAR 변수 · migtar_inside() · 「셋째
#         산출물」 절 · --verify 의 묶음 절이 **한 벌**로 남아 있고, 맨 앞 관문이
#         「AS_NEW_MIGS_WANT 가 0 이면 안 만들고 돌아선다」로 막는다.
#         1건이 생기는 날 **그 수만 올리면 다시 돈다.**
#   ③ 🔵 **서브모듈이 한 집도 안 움직인다.** [실측 2026-12-07 · git submodule status
#      와 git ls-tree 로 기준판과 지금을 **둘 다** 쟀다]
#        · 여덟 집의 vendor/dss-ui 가 **1210d112 그대로**
#        · A/S 의 vendor/dss-core 가 **dadb200b 그대로**(그 집만 dss-core 를 쓴다)
#      🔴 **3절의 뜻이 81번과 뒤집힌다** — 81번은 「**움직였는가**」를 쟀고 이 판은
#         73·76번처럼 「**되감기지 않았는가**」를 잰다. 재는 값은 거의 같고 판정이 다르다.
#      🔴 **절을 지우지 않았다** — 다시 움직이는 날 기대값만 되돌리면 된다.
#   ④ 🔴🔴 **「기능 표식을 번들에서 세어 본 수」가 이 파일에 한 줄도 없다.**
#      이 파일은 **한 번도 굽지 않았다 — 재기만 했다.** --go 가 번들 수를 **처음**
#      찍는다. 🔴 0 이 나오면 **되돌리기 전에 --verify 로 다시 재고 이 주석부터 보라.**
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 배포가 올리는 것 — 집 여덟 · 두 갈래**
#    🔵 **DB 는 한 글자도 안 바뀐다**(마이그레이션 **0건** · 여덟 집 전부)
# ══════════════════════════════════════════════════════════════════════
#   ㄱ) 🔴 **로그인하지 않은 채 어떤 주소를 열어도 로그인 뒤 그 주소로 간다.**
#      일곱 집(A/S · 휴가/외근 · 개선요청 · 게시판 · 재고관리 · 계측기 · 승인함)에
#      **src/proxy.ts 와 src/lib/auth/proxy-rules.ts** 가 생겼다.
#      🔵 Next.js 16 에서 middleware 가 **proxy 로 이름이 바뀌었다** — 파일 이름이
#         src/proxy.ts, 내보내는 함수 이름이 proxy 여야 한다. 옛 이름으로 두면
#         **오류도 경고도 없이 조용히 안 돈다.**
#      🔴 그리고 **화면 안에서 보낸 요청(fetch·XHR)은 로그인으로 되돌리지 않고
#         401 로 끝낸다** — 되돌리면 JSON 을 기다리던 코드가 로그인 화면이나 405 를
#         받고, 그것은 사람에게도 로그를 보는 사람에게도 「로그인이 풀렸다」로
#         안 읽힌다. 가르는 자리가 isScreenRequest(Sec-Fetch-Mode·Dest)다.
#   ㄴ) 🔴 **포털(dss-auth)은 갈래가 다르다 — 로그아웃 뒤 한 번만 카카오가 다시 묻는다.**
#      dss_logout_reauth 쿠키가 있을 때만 카카오 인가 요청에 prompt=login 을
#      싣는다. 🔵 2026-08-27 에 **조건 없이** 붙였다가 되돌린 적이 있고, 그때
#      사고의 모양이 「로그아웃할 때마다 매번 다시 친다」였다 — 이 쿠키가 그 조건이다.
#   🔵 **휴가/외근에는 셋째 갈래가 하나 더 있다** — 한국 공휴일을 **법 규칙으로**
#      계산한다(2013~2200년 · src/lib/kr-holidays.ts · src/lib/kr-lunar.ts).
#
#   🔵 **지운 파일이 0장이다**(여덟 집 전부). 새 파일은 **34장**
#      (A/S 5 · 포털 3 · 휴가 9 · 개선요청 3 · 게시판 5 · 재고 3 · 계측기 3 · 승인함 3).
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **81번의 전제 중 이번에 깨지는 것 여덟 — 하나씩 재서 뒤집었다**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **집이 여덟이다**(81번은 하나). 고리마다 「몇을 봤는가」 기대값이
#      **8(저장소) · 15(이미지) · 7(도구) · 8(npm) · 10(포트)** 로 갈린다.
#      🔴 **한 수로 뭉뚱그린 자리가 하나도 없게** 표를 열쇠로 읽는다.
#
#   ② 🔵 **마이그레이션이 0건이다**(81번도 0건이었다 — 같다). [실측 2026-12-07]
#      A/S .sql **136**장(0135) · 포털 **11**(0010) · 휴가 **5**(0004) ·
#      개선요청 **4**(0003) · 게시판 **1**(0000) · 재고 **28**(0027) ·
#      계측기 **3** · 🔴 **승인함은 drizzle/ 폴더 자체가 없다.**
#      여덟 집 모두 이번 범위의 drizzle/ 변경 **0줄**.
#      🔴 **「0 이니 그 절을 빼자」가 아니다** — 기대값을 0 으로 두었다.
#
#   ③ 🔵 **서브모듈이 안 움직인다**(위 「왜 없는가」 ③). 3절의 **판정이 뒤집힌다.**
#
#   ④ 🔴 **바뀐 파일이 여덟 집에 흩어져 있다.** [실측 2026-12-07]
#      A/S **14** · 포털 **9** · 휴가 **24** · 개선요청 **9** · 게시판 **7** ·
#      재고 **5** · 계측기 **5** · 승인함 **5**.
#      🔵 **지움은 여덟 집 다 0** — CHANGED 표의 **지움 칸만 ✗** 를 낸다.
#
#   ⑤ 🔴🔴 **기능 표식 열다섯 중 열넷이 ASCII 다 — 81번과 거의 뒤집혔다.**
#      81번은 기능 표식 넷이 **전부 한글**이었고 ASCII 가 하나도 없었다.
#      이번 판이 더한 것은 대부분 **머리말 이름과 쿠키 이름**이라 ASCII 다:
#        A/S       x-rf-service-return-to (0→1) · sec-fetch-mode (0→2)
#        포털      dss_logout_reauth (0→3)
#        휴가      x-leave-return-to (0→1) · 🔴 **제헌절 (0→2 · 한글)**
#        개선요청  x-improvements-return-to (0→1) · sec-fetch-mode (0→2)
#        게시판    x-board-return-to (0→1) · sec-fetch-mode (0→1)
#        재고      x-inventory-return-to (0→1) · sec-fetch-mode (0→1)
#        계측기    x-meters-return-to (0→1) · sec-fetch-mode (0→2)
#        승인함    x-approvals-return-to (0→1) · sec-fetch-mode (0→1)
#      🔴 **휴가의 [제헌절] 하나만 한글이다** — 그 집 기능에는 **ASCII 로 쓸 만한**
#         **새 글자가 없었다**(아래 ⑤-2 참고). 그래서 1-ㄷ 절(한글 바이트 확인)이
#         **이번 판에서는 판정에 직접 걸린다** — 그 절이 ✗ 면 [제헌절] 의 0 을
#         **결함으로 읽으면 안 된다.**
#         🔴 **그 밖에도 1-ㄷ 을 빼면 안 되는 까닭이 있다** — 이번 판의
#         **뒷걸음 표식에 한글이 많다**(A/S 의 지난 판 글자들 · 포털의
#         「휴가/외근 관리」 · 게시판의 「첨부파일」·「작성자」 · 승인함의
#         「승인함」). 그 0 을 결함으로 읽으면 멀쩡한 이미지를 되돌리게 된다.
#
#   ⑤-2 🔴🔴 **표식을 고르는 규칙 — 번들에 남는 것과 안 남는 것**
#      [실측 2026-12-07 · 구운 dss-leave:0.8 · dss-board:0.4 안을 직접 세었다]
#      🔵 **남는다** : 화면·값으로 쓰이는 **문자열 리터럴**(한글·ASCII 둘 다) ·
#                      DB 표 이름 · 권한 열쇠 · 요청 머리말 이름 · 쿠키 이름
#      🔴 **안 남는다**: **모듈 경로(import)** · **주석** · 지역 변수 이름 ·
#                      **export 이름**(production 의 mangleExports)
#      🔴🔴 **「소스에 몇 줄 있나」만 세면 안 된다 — 주석인지 코드인지 가려라.**
#         이번 판의 첫 --go 에서 ✗ 둘이 전부 그것 때문이었다:
#         ㄱ) 휴가 [kr-holidays] — 소스 다섯 자리가 **import 경로 하나 + 주석 넷**
#             이었다. 웹팩이 경로를 모듈 번호로 바꾸고 주석을 지워 **번들 0 이 정상**.
#             🔵 같은 이미지에서 [제헌절] 1 · [설날] 2 · [대체공휴일] 1 · [성탄절] 1 —
#             **기능은 멀쩡히 담겨 있었다.** 그래서 **값 리터럴인 [제헌절]** 로 바꿨다.
#         ㄴ) 게시판 [목록으로] — 소스 두 자리가 **둘 다 주석**이었다. 🔴 더 나쁜 것은
#             **지난 판(dss-board:0.3)에도 0 이었다**는 것이다 — 뒷걸음 표식인데
#             **처음부터 아무것도 안 재고 있었다.** 그래서 화면 글자 **[작성자]**
#             (기준 6 → 지금 6파일 · 번들 4개)로 바꿨다.
#      🔴 71번도 같은 함정에 데었다(소스 1줄 · 번들 0/0 — 그때는 export 이름이었다).
#
#   ⑥ 🔴 **뒷걸음 표식을 집마다 뒀다.** A/S 는 81번의 긴 목록을 **하나도 안 빼고**
#      그대로 물려받았고(거기에 81번의 기능 표식 넷이 **뒷걸음으로 내려왔다**),
#      나머지 일곱 집은 **지난 판들이 번들에서 통과시킨 글자**를 골랐다:
#        포털      dss.delegations.write(4) · approval_mail_kinds(3) ·
#                  notification_dismissals(6) · 휴가/외근 관리(18 · 🔴 한글)
#        휴가      web_portal_approval_delegations(5) · web_approval_steps(4) ·
#                  "unreachable"(2) · DSS 휴가/외근 관리(4 · 🔴 한글)
#        개선요청  improvement_requests(6) · dss-rf-trouble(2)
#        게시판    첨부파일(12 · 🔴 한글) · 작성자(6 · 🔴 한글 · 번들 4개 실측)
#        재고      portal_approval_delegations(14) · stock_issue_approval_steps(10)
#        계측기    web_notifications(6) · calibration(16)
#        승인함    승인함(15 · 🔴 한글) · rf-service-system(2)
#      🔴 **뒷걸음이 0 이면 진짜 결함이다.**
#
#   ⑦ 🔴 **도구를 굽는 집과 안 굽는 집을 값으로 갈랐다.**
#      · **굽는 일곱** — A/S · 포털 · 휴가 · 개선요청 · 게시판 · 재고 · 계측기.
#        🔴 일곱 다 **ㄴ 잣대(담기는 것 중 바뀐 파일)가 걸린다**:
#           A/S 14 · 포털 9 · 휴가 22 · 개선요청 8 · 게시판 5 · 재고 4 · 계측기 5.
#        🔴 휴가는 **ㄱ 잣대도 걸린다**(npm 명령 33 → 35 · test:kr-holidays 와
#           test:proxy-rules). 게시판도 걸린다(10 → 11).
#           🔵 41번이 **Missing script** 로 데인 뒤의 규율이다.
#      · **안 굽는 하나** — 🔴 **승인함(dss-approvals)에는 tools 스테이지가 없다.**
#        부를 npm 명령이 여섯뿐이고 DB 도 없다[실측 2026-12-07 · Dockerfile 전수].
#        🔴 「빠뜨린 것」이 아니다 — 5-ㄱ 이 **「없다」를 값으로** 잰다.
#
#   ⑧ 🔴 **시험 등록 방식이 집마다 다섯 가지다**(81번은 하나였다).
#      🔴 **한 집의 방식을 다른 집에 베끼면 그 집의 시험 등록이 아무 검사도 안 받는다:**
#        · A/S · 개선요청 — **목록 파일**(scripts/test-lists/*.txt) · 적어야 돈다
#        · 포털           — **package.json 의 test 한 줄에 경로를 나열**
#        · 휴가           — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다
#        · 게시판 · 재고 · 계측기 · 승인함 — **글롭**(두면 자동)
#          🔴 **재고는 글롭이 둘이다**(tests/**/*.test.ts + src/lib/xlsx/*.test.ts)
#      [실측 2026-12-07] A/S 목록 **4898 → 4913줄**(새 시험 2) · 개선요청 **40 → 41**(1) ·
#      휴가 **20 → 22장**(2) · 포털 **64 → 65**(1) · 게시판 **0 → 1** ·
#      재고 **101 → 102** · 계측기 **9 → 10** · 승인함 **22 → 23**.
#      🔴🔴 **게시판은 기준판에 시험이 0장이었다** — 이번이 **그 집의 첫 시험**이다.
#
# ── 돌리는 법 (개발 PC · PowerShell 에서 Git Bash 를 부른다) ──────────
#     cd "C:/Users/희만/Desktop/Development/dss-deploy/nas/setup"
#     & "C:\Program Files\Git\bin\bash.exe" ./82-build.sh --check
#     & "C:\Program Files\Git\bin\bash.exe" ./82-build.sh --go
#
#   🔴 **bash.exe 만 치면 WSL 이 잡힌다**(2026-11-04 에 걸렸다). WSL 에서 돌면
#      도커가 안 보이고 git 이 줄바꿈 때문에 **유령 diff** 를 내어 ✗ 가 흩어져
#      난다. 단서는 로그의 뿌리 경로가 **/mnt/c/…** 인 것이다 — 0절이 값으로 잰다.
#   🔴 **스크립트에 건네는 경로에는 역슬래시를 쓰지 않는다.** 역슬래시를 주면
#      bash 가 그것을 먹어 "C:Users희만Desktop…" 이 되어 No such file 이 난다.
#
#   둘째 인자로 산출물을 둘 폴더를 바꿀 수 있다(기본값은 Development/_images-82):
#     & "C:\Program Files\Git\bin\bash.exe" ./82-build.sh --go "/d/배포본/_images-82"
#
#   🔴 **docker build 와 docker save 는 이 스크립트가 직접 친다.** 대화 세션의
#      명령 분류기가 그 둘을 막으므로, **사람이 이 파일을 돌려야** 한다.
#      이 파일을 쓴 쪽은 **한 번도 굽지 않았다** — 재기만 했다.
#
# ── 이번에 굽는 것 — **이미지 열다섯** (🔵 묶음 없음) ────────────────
#     ①  A/S 앱        dss-as:7.1            → dss-as:7.2
#     ②  A/S 도구      dss-as-tools:38       → dss-as-tools:39        🔴 --target tools
#     ③  재고 앱       dss-inventory:0.9     → dss-inventory:1.0
#     ④  재고 도구     dss-inventory-tools:6 → dss-inventory-tools:7  🔴 --target tools
#     ⑤  휴가 앱       dss-leave:0.7         → dss-leave:0.8
#     ⑥  휴가 도구     dss-leave-tools:4     → dss-leave-tools:5      🔴 --target tools
#     ⑦  게시판 앱     dss-board:0.3         → dss-board:0.4
#     ⑧  게시판 도구   dss-board-tools:1     → dss-board-tools:2      🔴 --target tools
#     ⑨  개선요청 앱   dss-improvements:0.6  → dss-improvements:0.7
#     ⑩  개선요청 도구 dss-improvements-tools:3 → dss-improvements-tools:4 🔴 --target tools
#     ⑪  계측기 앱     dss-meters:1.5        → dss-meters:1.6
#     ⑫  계측기 도구   dss-meters-tools:2    → dss-meters-tools:3     🔴 --target tools
#     ⑬  승인함 앱     dss-approvals:0.2     → dss-approvals:0.3      🔵 **도구 없음**
#     ⑭  포털 앱       dss-auth:2.4          → dss-auth:2.5
#     ⑮  포털 도구     dss-auth-tools:7      → dss-auth-tools:8       🔴 --target tools
#   🔵 **묶음 없음** — 여덟 집 다 올릴 .sql 이 0건이다.
#   🔴 **나머지 두 집은 안 굽는다** — PO · RF 이슈관리는 이번 범위에 한 줄도 없다.
#
# ── 🔴 태그 번호를 **지어내지 않았다** ────────────────────────────────
#   [실측 2026-12-07] nas/setup 의 **82번을 뺀 글롭**([0-9][0-9]-*.sh)을 훑어
#   각 이름의 **가장 큰 값**을 값으로 확인했다:
#     dss-as **7.1** · dss-as-tools **38**              (81-deploy.sh)
#     dss-auth **2.4** · dss-auth-tools **7**           (76-deploy.sh)
#     dss-leave **0.7**(77) · dss-leave-tools **4**(76)
#     dss-improvements **0.6** · dss-improvements-tools **3** (76)
#     dss-board **0.3**(31) · dss-board-tools **1**(25~29)
#     dss-inventory **0.9** · dss-inventory-tools **6** (73)
#     dss-meters **1.5** · dss-meters-tools **2**       (62)
#     dss-approvals **0.2**(62) · 🔵 **dss-approvals-tools 는 한 번도 없었다**
#   🔴 **자기 자신을 세면 늘 「이미 최신」이 된다** — 글롭에서 이 판을 빼라.
#   🔴🔴 **태그를 바꾸는 자리가 이 파일에 둘, 82-deploy.sh 에 넷이다.**
#      여기: **IMAGES** 와 **머리말**. 저기: **SITES · TOOLS · TARS · tar2tag**.
#      [실측] 78번과 80번이 **두 판 연속** tar2tag 를 빠뜨려 --preload 가 멈췄다.
#
# ── 🔴 모드 셋 ────────────────────────────────────────────────────────
#   --verify 🔴 **이미 구운 열다섯을 다시 재기만 한다.** docker build 도 docker save 도
#            한 줄 안 돌리고 **묶음도 다시 안 만든다**(만들면 md5 가 바뀐다).
#            🔴 6절의 기대값이 **뒤집힌다** — 태그가 **있어야** 한다.
#   --check  재기만 한다. 아무것도 굽지 않고 아무 파일도 만들지 않는다(폴더도).
#   --go     --check 를 **먼저 그대로 돌리고**, 하나라도 ✗ 나 ? 가 있으면 멈춘다.
#            전부 ✓ 일 때만 **열다섯을 굽고** tar 로 뽑고 **이미지 안을 센다.**
#   🔵 세 모드가 **같은 함수**로 잰다(check_all · inside_check · migtar_inside).
#      두 벌로 적으면 어긋난다.
#
# ── 🔴 ✓ / ✗ / ? 로 센다 ───────────────────────────────────────────────
#   ✓ 재서 맞았다   ✗ 재서 틀렸다   ? **못 쟀다**
#   🔴 ? 를 통과로 세지 않는다. 하나라도 있으면 **종료 코드 1** 이다.
#
# ── 🔴 tar 크기를 **두 번** 견준다 ────────────────────────────────────
#   ① **지난 판 tar 와** 견준다. 🔴 **게시판 도구만 지난 판 바이트가 이 저장소
#      어디에도 안 적혀 있다**[실측 2026-12-07 · README·nas/setup 전수] —
#      dss-board-tools:1 은 25~29번 시절이라 TARS 표가 없던 꼴이다.
#      그 하나만 **none** 이라 ①번을 건너뛴다. 🔵 0 을 기대값으로 쓰면
#      「차이 무한%」로 **가짜 ✗** 가 난다.
#      🔵 **이번에 구운 바이트를 README 에 적어 두면 다음 판이 strict 로 올린다.**
#   ② **그 이미지 자신과** 견준다. 가지가 둘이다:
#      · containerd 저장소면 inspect .Size 가 **압축된 내용 크기**라 90~110%.
#      · 고전 저장소면 **펼친 크기**라 tar 는 그 **1/4쯤**(10~45%).
#   🔴 **tar 지문은 'docker image inspect' 의 .Id 와 맞대지 않는다.** 그것은 애초에
#      다른 값이다. 맞댈 상대는 **빌드 로그의 'exporting config sha256:'** 이다.
#   🔴🔴 **게시판·계측기·승인함의 지난 판 바이트는 오래됐다**(31번 2026-10-22 ·
#      62번 2026-11-13). 그 사이 베이스 이미지가 바뀌었을 수 있어 **loose** 로 둔다 —
#      25% 를 넘으면 ⚠️ 로만 세고 60% 를 넘으면 ✗ 다.
#
# ── 🔴 이 환경의 함정 (36~81-build.sh 에서 그대로 가져온 처방) ────────
#   ① **경로에 한글이 있다.** 모든 경로를 큰따옴표로 감싼다. 저장소 자리를 적어
#      넣지 않고 **이 파일의 자리에서 계산한다**(SCRIPT_DIR → DEV).
#   ② 🔴 **tar 가 C: 를 원격 호스트로 읽는다.** to_unix() 가 C:/… 를 /c/… 로 바꾸고,
#      docker save 와 **묶음 만들기**는 작업 폴더로 **들어가서 상대경로**로 쓴다.
#   ③ 🔵 docker build 는 개발 서버를 안 내려도 된다(.dockerignore 가 .next 를 막는다).
#      [실측 2026-12-07] 여덟 집 다 그 줄이 있다.
#   ④ 🔴 **이미지 안을 재는 명령에 한글이 들어간다.** 이번 판의 **기능 표식은 전부
#      ASCII** 지만 **뒷걸음 표식에는 한글이 여럿**이다. 그래서 70번의
#      **바이트 확인 절(1-ㄷ)**이 그대로 있다. 🔵 경계가 깨지면 **한글 뒷걸음만
#      한꺼번에 0** 이 되고 ASCII 기능 표식은 멀쩡하다 — 그것 자체가 증거다.
#   ⑤ 🔵 **이번 범위에는 괄호가 든 경로가 열둘이고 대괄호가 하나다**
#      (휴가의 [id]/change). 🔴 목록을 넘기는 길은 **here 문서 + while read** 와
#      **grep -Fx** 로만 썼고, 컨테이너 안에서도 **set -f** 로 글롭을 끈다.
#      🔵 **도구 표식의 과녁 일곱 중 여섯이 괄호가 든 경로**라 그 길이 살아 있는지
#      값으로 드러난다. 🔵 대괄호 폴더의 시험이 조용히 안 돈 적이 이 저장소에 있다.
#      🔴🔴 **시험 목록 파일에서는 대괄호를 「*」 로 적는다** — A/S 목록에 그 실물이
#         하나 있다(5-ㅇ 이 두 꼴을 갈라서 잰다).
#   ⑥ 🔴 **grep -c 는 센 값이 0 일 때 종료 코드 1 을 낸다.** 뒤에 「|| echo ?」 같은
#      안전망을 달면 **하필 바라던 0 에서만** 그것이 터져 값이 "0 ?" 가 된다.
#      이 파일은 그 꼴을 **한 군데도 쓰지 않는다** — 「$( … || true )」 로 받는다.
#   ⑦ 🔴 **tar | grep -q 를 if 에 바로 물리지 않는다.** set -uo pipefail 아래서
#      grep -q 가 먼저 끝나면 앞의 tar 가 SIGPIPE 로 죽어 **파일이 있을 때 오히려
#      ✗** 가 난다. 🔵 이번 판은 묶음을 안 만들지만 **읽는 자리는 전부 세어서
#      담는 꼴**(grep -c · grep -o)로 남겨 두었다.
#   ⑧ 🔴 **CRLF.** 이 저장소들의 작업본은 전부 CRLF 다. Git Bash 의 grep 만 \r 를
#      걷어내고 리눅스 컨테이너의 GNU grep 은 안 걷어낸다. 줄 전체로 맞대는
#      검사(-Fx)는 **읽자마자 tr -d 로 \r 를 걷어낸 뒤** 맞댄다.
#   ⑨ 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 목록을 읽는 자리는 **읽은 줄 수를
#      함께 받아** 너무 적으면 ✗ 로 세고, **없는 경로 하나를 일부러 함께 묻는다.**
#   ⑩ 🔴 **bash 의 $(( )) 는 0 으로 시작하는 수를 8진수로 읽는다** — 0135·0136 를
#      셈에 넣지 않는다. 번호는 **글자로** 적어 두고 글자로 맞댄다.
#   ⑪ 🔴 **Git Bash 가 docker.exe 에 넘기는 「/ 로 시작하고 빈칸 없는」 인자를
#      윈도우 경로로 번역한다.** [실측 2026-11-18] 그것 하나로 **가짜 ✗ 일곱**이 났다.
#      처방 셋을 **다 쓴다**: dockr() 로 **docker 를 부를 때만** 끄고 ·
#      **그것이 정말 꺼졌는지 값으로 재고**(1-ㄴ) · 파일 경로는 **상대로 넘긴다.**
#      🔴 **전역 export 로 끄면 git 이 깨진다 — 실제로 깨뜨려 봤다**(✗ 스물한 개).
#   ⑫ 🔴 **stdin 을 빨아들이는 명령을 고리 안에서 부르면 고리가 한 바퀴만 돈다.**
#      처방 둘을 **함께**: **-i 를 떼고**, **함수 정의에 </dev/null 을 붙인다.**
#      🔴 그리고 **「몇 개를 봤는가」를 고리마다 세어 끝에서 단언한다.**
#      🔵 **이번 판은 집이 여덟이라 그 결함이 바로 드러난다** — 81번이 남겨 둔
#         관문이 일하는 판이다.
#   ⑬ 🔴 **기대값이 틀릴 확률이 배포만큼 높다.** ✗ 가지마다 doubt() 가 「검사를
#      먼저 의심하라」를 찍는다. ✓ 쪽 오판은 **영영 안 드러난다.**
#
# ── 🔴 bash -n 이 못 잡는 둘 — 이 파일에는 없다 ──────────────────────
#   ① 큰따옴표 안의 백틱은 명령 치환으로 읽힌다 → 이 파일에는 백틱이 **한 개도 없다.**
#   ② 읽기 전용 자리의 콜론과 꺾쇠로 빈 파일을 만드는 꼴은 ash 를 죽인다 →
#      이 파일에는 그 꼴이 **한 군데도 없다.** 빈 파일은 touch, 폴더는 mkdir.
#   🔴 19·20·21번에는 그 둘이 아직 남아 있다. **거기서 베껴 오지 마라.**
# ══════════════════════════════════════════════════════════════════════
set -uo pipefail

# ══════════════════════════════════════════════════════════════════════
# 🔴 **Git Bash 가 /app/… 을 C:/Program Files/Git/app/… 으로 바꾼다** (결함 ②)
# ══════════════════════════════════════════════════════════════════════
#   docker.exe 는 **윈도우 프로그램**이라 MSYS 런타임이 인자를 넘기기 전에
#   「유닉스 절대경로처럼 생긴 것」을 윈도우 경로로 **조용히 번역한다.** 값에
#   빈칸이 없고 / 로 시작하면 걸린다:
#
#       docker run -e F="/app/src/x.ts" …  →  컨테이너 안에서 $F 가
#       C:/Program Files/Git/app/src/x.ts  가 되어 [ -f "$F" ] 가 거짓이 된다
#
#   🔴 **전역 export 로 끄지 않는다** — git 이 깨진다. docker 를 부르는 자리에만
#      붙인다. 같은 셸에서 git 은 그대로다.
dockr() { MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' docker "$@" </dev/null; }
# 🔵 </dev/null 은 결함 ① 의 처방이다. docker run 은 -i 가 없으면 stdin 을 안 읽지만,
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
# 🔴 ✗ 가 났을 때 그 자리에서 찍는다 — 처음 도는 코드라 기대값이 틀릴 확률이
#    굽기만큼 높다. ✓ 쪽 오판은 영영 안 드러나므로 ✗ 쪽을 크게 적는다.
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

# tar 안 manifest.json 의 Config 지문 (39~70-build.sh 의 것을 글자 그대로)
tar_config_id() { # 1 tar
  tar -xOf "$1" manifest.json 2>/dev/null \
    | tr ',' '\n' | grep -o 'blobs/sha256/[0-9a-f]\{64\}' | head -1 \
    | sed 's|blobs/sha256/|sha256:|'
}

# 두 수의 차이가 몇 퍼센트인가 (정수). 0 으로 나누지 않는다.
pct_diff() { # 1 새값 2 옛값 → 퍼센트(정수). 못 재면 아무것도 안 찍는다.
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
#    🔴 **76-build.sh:353-355(그리고 그 전에 71-build.sh:386-388)에서 되살렸다.**
#       81번에는 포털이 없어 이 함수가 통째로 빠져 있었고 그 자리에 「왜 없는가」만
#       적혀 있었다. 🔴 이 집의 시험 등록 방식은 **그 한 줄**이다 — A/S 의 목록 파일
#       방식이나 재고의 글롭 방식으로 착각해 빼면 그 집의 시험 등록이
#       **아무 검사도 안 받는다.**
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
#      그래서 커밋이 더 밀려도 **고칠 자리는 커밋 수와 파일 수뿐**이다.
#
# ── 🔴🔴 저장소 **여덟** (81번은 하나였다) ────────────────────────────
#   열쇠|폴더|사람이 부르는 이름|기준 SHA|기준→main 커밋 수|개발 포트|public 이 있나
#   🔴 기준 SHA 의 출처 — **README.md 의 기준 SHA 표**(2026-12-07 갱신)이고
#      **여덟 집 모두 실측으로 다시 확인했다**(git cat-file · git rev-list --count):
#        as            7966e902  일흔일곱째가 올린 마지막 커밋 — 7.1
#        auth          cc6e8cc   일흔두째가 올린 마지막 커밋 — 2.4
#        leave         899061e   일흔셋째가 올린 마지막 커밋 — 0.7
#        improvements  43e4615   일흔두째가 올린 마지막 커밋 — 0.6
#        board         7d4f390   서른한째가 올린 마지막 커밋 — 0.3
#        inventory     18f5381   예순아홉째가 올린 마지막 커밋 — 0.9
#        meters        ab238fe   쉰여덟째가 올린 마지막 커밋 — 1.5
#        approvals     c9c0eb2   쉰여덟째가 올린 마지막 커밋 — 0.2
#   🔴 **PO 와 RF 이슈관리는 이 표에 없다** — 이번 범위에 한 줄도 없다.
#      까닭과 되살리는 법은 머리말의 「왜 없는가」 ① 에 적어 두었다.
#   🔵 **public 칸** — A/S **9개** · 포털 **6개** · 계측기 **5개** 는 실제로 차 있고,
#      휴가·개선요청·게시판·재고는 **있는데 비어 보인다**(.gitkeep 한 장뿐).
#      🔴🔴 **승인함만 no 다** — 그 집은 public/ 폴더가 **아예 없고** Dockerfile 의
#         runner 도 그 COPY 를 안 한다[실측 2026-12-07]. 다른 집 잣대를 들이대면
#         **멀쩡한 이미지가 ✗** 가 된다.
#   🔴 **차례가 뜻을 갖는다** — 82-deploy.sh 의 SITES 가 **이 차례대로** 갈아 끼운다.
#      **포털을 맨 마지막**에 둔다(내려가 있는 동안 일곱 사이트의 로그인이 멈춘다).
REPOS='
as|RF_Service_System|A/S관리|7966e902|3|3000|yes
inventory|dss-inventory|재고관리|18f5381|2|3800|yes
leave|dss-leave|휴가외근관리|899061e|4|3700|yes
board|dss-board|게시판|7d4f390|2|3400|yes
improvements|dss-improvements|개선요청|43e4615|2|3500|yes
meters|njlee|계측기관리|ab238fe|2|3300|yes
approvals|dss-approvals|통합승인함|c9c0eb2|2|3900|no
auth|dss-auth|통합로그인포털|cc6e8cc|1|3100|yes
'
# 🔴🔴 **이 표가 이 파일에 두 벌 있다**(이 자리와 아래쪽). bash 는 **아래가**
#    **이기므로** 앞 벌은 죽은 코드다 — 77·81-build.sh 에도 그랬고 그대로 내려왔다.
#    🔴 **둘 다 같은 값으로 고쳤다.** 한쪽만 고치면 「고쳤는데 안 바뀐다」가 된다.
#    🔵 **일부러 두 벌을 남겼다** — 한 벌로 줄이면 diff 가 커져 「복사하고 값만
#       고쳤다」를 눈으로 검수하기 어려워진다(2026-11-19 결정).
REPOS_WANT=8
# 🔵 DB 는 dss-pg-app(5442) · dss-pg-auth(5444)가 개발 PC 에 떠 있다. 🔴 **끄지
#    않는다** — 이 파일은 DB 에 한 번도 안 붙는다(개발 PC 에서는 운영 DB 를 못 본다).
DB_PORTS='5442 5444'
# 🔴 7-ㄴ 의 관문이 보는 수 — 저장소 8 + DB 2 = **10**. 81번은 3 이었다(집이 하나).
PORTS_WANT=10

# ── 🔴 굽는 **열다섯** (앱 8 + 도구 7) ────────────────────────────────
#   열쇠|저장소폴더|새 태그|타깃(-=기본 runner)|지난판 tar 이름|지난판 tar 바이트|엄함
#   🔴 지난판 바이트의 출처는 아래에 적어 두었다.
#   🔵 엄함: strict = 25% 넘으면 ✗ · loose = 25% ⚠️ · 60% 넘으면 ✗ · none = 건너뛴다
#   🔴 **strict 는 다섯 집뿐이다** — A/S·포털·휴가·개선요청·재고는 지난 판이
#      최근(2026-11-26 ~ 12-04)이고 [실측] package-lock.json 이 **한 줄도 안
#      바뀌었다**(5-ㄷ 가 값으로 잰다).
#   🔴🔴 **게시판·계측기·승인함은 loose 다** — 지난 판 바이트가 **31번(2026-10-22)과
#      62번(2026-11-13)** 것이다. 그 사이 베이스 이미지(node 알파인·슬림)가 바뀌었을
#      수 있어 25% 를 넘어도 **⚠️ 로만** 세고 60% 를 넘으면 ✗ 다.
#   🔴🔴 **게시판 도구만 none 이다** — dss-board-tools-1.tar 의 바이트가 **이 저장소
#      어디에도 안 적혀 있다**[실측 2026-12-07 · README·nas/setup 전수 grep].
#      25~29번은 TARS 표가 없던 옛 꼴이다. 🔴 **0 을 적지 마라** — 「차이 무한%」로
#      **가짜 ✗** 가 난다. 🔵 이번에 구운 바이트를 README 에 적어 두면 다음 판이 올린다.
IMAGES='
as|RF_Service_System|dss-as:7.2|-|dss-as-7.1.tar|137224704|strict
astools|RF_Service_System|dss-as-tools:39|tools|dss-as-tools-38.tar|227405312|strict
inventory|dss-inventory|dss-inventory:1.0|-|dss-inventory-0.9.tar|95483904|strict
inventorytools|dss-inventory|dss-inventory-tools:7|tools|dss-inventory-tools-6.tar|213390848|strict
leave|dss-leave|dss-leave:0.8|-|dss-leave-0.7.tar|75230720|strict
leavetools|dss-leave|dss-leave-tools:5|tools|dss-leave-tools-4.tar|190319104|strict
board|dss-board|dss-board:0.4|-|dss-board-0.3.tar|96269312|loose
boardtools|dss-board|dss-board-tools:2|tools|dss-board-tools-1.tar|0|none
improvements|dss-improvements|dss-improvements:0.7|-|dss-improvements-0.6.tar|94994432|strict
improvementstools|dss-improvements|dss-improvements-tools:4|tools|dss-improvements-tools-3.tar|212199936|strict
meters|njlee|dss-meters:1.6|-|dss-meters-1.5.tar|114123776|loose
meterstools|njlee|dss-meters-tools:3|tools|dss-meters-tools-2.tar|221722112|loose
approvals|dss-approvals|dss-approvals:0.3|-|dss-approvals-0.2.tar|94961152|loose
auth|dss-auth|dss-auth:2.5|-|dss-auth-2.4.tar|113710592|strict
authtools|dss-auth|dss-auth-tools:8|tools|dss-auth-tools-7.tar|212413952|strict
'
HOWMANY=15
# 🔴 **승인함에는 도구 줄이 없다** — Dockerfile 에 tools 스테이지가 **없다**
#    [실측 2026-12-07]. 🔴 「빠뜨린 것」이 아니다 — 5-ㄱ 이 「없다」를 값으로 잰다.
# 🔴 **태그 번호를 지어내지 않았다.** 읽은 자리:
#    dss-as:7.1 · dss-as-tools:38                 → 81-deploy.sh (SITES·TOOLS)
#    지난판 바이트 137224704 · 227405312           → 81-deploy.sh:559-560 (TARS)
#    dss-auth:2.4 · tools:7 · 113710592 · 212413952 → 76-deploy.sh (SITES·TOOLS·TARS)
#    dss-leave:0.7 · 75230720                      → 77-deploy.sh (SITES·TARS)
#    dss-leave-tools:4 · 190319104                 → 76-deploy.sh
#    dss-improvements:0.6 · tools:3 · 94994432 · 212199936 → 76-deploy.sh
#    dss-board:0.3 · 96269312                      → 31-deploy.sh:240
#    dss-board-tools:1                             → 25-deploy.sh:139 (🔴 바이트 없음)
#    dss-inventory:0.9 · tools:6 · 95483904 · 213390848 → 73-deploy.sh
#    dss-meters:1.5 · tools:2 · 114123776 · 221722112   → 62-deploy.sh
#    dss-approvals:0.2 · 94961152                  → 62-deploy.sh
#    🔵 [실측 2026-12-07] nas/setup 의 **82번을 뺀 글롭**([0-9][0-9]-*.sh)을 훑어
#       위 값이 **가장 큰 태그**임을 값으로 확인했다.
#       🔴 **자기 자신을 세면 늘 「이미 최신」이 된다.**

# ── 🔵🔵 마이그레이션 — **여덟 집 전부 0건이다** ─────────────────────
#   🔴 **A/S 는 .sql 이 볼륨에서 돈다** — 아래 수는 **저장소**의 장 수이고,
#      운영의 그 수는 82-deploy.sh 가 DB 와 볼륨에서 따로 잰다.
AS_SQL_WANT=136
AS_SQL_WAS=136
#   🔵 이번 범위의 drizzle/ 변경은 **여덟 집 다 0줄**이다[실측 2026-12-07].
AS_DRIZZLE_DIFF_WANT=0
#   🔵 **이번 판이 올리는 번호가 없다.** 「생기면 안 되는 것」은 **0136** 이다.
#      🔵 번호를 **글자로** 적어 글자로 맞댄다 — $(( )) 는 0 으로 시작하는 수를
#         8진수로 읽는다.
AS_NEW_MIGS=''
AS_NEW_MIGS_WANT=0
AS_NEXT_MIG=0136
#   🔴 **「없다」만 재면 번호가 빗나가도 통과한다** — 반대쪽 「있는가」를 같은 줄에서
#      함께 센다(70번이 AS_NEXT_MIG 가 한 칸 빗나가 **두 판 연속 아무것도 안 막은**
#      것을 잡아낸 뒤로 생긴 규율이다).
AS_LAST_MIG=0135
#   🔵 **잴 새 .sql 이 0장이라 이 둘은 합이 0 이어야 한다** — 고리가 0바퀴 돈다.
AS_ADDVALUE_WANT=0
AS_ADDCOL_WANT=0
#   🔵 **일흔셋째가 만든 표** — 뒷걸음으로 본다(82-deploy.sh 가 DB 에서 같은 것을 센다).
AS_ENUM_NAME=domestic_order_quotes
AS_ENUM_VALUE=domestic_order_quotes
AS_ENUM_BEFORE=domestic_orders

# ══ 🔴🔴 집마다 **저장소 drizzle/ 이 몇 장인가** (76-build.sh 에서 되살렸다) ══
#   열쇠|저장소 .sql 수|마지막 번호|생기면 안 되는 다음 번호|도는 자리
#   🔴🔴 **도는 자리가 집마다 다르다 — 세 가지다:**
#      · volume  A/S 만. 이미지 안은 **0장**이고 /volume1/dss/as-migrations 가 붙는다
#      · image   포털·휴가·개선요청·게시판·재고. .sql 이 **도구 이미지 안에** 구워져 간다
#      · none    🔴 **계측기.** 그 집 Dockerfile 의 tools 스테이지는 drizzle/ 을
#                **안 담는다**[실측 2026-12-07] — 이미지 안이 **0장**인 것이 정상이다
#   🔴 한 잣대로 뭉뚱그리면 **셋 중 둘이 반드시 가짜 ✗** 가 된다(62-build.sh 의 경고).
#   🔵 **승인함은 이 표에 없다** — drizzle/ 폴더 자체가 없는 집이다(4-ㄹ 이 값으로 잰다).
#   🔴 번호는 **글자로** 적어 글자로 맞댄다.
MIGS='
as|136|0135|0136|volume
inventory|28|0027|0028|image
leave|5|0004|0005|image
board|1|0000|0001|image
improvements|4|0003|0004|image
meters|3|0002|0003|none
auth|11|0010|0011|image
'
MIGS_WANT=7
MIG_DIFF_WANT=0
# 🔵 **운영이 지금 들고 있어야 하는 수** — 개발 PC 에서는 못 잰다. 82-deploy.sh 가
#    DB 에 물어 확인하고, **바뀌었으면 거기서 멈춘다.** 여기서는 찍어 두기만 한다.
PROD_MIGS_NOTE='A/S 136 · 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 계측기 3 · 포털 11 — **일곱 집 다 그대로**(승인함은 DB 가 없다)'

# ══ 🔴 마이그레이션 안전 잣대 — 62·66·71·75·76·81번에서 글자 그대로 가져왔다 ══
#   🔴 **잣대가 죽어 있으면 「지우는 문장 0줄」이 아무것도 안 재는 ✓ 가 된다.**
#      그래서 4-ㄱ 이 표본 **여덟**으로 **잣대부터** 잰다.
#   🔴🔴 **이번 판은 잴 .sql 이 0장이다. 그래도 표본 여덟을 하나도 안 뺐다** —
#      여기서 재는 것은 **잣대 자신**이지 이번 범위가 아니다.
DESTRUCTIVE_RE='DROP[[:space:]]+(TABLE|COLUMN|SCHEMA)|TRUNCATE|DELETE[[:space:]]+FROM'
SQL_COMMENT_RE='^[[:space:]]*--'
MIG_DROP_WANT=0
# 🔵 **창 안 여덟** — 묶음을 안 보내는 판이지만 **창 안 검사는 그대로 둔다**(뒷걸음).
#    .sql 과 스냅샷이 짝으로 있는가를 본다. [실측 2026-12-07] 여덟 다 1·1 이다.
AS_KEEP_MIGS='0128 0129 0130 0131 0132 0133 0134 0135'
AS_KEEP_MIGS_WANT=8
# ══ 🔵 **지금 incoming 에 있는 묶음의 지문** — 이번 판은 안 건드린다 ══
#   🔵 [실측 2026-12-03 · 일흔셋째 --count] NAS 의 setup/incoming 에 **136장**짜리가
#      그대로 있다. 🔵 **그대로 두는 것이 맞다** — 이미 적용된 그것이다.
#   🔴 **이번 판은 묶음을 안 만들고 안 보낸다.** 4-ㅁ 은 **지문으로 확인만** 한다.
OLD_MIGTAR_SIZE=2740442
OLD_MIGTAR_MD5=8dcfdd033a64129716b0f783cb5bad59

# ══ 🔵🔵 서브모듈 — **한 집도 안 움직인다** (81번과 판정이 뒤집힌다) ══
#   [실측 2026-12-07 · git submodule status 와 git ls-tree 로 기준판·지금을 둘 다 쟀다]
#   · 여덟 집의 vendor/dss-ui 가 **1210d112 그대로**
#   · A/S 의 vendor/dss-core 가 **dadb200b 그대로** (🔵 dss-core 는 A/S·PO 만 쓴다)
#   🔴 **81번 머리말의 「dss-core 가 움직인다」는 77판에서 따라온 낡은 글이었다** —
#      실측으로는 81번도 안 움직였다. 이 판에서 글과 기대값을 함께 고쳤다.
AS_CORE_PIN=dadb200bb5394a8285578e43fab1f5b2f105f77a
# 🔴 **옛 핀**(일흔셋째 직전). 🔵 이 판에서는 「지금 핀이 이 값이면 되감긴 것」이다.
AS_CORE_PREV_PIN=a464752e8b3c995bc2cbd04a7a8b004d74b1f48b
UI_PIN=1210d112f3d7d142942fa1811262dadaed293425
# 🔵 작업본이 **핀 위에** 서 있어야 한다 — 핀보다 앞서 있으면 안 올라간 커밋을 굽는다.
AS_CORE_COMMITS_WANT=0
# 🔵 **옛 핀 → 지금 핀 사이의 커밋·파일 수.** 일흔셋째가 옮긴 폭 그대로다 —
#    🔴 이 판에서는 「그만큼 떨어져 있는가」를 **뒷걸음**으로 본다(안 움직였다는 증거).
AS_CORE_MOVED_COMMITS=1
AS_CORE_MOVED_FILES=2
# 🔴 **핀만 보면 빈 서브모듈도 통과한다** — 쉰여덟째가 올린 것이 거기 있는지 함께 본다.
AS_CORE_KEEP_FILE=src/schema/portal-approval-delegations.ts
AS_CORE_KEEP_TABLE=portal_approval_delegations
AS_CORE_KEEP_EXPORT=portal-approval-delegations
# 🔴 **예순일곱째가 그 안에 더한 것 — 파일 셋에 칸 넷**(3-ㄹ).
#   파일|DB 칸 이름|속성 이름
#   🔴 넷을 **다** 본다. 하나만 보면 「세 갈래 중 하나만 담긴 공용 스키마」를 못 가른다.
#   🔵 이 판에서 이 표의 뜻은 「**아직 있다**」다 — 🔴 **지우지 않았다.**
AS_CORE_NEW='
src/schema/domestic-order-due-dates.ts|confirmed_at|confirmedAt
src/schema/domestic-order-due-dates.ts|confirmed_by|confirmedBy
src/schema/procedure-template-nodes.ts|share_doc_relative_path|shareDocRelativePath
src/schema/repair-case-flowchart-nodes.ts|share_doc_relative_path|shareDocRelativePath
'
AS_CORE_NEW_WANT=4
# 🔵 **일흔셋째가 공용 스키마에 더한 것** (3-ㅁ)
#   파일|글자|옛 핀의 줄 수|지금 줄 수
#   🔴 **이번 판은 서브모듈이 한 장도 안 움직인다** — 이 절의 뜻은 **뒷걸음**이다:
#      일흔셋째가 더한 그 파일이 **아직 있는가**. 옛 핀(a464752)에는 **0줄**이고
#      지금 핀에는 **4줄**이라 「되감겼는가」가 값으로 갈린다.
#   🔴 **절을 지우지 않았다** — 서브모듈이 다시 움직이는 날 기대값만 되돌리면 된다.
AS_CORE_THIS='
src/schema/domestic-order-quotes.ts|domestic_order_quotes|0|4
'
AS_CORE_THIS_WANT=1
# 🔵 **dss-ui 안이 비지 않았는가** — 핀만 보면 **빈 서브모듈도 통과한다.**
#    메뉴바와 알림 종이 그 안에서 온다 — 비면 앱이 Module not found 로 안 구워진다.
UI_KEEP_FILE=src/index.ts
UI_KEEP_A=notification-bell
UI_KEEP_B=service-menu
UI_MIN_FILES=4
#   열쇠|서브모듈이 있나(yes|no)
#   🔵 여덟 집 다 vendor/dss-ui 가 있다. 🔴 A/S 만 dss-core 가 **하나 더** 있고
#      그것은 3-ㄱ·3-ㄷ·3-ㄹ·3-ㅁ 이 따로 본다.
SUBS='
as|yes
inventory|yes
leave|yes
board|yes
improvements|yes
meters|yes
approvals|yes
auth|yes
'
SUBS_WANT=8
SUBS_YES_WANT=8

# ══ 🔴 바뀐 파일 수 — [실측 2026-12-07] ═══════════════════════════════
#   열쇠|전체|src/|scripts/|drizzle/|vendor+.gitmodules|새 파일|지운 파일|괄호|대괄호|시험
#   🔴🔴 **이 표가 「이번 범위」를 말하는 자리 둘 중 하나다**(다른 하나는 REPOS 의
#      커밋 수). 범위가 늘면 **여기만** 고치면 된다 — 아래 절들은 전부 이 표를 본다.
#   🔵 **지운 파일 칸만 ✗ 를 낸다** — 나머지는 ⚠️ 다(사람이 하나 더 밀 수 있다).
#   🔵 **지움이 여덟 집 다 0 이다.**
#   🔴 **휴가의 「시험 0」이 맞다** — 그 집 시험은 **scripts/test-*.ts** 라
#      *.test.ts 꼴이 아니다. 그 집 등록은 5-ㅇ 이 **따로** 잰다.
#   🔵 **게시판·재고·승인함의 시험은 tests/ 아래**라 src/ 칸에 안 들어간다.
#   🔵 **괄호는 열둘**(집집마다 (app)·(internal) 레이아웃) · **대괄호는 하나**
#      (휴가의 [id]/change). 🔴 **그 셈을 빼지 않았다** — 67번이 0 이었는데 안 빼서
#      68번의 [id] 를 잡았다.
CHANGED='
as|14|13|1|0|0|5|0|1|0|5
inventory|5|4|0|0|0|3|0|1|0|1
leave|24|16|5|0|0|9|0|5|1|0
board|7|4|0|0|0|5|0|1|0|1
improvements|9|8|1|0|0|3|0|2|0|3
meters|5|5|0|0|0|3|0|1|0|2
approvals|5|4|0|0|0|3|0|1|0|1
auth|9|8|0|0|0|3|0|0|0|1
'
CHANGED_WANT=8

# ══ 🔴 npm 명령 수 — [실측 2026-12-07] ════════════════════════════════
#   열쇠|기준|지금
#   🔴 「안 걸린다」도 **값으로 잰다.** 바뀌었는데 안 적어 두면 다음 판이 그 거짓을
#      근거로 「안 구워도 된다」를 꺼낸다(41번이 Missing script 로 데였다).
#   🔴🔴 **두 집이 는다** — 휴가 **33 → 35**(test:kr-holidays · test:proxy-rules) ·
#      게시판 **10 → 11**(test). 🔴 그 둘은 **ㄱ 잣대가 걸리는 집**이다.
#   🔵 승인함도 여기 있다 — **도구 이미지가 없어도** package.json 은 있다.
NPMCOUNT='
as|39|39
inventory|17|17
leave|33|35
board|10|11
improvements|11|11
meters|20|20
approvals|6|6
auth|26|26
'
NPMCOUNT_WANT=8

# ══ 🔴 **도구를 굽는 까닭** — 값으로 가린다 ═══════════════════════════
#   ㄴ) tools 스테이지가 담는 것 중 바뀐 파일 수.
#
#   🔴🔴 **정규식을 | 로 나누는 표에 넣지 않는다 — 정규식 안에 | 가 들어 있다.**
#      [실측 2026-11-25 · 73번의 첫 --go] 처음에는 「열쇠|정규식|기대 수」 로 적었는데,
#      IFS='|' read 가 **정규식을 토막 내어** RE 가 「^(src/」 가 됐다. 그래서
#        grep: Unmatched ( or \(
#      로 grep 이 죽고 수가 **?** 가 되어 **⚠️ 둘**이 났다.
#      🔵 **정규식은 스칼라로 두고** 표에는 **열쇠와 기대 수만** 둔다.
#   🔴🔴 **집마다 담는 것이 다르다. 베끼지 마라**[실측 2026-12-07 · Dockerfile 전수]:
#      · A/S       src · scripts · vendor · 설정 셋      (🔴 **drizzle 을 안 담는다**)
#      · 포털      src · scripts · drizzle · 설정 셋     (🔴 vendor 를 안 담는다)
#      · 휴가      src · scripts · vendor · drizzle · 설정 셋
#      · 게시판    src · scripts · vendor · drizzle · 설정 셋
#      · 재고      src · scripts · drizzle · 설정 셋     (🔴 vendor 를 안 담는다)
#      · 개선요청  src · drizzle · 설정 셋               (🔴 **scripts 도 vendor 도 안 담는다**)
#      · 계측기    src · scripts · 설정 둘               (🔴 **drizzle 도 vendor 도 안 담는다**)
#      · 승인함    🔵 도구가 **없다** — 여기 수는 **앱 이미지가 담는 것**이다
AS_PAYLOAD_RE='^(src/|scripts/|vendor/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
AUTH_PAYLOAD_RE='^(src/|scripts/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
LEAVE_PAYLOAD_RE='^(src/|scripts/|vendor/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
BOARD_PAYLOAD_RE='^(src/|scripts/|vendor/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
INV_PAYLOAD_RE='^(src/|scripts/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
IMP_PAYLOAD_RE='^(src/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
METERS_PAYLOAD_RE='^(src/|scripts/|package\.json|tsconfig\.json)'
APPROVALS_PAYLOAD_RE='^(src/|package\.json|tsconfig\.json)'
payload_re() { # 1 집 열쇠
  case "$1" in
    as)           printf '%s' "$AS_PAYLOAD_RE" ;;
    auth)         printf '%s' "$AUTH_PAYLOAD_RE" ;;
    leave)        printf '%s' "$LEAVE_PAYLOAD_RE" ;;
    board)        printf '%s' "$BOARD_PAYLOAD_RE" ;;
    inventory)    printf '%s' "$INV_PAYLOAD_RE" ;;
    improvements) printf '%s' "$IMP_PAYLOAD_RE" ;;
    meters)       printf '%s' "$METERS_PAYLOAD_RE" ;;
    approvals)    printf '%s' "$APPROVALS_PAYLOAD_RE" ;;
  esac
}
# 🔵 담기지 **않는** 것도 적어 둔다 — 「빠지는 것」을 결함으로 읽지 않게:
#    휴가 docs/ **2장**(HTML) · 개선요청 scripts/test-lists/unit.txt **1장**
#    (그 집은 scripts 를 안 담는다) · 게시판 tests/ **2장** · 재고 tests/ **1장** ·
#    승인함 tests/ **1장**.
TOOLS_PAYLOAD='
as|14
inventory|4
leave|22
board|5
improvements|8
meters|5
approvals|4
auth|9
'
TOOLS_PAYLOAD_WANT=8
# 🔴 **잣대가 살아 있는가를 표본으로 먼저 잰다** — 이것이 있었으면 73번의 그 결함이
#    첫 --check 에서 잡혔다. 담기는 줄 하나와 안 담기는 줄 하나를 함께 묻는다.
PAYLOAD_PROBE_HIT='src/lib/x.ts'
PAYLOAD_PROBE_MISS='docs/x.md'
#   ㄷ) 🔴 **도구의 import 닫힘** — scripts/ 가 그 모듈을 import 로 부르는 자리.
#      파일|그 파일이 import 하는 모듈
#   🔵 **이번 판에도 이 잣대가 안 걸린다** — 과녁(domestic-order-list.ts)이 이번
#      범위에 **0줄**이다. 🔴 그래도 절을 빼지 않고 **잣대가 살아 있는지**를 잰다:
#      그 둘이 아직 그 모듈을 부르는가(2장 · 각 1줄) · 과녁이 바뀐 목록에 몇 줄인가(0).
#      빼면 다음 판이 「ㄷ 는 원래 없는 절」로 읽는다.
TOOL_IMPORTERS='
scripts/lib/delivered-date-sync-survey.ts|../../src/lib/domain/domestic-order-list
scripts/lib/requested-due-date-sync-survey.ts|../../src/lib/domain/domestic-order-list
'
TOOL_IMPORTERS_WANT=2
TOOL_IMPORT_TARGET=src/lib/domain/domestic-order-list.ts
TOOL_IMPORT_TARGET_WANT=0

# ══ 🔴 Dockerfile 이 담는 길 — **서른 줄** ════════════════════════════
#   열쇠|정규식|있어야 하나(yes/no)|사람이 읽을 말
#   🔴🔴 **집마다 정반대인 줄이 넷이다**(drizzle · vendor · scripts · tools 스테이지).
#      **한 줄로 베끼면 둘 중 하나가 반드시 가짜 ✗** 가 된다(62-build.sh:34-35 의 경고).
#   🔴 [실측 2026-12-07] 서른 줄을 전부 grep 으로 값으로 확인했다.
COPYRULES='
as|^COPY .*scripts \./scripts|yes|A/S 도구가 scripts/ 를 담는다 (바뀐 시험 목록 1장이 여기다)
as|^COPY .*src \./src|yes|🔴 A/S 도구가 src/ 를 담는다 — 바뀐 13장이 전부 여기다
as|^COPY .*vendor \./vendor|yes|🔴 A/S 도구가 vendor/ 를 담는다 (dss-core · dss-ui 둘 다)
as|^COPY .*drizzle \./drizzle|no|🔴 A/S 도구는 drizzle/ 을 **안 담는다** — 볼륨이 정본이다
auth|^COPY .*src \./src|yes|포털 도구가 src/ 를 담는다 — 바뀐 8장이 전부 여기다
auth|^COPY .*scripts \./scripts|yes|포털 도구가 scripts/ 를 담는다 (비상구와 check:notify 가 거기 있다)
auth|^COPY .*drizzle \./drizzle|yes|🔴 포털 도구는 drizzle/ 을 **담는다** — A/S 와 **정반대**다
auth|^COPY .*vendor \./vendor|no|🔴 포털 도구는 vendor/ 를 **안 담는다** — 휴가와 **정반대**다
leave|^COPY .*src \./src|yes|휴가 도구가 src/ 를 담는다 — 바뀐 16장이 여기다
leave|^COPY .*scripts \./scripts|yes|휴가 도구가 scripts/ 를 담는다 (시험 5장이 거기다)
leave|^COPY .*vendor \./vendor|yes|🔴 휴가 도구는 vendor/ 를 **담는다** — 포털·재고와 **정반대**다
leave|^COPY .*drizzle \./drizzle|yes|🔴 휴가 도구는 drizzle/ 을 **담는다**(5장)
board|^COPY .*src \./src|yes|게시판 도구가 src/ 를 담는다 — 바뀐 4장이 여기다
board|^COPY .*scripts \./scripts|yes|게시판 도구가 scripts/ 를 담는다 (cleanup:orphans 가 거기 있다)
board|^COPY .*vendor \./vendor|yes|🔴 게시판 도구는 vendor/ 를 **담는다**
board|^COPY .*drizzle \./drizzle|yes|🔴 게시판 도구는 drizzle/ 을 **담는다**(1장)
inventory|^COPY .*src \./src|yes|재고 도구가 src/ 를 담는다 — 바뀐 4장이 여기다
inventory|^COPY .*scripts \./scripts|yes|재고 도구가 scripts/ 를 담는다
inventory|^COPY .*drizzle \./drizzle|yes|🔴 재고 도구는 drizzle/ 을 **담는다**(28장 · A/S 와 정반대)
inventory|^COPY .*vendor \./vendor|no|🔴 재고 도구는 vendor/ 를 **안 담는다**
improvements|^COPY .*src \./src|yes|개선요청 도구가 src/ 를 담는다 — 바뀐 8장이 여기다
improvements|^COPY .*drizzle \./drizzle|yes|🔴 개선요청 도구는 drizzle/ 을 **담는다**(4장)
improvements|^COPY .*scripts \./scripts|no|🔴 개선요청 도구는 scripts/ 를 **안 담는다** — 나머지 여섯과 다르다
improvements|^COPY .*vendor \./vendor|no|🔴 개선요청 도구는 vendor/ 를 **안 담는다**
meters|^COPY .*src \./src|yes|계측기 도구가 src/ 를 담는다 — 바뀐 5장이 전부 여기다
meters|^COPY .*scripts \./scripts|yes|계측기 도구가 scripts/ 를 담는다 (매일 09:00 send-notify 가 거기 있다)
meters|^COPY .*drizzle \./drizzle|no|🔴 계측기 도구는 drizzle/ 을 **안 담는다** — 그 집은 db:migrate 를 운영에서 안 부른다
meters|^COPY .*vendor \./vendor|no|🔴 계측기 도구는 vendor/ 를 **안 담는다**
approvals|^FROM .* AS tools|no|🔴🔴 **승인함에는 도구 스테이지가 없다** — 부를 npm 명령이 여섯뿐이고 DB 도 없다
approvals|^COPY .*public \./public|no|🔴🔴 **승인함 runner 는 public/ 을 안 담는다** — 그 집은 public/ 폴더가 아예 없다
'
COPYRULES_WANT=30

# ══ 🔴 앱 번들에서 쓸 표식 — **기능 열넷은 ASCII · 하나와 뒷걸음은 한글** ══
#   열쇠|갈래(feature|keep|side)|글자|사람이 읽을 말
#   🔴 **공백이 든 표식과 한글이 있다.** 그래서 이 표는 tr -d ' ' 로 읽지 않고
#      **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴 **표식에 | 가 든 것은 하나도 없다**[값으로 확인].
#
#   🔴🔴 **기능 표식을 「코드 줄」에서 따오지 않았다** — minify 가 지역 이름을 갈아
#      치우고, 웹팩이 production 에서 **export 이름까지 줄인다**(mangleExports).
#      71번이 그 함정에 데었다: part.drawingNo, part.note 가 소스에는 1줄인데
#      **번들에서는 0/0** 이었다.
#   🔵 **이번 기능 표식은 전부 「문자열 리터럴」**이다 — 머리말 이름 · 쿠키 이름 ·
#      🔴 그리고 휴가의 **[제헌절]**(공휴일 표의 name·label 값).
#      minify 는 문자열 **내용**을 안 바꾼다.
#   🔵 **81번과 정확히 뒤집혔다** — 거기는 기능이 전부 한글이고 ASCII 가 대조였다.
#      이번엔 **기능 열넷이 ASCII** 이고 한글은 **[제헌절] 하나와 뒷걸음**이다.
#      🔴 그래서 1-ㄷ 이 ✗ 여도 **ASCII 기능 열넷은 안 죽는다** — 대신 [제헌절] 과 한글 뒷걸음이
#      한꺼번에 0** 이 된다. 그때는 **이미지가 아니라 검사가 깨진 것**이다.
#
#   🔴🔴 **아래 수는 전부 「소스에서 센 값」이다 — 번들 수가 아니다.**
#      이 파일은 **한 번도 굽지 않았다 — 재기만 했다.** 🔴 --go 가 번들 수를
#      **처음** 찍는다. 그때 기능 표식이 0 으로 나오면 **되돌리기 전에 --verify 로
#      다시 재고 이 주석부터 보라.**
#
#   🔴 feature = 기준 0 → 지금 1 이상이어야 한다(안 그러면 아무것도 안 가른다)
#      keep    = 기준에도 지금에도 1 이상이어야 한다(뒷걸음을 재는 자리)
#      side    = 🔵 **판정에 안 쓴다.** 값만 찍는다.
APPMARKS='
as|feature|x-rf-service-return-to|🔵 **ASCII** · proxy 가 지금 주소를 싣는 **요청 머리말 이름** (기준 0 → 지금 1파일)
as|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
as|keep|담을 것 없음|🔴 **한글** · 일흔일곱째의 기능 표식이 **뒷걸음으로 내려왔다** — 기준 3 → 지금 3파일
as|keep|전부 담음|🔴 **한글** · 같은 판의 덧말 — 기준 2 → 지금 2파일
as|keep|이 장비의 과거 이력|🔴 **한글** · 같은 판의 과거 이력 상자 제목 — 기준 5 → 지금 5파일
as|keep|처음 들어오는 장비입니다|🔴 **한글** · 같은 판의 「이력이 없을 때」 말 — 기준 3 → 지금 3파일
as|keep|domestic_order_quotes|🔵 **ASCII** · 일흔셋째가 만든 표 이름
as|keep|quoteLinks|🔵 **ASCII** · 일흔셋째의 객체 칸 이름
as|keep|견적서 추가|🔴 **한글** · 일흔셋째의 단추 글자
as|keep|추가 견적 발행일|🔴 **한글** · 일흔셋째의 날짜 칸 이름
as|keep|상기 조치 후 통전검사를 실시하여|🔴 **한글** · 일흔다섯째의 멘트 — 기준 2 → 지금 2파일
as|keep|VPP보호기능이 정상적으로 기능하는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 멘트 마지막 줄 — 기준 1 → 지금 1파일
as|keep|OH로써 이하의 작업을 권장드립니다.|🔴 **한글** · 같은 판의 검사보고서 「조치」 가운데 줄
as|keep|1. 인수 시의 외관과 내부 확인 후 이상이 없는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 「확인내용」 첫 항목
as|keep|이 절차는 끝났습니다|🔴 **한글** · 일흔여섯째의 글자 — 기준 2 → 지금 2파일
as|keep|가지 않은 가지라 그대로 둡니다|🔴 **한글** · 같은 판의 그 말 뒷부분
as|keep|이 건의 내자 견적서에 적은 부품|🔴 **한글** · 같은 판의 물려받기 구역 제목
as|keep|이 건의 내자 견적서 번호에 -1 을 붙인 번호입니다|🔴 **한글** · 같은 판의 발행번호 곁말
as|keep|폴더 이름 (선택)|🔴 **한글** · 일흔한째의 기능 표식이 내려왔다 — 기준 8 → 지금 8파일
as|keep|확장자는 원본과 같게 유지됩니다|🔴 **한글** · 일흔한째가 올린 안내
as|keep|반환 요청|🔴 **한글** · 예순아홉째의 글자 — 기준 8 → 지금 8파일
as|keep|return-candidates|🔵 **ASCII** · 예순아홉째가 올린 통로 주소
as|keep|NO_WAITING_REPAIR_STEP|예순여덟째가 올린 문자열 리터럴
as|keep|shareDocRelativePath|예순일곱째가 올린 칸 이름 (71번 실측 번들 23)
as|keep|도번 / 비고|🔴 **한글**. 예순여섯째가 올린 placeholder 꼬리
as|keep|hasLiveApproval|예순네째가 올린 프롭 이름
as|keep|domesticOrders.completedEdit|예순세째가 올린 권한 열쇠
as|keep|faultTags|예순두째가 올린 칸 이름
as|keep|portal_approval_delegations|쉰여덟째가 올린 글자
as|keep|domesticOrders.view|쉰여섯째가 올린 권한 열쇠
as|side|isScreenRequest|🔵 곁들이 — 이번 판의 **함수 이름**. 🔴 minify 가 줄일 수 있어 판정에 안 쓴다
as|side|UNAUTHENTICATED|🔵 곁들이 — 401 의 code 값. 🔴 **옛 판에도 36파일에 있다** — 아무것도 안 가린다
inventory|feature|x-inventory-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
inventory|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
inventory|keep|portal_approval_delegations|쉰여덟째가 올린 표 이름 — 기준 14 → 지금 14파일
inventory|keep|stock_issue_approval_steps|그 앞 판이 올린 표 이름 — 기준 10 → 지금 10파일
inventory|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
leave|feature|x-leave-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
leave|feature|제헌절|🔴 **한글** · 공휴일 표의 **값 리터럴**(name·label · src/lib/kr-holidays.ts:91·148) — 기준 0 → 지금 2파일 · 🔵 구운 번들에 **1개** 실측
leave|keep|web_portal_approval_delegations|쉰여덟째가 올린 표 이름 — 기준 5 → 지금 5파일
leave|keep|web_approval_steps|쉰여덟째가 올린 표 이름 — 기준 4 → 지금 4파일
leave|keep|"unreachable"|🔵 **ASCII** · 일흔두째가 올린 상태 글자 — 기준 2 → 지금 2파일
leave|keep|DSS 휴가/외근 관리|🔴 **한글** · 일흔두째가 바꾼 이름 — 기준 4 → 지금 4파일
leave|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
board|feature|x-board-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
board|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
board|keep|첨부파일|🔴 **한글** · 게시판 화면의 글자 — 기준 12 → 지금 12파일
board|keep|작성자|🔴 **한글** · 글 목록의 칸 제목이자 찾기 placeholder — 기준 6 → 지금 6파일 · 🔵 구운 번들에 **4개** 실측
board|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
improvements|feature|x-improvements-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
improvements|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
improvements|keep|improvement_requests|🔵 **ASCII** · pgTable 의 표 이름 — 기준 6 → 지금 6파일
improvements|keep|dss-rf-trouble|🔵 **ASCII** · 서비스 목록의 열쇠 리터럴 — 기준 2 → 지금 2파일
improvements|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
meters|feature|x-meters-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
meters|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
meters|keep|web_notifications|🔵 **ASCII** · 쉰여덟째가 보던 표 이름 — 기준 6 → 지금 6파일
meters|keep|calibration|🔵 **ASCII** · 그 집의 뼈대 낱말 — 기준 16 → 지금 16파일
meters|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
approvals|feature|x-approvals-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
approvals|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
approvals|keep|승인함|🔴 **한글** · 그 집 화면의 글자 — 기준 15 → 지금 15파일
approvals|keep|rf-service-system|🔵 **ASCII** · 쉰여덟째가 보던 서비스 열쇠 — 기준 2 → 지금 2파일
approvals|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
auth|feature|dss_logout_reauth|🔵 **ASCII** · 로그아웃 표시 **쿠키 이름** (기준 0 → 지금 3파일)
auth|keep|dss.delegations.write|쉰여덟째가 올린 권한 열쇠 — 기준 4 → 지금 4파일
auth|keep|approval_mail_kinds|결재 메일 갈래 — 기준 3 → 지금 3파일
auth|keep|notification_dismissals|종 지움 표 이름 — 기준 6 → 지금 6파일
auth|keep|휴가/외근 관리|🔴 **한글** · 일흔두째가 바꾼 이름 — 기준 18 → 지금 18파일
auth|side|prompt=login|🔵 곁들이 — 🔴 **기준판에도 2파일 있다**(그때는 주석이었다). 판정에 쓰지 마라
'
# 🔴 기능 15 + 뒷걸음 46 + 곁들이 9 = **70**
MARKS_WANT=70
#   🔴 갈래별로도 센다 — 표가 깨져 한 갈래가 통째로 빠지는 것을 막는다.
MARKS_FEATURE_WANT=15
MARKS_KEEP_WANT=46
MARKS_SIDE_WANT=9
# 🔴 **집마다 번들에서 판정에 쓰는 표식 수가 다르다** — 한 수로 뭉뚱그리면
#    여덟 중 일곱이 늘 ✗ 다. (기능 + 뒷걸음. 곁들이는 안 센다)
#    열쇠|그 집에서 판정에 쓰는 표식 수
#    🔵 81번은 여기가 스칼라 둘(AS_MARKS_JUDGE_WANT · LEAVE_MARKS_JUDGE_WANT)이었다 —
#       76-build.sh 의 **표 꼴**로 되살렸다.
#    🔴🔴 **82-deploy.sh 의 같은 표와 as 값이 다르다**(여기 30 · 거기 31) —
#       그 파일이 A/S 뒷걸음 표식을 **하나 더** 들고 있기 때문이다[2026-12-07 실측].
#       🔴 **한쪽 값을 다른 쪽에 베끼지 마라** — 베끼면 --preload 가 가짜 ✗ 를 낸다.
#       🔵 두 파일 다 **제 APPMARKS 로 세는 대조 절**을 갖고 있다(여기 5-ㅂ 앞 ·
#          거기 3-ㄱ-1). 그 절이 베끼기를 잡는다.
MARKS_JUDGE='
as|30
inventory|4
leave|6
board|4
improvements|4
meters|4
approvals|4
auth|5
'
MARKS_JUDGE_WANT=8

# 두 수의 차이가 몇 퍼센트인가 (정수). 0 으로 나누지 않는다.
pct_diff() { # 1 새값 2 옛값 → 퍼센트(정수). 못 재면 아무것도 안 찍는다.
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
#    🔴 **76-build.sh:353-355(그리고 그 전에 71-build.sh:386-388)에서 되살렸다.**
#       81번에는 포털이 없어 이 함수가 통째로 빠져 있었고 그 자리에 「왜 없는가」만
#       적혀 있었다. 🔴 이 집의 시험 등록 방식은 **그 한 줄**이다 — A/S 의 목록 파일
#       방식이나 재고의 글롭 방식으로 착각해 빼면 그 집의 시험 등록이
#       **아무 검사도 안 받는다.**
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
#      그래서 커밋이 더 밀려도 **고칠 자리는 커밋 수와 파일 수뿐**이다.
#
# ── 🔴🔴 저장소 **여덟** (81번은 하나였다) ────────────────────────────
#   열쇠|폴더|사람이 부르는 이름|기준 SHA|기준→main 커밋 수|개발 포트|public 이 있나
#   🔴 기준 SHA 의 출처 — **README.md 의 기준 SHA 표**(2026-12-07 갱신)이고
#      **여덟 집 모두 실측으로 다시 확인했다**(git cat-file · git rev-list --count):
#        as            7966e902  일흔일곱째가 올린 마지막 커밋 — 7.1
#        auth          cc6e8cc   일흔두째가 올린 마지막 커밋 — 2.4
#        leave         899061e   일흔셋째가 올린 마지막 커밋 — 0.7
#        improvements  43e4615   일흔두째가 올린 마지막 커밋 — 0.6
#        board         7d4f390   서른한째가 올린 마지막 커밋 — 0.3
#        inventory     18f5381   예순아홉째가 올린 마지막 커밋 — 0.9
#        meters        ab238fe   쉰여덟째가 올린 마지막 커밋 — 1.5
#        approvals     c9c0eb2   쉰여덟째가 올린 마지막 커밋 — 0.2
#   🔴 **PO 와 RF 이슈관리는 이 표에 없다** — 이번 범위에 한 줄도 없다.
#      까닭과 되살리는 법은 머리말의 「왜 없는가」 ① 에 적어 두었다.
#   🔵 **public 칸** — A/S **9개** · 포털 **6개** · 계측기 **5개** 는 실제로 차 있고,
#      휴가·개선요청·게시판·재고는 **있는데 비어 보인다**(.gitkeep 한 장뿐).
#      🔴🔴 **승인함만 no 다** — 그 집은 public/ 폴더가 **아예 없고** Dockerfile 의
#         runner 도 그 COPY 를 안 한다[실측 2026-12-07]. 다른 집 잣대를 들이대면
#         **멀쩡한 이미지가 ✗** 가 된다.
#   🔴 **차례가 뜻을 갖는다** — 82-deploy.sh 의 SITES 가 **이 차례대로** 갈아 끼운다.
#      **포털을 맨 마지막**에 둔다(내려가 있는 동안 일곱 사이트의 로그인이 멈춘다).
REPOS='
as|RF_Service_System|A/S관리|7966e902|3|3000|yes
inventory|dss-inventory|재고관리|18f5381|2|3800|yes
leave|dss-leave|휴가외근관리|899061e|4|3700|yes
board|dss-board|게시판|7d4f390|2|3400|yes
improvements|dss-improvements|개선요청|43e4615|2|3500|yes
meters|njlee|계측기관리|ab238fe|2|3300|yes
approvals|dss-approvals|통합승인함|c9c0eb2|2|3900|no
auth|dss-auth|통합로그인포털|cc6e8cc|1|3100|yes
'
# 🔴🔴 **이 표가 이 파일에 두 벌 있다**(이 자리와 아래쪽). bash 는 **아래가**
#    **이기므로** 앞 벌은 죽은 코드다 — 77·81-build.sh 에도 그랬고 그대로 내려왔다.
#    🔴 **둘 다 같은 값으로 고쳤다.** 한쪽만 고치면 「고쳤는데 안 바뀐다」가 된다.
#    🔵 **일부러 두 벌을 남겼다** — 한 벌로 줄이면 diff 가 커져 「복사하고 값만
#       고쳤다」를 눈으로 검수하기 어려워진다(2026-11-19 결정).
REPOS_WANT=8
# 🔵 DB 는 dss-pg-app(5442) · dss-pg-auth(5444)가 개발 PC 에 떠 있다. 🔴 **끄지
#    않는다** — 이 파일은 DB 에 한 번도 안 붙는다(개발 PC 에서는 운영 DB 를 못 본다).
DB_PORTS='5442 5444'
# 🔴 7-ㄴ 의 관문이 보는 수 — 저장소 8 + DB 2 = **10**. 81번은 3 이었다(집이 하나).
PORTS_WANT=10

# ── 🔴 굽는 **열다섯** (앱 8 + 도구 7) ────────────────────────────────
#   열쇠|저장소폴더|새 태그|타깃(-=기본 runner)|지난판 tar 이름|지난판 tar 바이트|엄함
#   🔴 지난판 바이트의 출처는 아래에 적어 두었다.
#   🔵 엄함: strict = 25% 넘으면 ✗ · loose = 25% ⚠️ · 60% 넘으면 ✗ · none = 건너뛴다
#   🔴 **strict 는 다섯 집뿐이다** — A/S·포털·휴가·개선요청·재고는 지난 판이
#      최근(2026-11-26 ~ 12-04)이고 [실측] package-lock.json 이 **한 줄도 안
#      바뀌었다**(5-ㄷ 가 값으로 잰다).
#   🔴🔴 **게시판·계측기·승인함은 loose 다** — 지난 판 바이트가 **31번(2026-10-22)과
#      62번(2026-11-13)** 것이다. 그 사이 베이스 이미지(node 알파인·슬림)가 바뀌었을
#      수 있어 25% 를 넘어도 **⚠️ 로만** 세고 60% 를 넘으면 ✗ 다.
#   🔴🔴 **게시판 도구만 none 이다** — dss-board-tools-1.tar 의 바이트가 **이 저장소
#      어디에도 안 적혀 있다**[실측 2026-12-07 · README·nas/setup 전수 grep].
#      25~29번은 TARS 표가 없던 옛 꼴이다. 🔴 **0 을 적지 마라** — 「차이 무한%」로
#      **가짜 ✗** 가 난다. 🔵 이번에 구운 바이트를 README 에 적어 두면 다음 판이 올린다.
IMAGES='
as|RF_Service_System|dss-as:7.2|-|dss-as-7.1.tar|137224704|strict
astools|RF_Service_System|dss-as-tools:39|tools|dss-as-tools-38.tar|227405312|strict
inventory|dss-inventory|dss-inventory:1.0|-|dss-inventory-0.9.tar|95483904|strict
inventorytools|dss-inventory|dss-inventory-tools:7|tools|dss-inventory-tools-6.tar|213390848|strict
leave|dss-leave|dss-leave:0.8|-|dss-leave-0.7.tar|75230720|strict
leavetools|dss-leave|dss-leave-tools:5|tools|dss-leave-tools-4.tar|190319104|strict
board|dss-board|dss-board:0.4|-|dss-board-0.3.tar|96269312|loose
boardtools|dss-board|dss-board-tools:2|tools|dss-board-tools-1.tar|0|none
improvements|dss-improvements|dss-improvements:0.7|-|dss-improvements-0.6.tar|94994432|strict
improvementstools|dss-improvements|dss-improvements-tools:4|tools|dss-improvements-tools-3.tar|212199936|strict
meters|njlee|dss-meters:1.6|-|dss-meters-1.5.tar|114123776|loose
meterstools|njlee|dss-meters-tools:3|tools|dss-meters-tools-2.tar|221722112|loose
approvals|dss-approvals|dss-approvals:0.3|-|dss-approvals-0.2.tar|94961152|loose
auth|dss-auth|dss-auth:2.5|-|dss-auth-2.4.tar|113710592|strict
authtools|dss-auth|dss-auth-tools:8|tools|dss-auth-tools-7.tar|212413952|strict
'
HOWMANY=15
# 🔴 **승인함에는 도구 줄이 없다** — Dockerfile 에 tools 스테이지가 **없다**
#    [실측 2026-12-07]. 🔴 「빠뜨린 것」이 아니다 — 5-ㄱ 이 「없다」를 값으로 잰다.
# 🔴 **태그 번호를 지어내지 않았다.** 읽은 자리:
#    dss-as:7.1 · dss-as-tools:38                 → 81-deploy.sh (SITES·TOOLS)
#    지난판 바이트 137224704 · 227405312           → 81-deploy.sh:559-560 (TARS)
#    dss-auth:2.4 · tools:7 · 113710592 · 212413952 → 76-deploy.sh (SITES·TOOLS·TARS)
#    dss-leave:0.7 · 75230720                      → 77-deploy.sh (SITES·TARS)
#    dss-leave-tools:4 · 190319104                 → 76-deploy.sh
#    dss-improvements:0.6 · tools:3 · 94994432 · 212199936 → 76-deploy.sh
#    dss-board:0.3 · 96269312                      → 31-deploy.sh:240
#    dss-board-tools:1                             → 25-deploy.sh:139 (🔴 바이트 없음)
#    dss-inventory:0.9 · tools:6 · 95483904 · 213390848 → 73-deploy.sh
#    dss-meters:1.5 · tools:2 · 114123776 · 221722112   → 62-deploy.sh
#    dss-approvals:0.2 · 94961152                  → 62-deploy.sh
#    🔵 [실측 2026-12-07] nas/setup 의 **82번을 뺀 글롭**([0-9][0-9]-*.sh)을 훑어
#       위 값이 **가장 큰 태그**임을 값으로 확인했다.
#       🔴 **자기 자신을 세면 늘 「이미 최신」이 된다.**

# ── 🔵🔵 마이그레이션 — **여덟 집 전부 0건이다** ─────────────────────
#   🔴 **A/S 는 .sql 이 볼륨에서 돈다** — 아래 수는 **저장소**의 장 수이고,
#      운영의 그 수는 82-deploy.sh 가 DB 와 볼륨에서 따로 잰다.
AS_SQL_WANT=136
AS_SQL_WAS=136
#   🔵 이번 범위의 drizzle/ 변경은 **여덟 집 다 0줄**이다[실측 2026-12-07].
AS_DRIZZLE_DIFF_WANT=0
#   🔵 **이번 판이 올리는 번호가 없다.** 「생기면 안 되는 것」은 **0136** 이다.
#      🔵 번호를 **글자로** 적어 글자로 맞댄다 — $(( )) 는 0 으로 시작하는 수를
#         8진수로 읽는다.
AS_NEW_MIGS=''
AS_NEW_MIGS_WANT=0
AS_NEXT_MIG=0136
#   🔴 **「없다」만 재면 번호가 빗나가도 통과한다** — 반대쪽 「있는가」를 같은 줄에서
#      함께 센다(70번이 AS_NEXT_MIG 가 한 칸 빗나가 **두 판 연속 아무것도 안 막은**
#      것을 잡아낸 뒤로 생긴 규율이다).
AS_LAST_MIG=0135
#   🔵 **잴 새 .sql 이 0장이라 이 둘은 합이 0 이어야 한다** — 고리가 0바퀴 돈다.
AS_ADDVALUE_WANT=0
AS_ADDCOL_WANT=0
#   🔵 **일흔셋째가 만든 표** — 뒷걸음으로 본다(82-deploy.sh 가 DB 에서 같은 것을 센다).
AS_ENUM_NAME=domestic_order_quotes
AS_ENUM_VALUE=domestic_order_quotes
AS_ENUM_BEFORE=domestic_orders

# ══ 🔴🔴 집마다 **저장소 drizzle/ 이 몇 장인가** (76-build.sh 에서 되살렸다) ══
#   열쇠|저장소 .sql 수|마지막 번호|생기면 안 되는 다음 번호|도는 자리
#   🔴🔴 **도는 자리가 집마다 다르다 — 세 가지다:**
#      · volume  A/S 만. 이미지 안은 **0장**이고 /volume1/dss/as-migrations 가 붙는다
#      · image   포털·휴가·개선요청·게시판·재고. .sql 이 **도구 이미지 안에** 구워져 간다
#      · none    🔴 **계측기.** 그 집 Dockerfile 의 tools 스테이지는 drizzle/ 을
#                **안 담는다**[실측 2026-12-07] — 이미지 안이 **0장**인 것이 정상이다
#   🔴 한 잣대로 뭉뚱그리면 **셋 중 둘이 반드시 가짜 ✗** 가 된다(62-build.sh 의 경고).
#   🔵 **승인함은 이 표에 없다** — drizzle/ 폴더 자체가 없는 집이다(4-ㄹ 이 값으로 잰다).
#   🔴 번호는 **글자로** 적어 글자로 맞댄다.
MIGS='
as|136|0135|0136|volume
inventory|28|0027|0028|image
leave|5|0004|0005|image
board|1|0000|0001|image
improvements|4|0003|0004|image
meters|3|0002|0003|none
auth|11|0010|0011|image
'
MIGS_WANT=7
MIG_DIFF_WANT=0
# 🔵 **운영이 지금 들고 있어야 하는 수** — 개발 PC 에서는 못 잰다. 82-deploy.sh 가
#    DB 에 물어 확인하고, **바뀌었으면 거기서 멈춘다.** 여기서는 찍어 두기만 한다.
PROD_MIGS_NOTE='A/S 136 · 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 계측기 3 · 포털 11 — **일곱 집 다 그대로**(승인함은 DB 가 없다)'

# ══ 🔴 마이그레이션 안전 잣대 — 62·66·71·75·76·81번에서 글자 그대로 가져왔다 ══
#   🔴 **잣대가 죽어 있으면 「지우는 문장 0줄」이 아무것도 안 재는 ✓ 가 된다.**
#      그래서 4-ㄱ 이 표본 **여덟**으로 **잣대부터** 잰다.
#   🔴🔴 **이번 판은 잴 .sql 이 0장이다. 그래도 표본 여덟을 하나도 안 뺐다** —
#      여기서 재는 것은 **잣대 자신**이지 이번 범위가 아니다.
DESTRUCTIVE_RE='DROP[[:space:]]+(TABLE|COLUMN|SCHEMA)|TRUNCATE|DELETE[[:space:]]+FROM'
SQL_COMMENT_RE='^[[:space:]]*--'
MIG_DROP_WANT=0
# 🔵 **창 안 여덟** — 묶음을 안 보내는 판이지만 **창 안 검사는 그대로 둔다**(뒷걸음).
#    .sql 과 스냅샷이 짝으로 있는가를 본다. [실측 2026-12-07] 여덟 다 1·1 이다.
AS_KEEP_MIGS='0128 0129 0130 0131 0132 0133 0134 0135'
AS_KEEP_MIGS_WANT=8
# ══ 🔵 **지금 incoming 에 있는 묶음의 지문** — 이번 판은 안 건드린다 ══
#   🔵 [실측 2026-12-03 · 일흔셋째 --count] NAS 의 setup/incoming 에 **136장**짜리가
#      그대로 있다. 🔵 **그대로 두는 것이 맞다** — 이미 적용된 그것이다.
#   🔴 **이번 판은 묶음을 안 만들고 안 보낸다.** 4-ㅁ 은 **지문으로 확인만** 한다.
OLD_MIGTAR_SIZE=2740442
OLD_MIGTAR_MD5=8dcfdd033a64129716b0f783cb5bad59

# ══ 🔵🔵 서브모듈 — **한 집도 안 움직인다** (81번과 판정이 뒤집힌다) ══
#   [실측 2026-12-07 · git submodule status 와 git ls-tree 로 기준판·지금을 둘 다 쟀다]
#   · 여덟 집의 vendor/dss-ui 가 **1210d112 그대로**
#   · A/S 의 vendor/dss-core 가 **dadb200b 그대로** (🔵 dss-core 는 A/S·PO 만 쓴다)
#   🔴 **81번 머리말의 「dss-core 가 움직인다」는 77판에서 따라온 낡은 글이었다** —
#      실측으로는 81번도 안 움직였다. 이 판에서 글과 기대값을 함께 고쳤다.
AS_CORE_PIN=dadb200bb5394a8285578e43fab1f5b2f105f77a
# 🔴 **옛 핀**(일흔셋째 직전). 🔵 이 판에서는 「지금 핀이 이 값이면 되감긴 것」이다.
AS_CORE_PREV_PIN=a464752e8b3c995bc2cbd04a7a8b004d74b1f48b
UI_PIN=1210d112f3d7d142942fa1811262dadaed293425
# 🔵 작업본이 **핀 위에** 서 있어야 한다 — 핀보다 앞서 있으면 안 올라간 커밋을 굽는다.
AS_CORE_COMMITS_WANT=0
# 🔵 **옛 핀 → 지금 핀 사이의 커밋·파일 수.** 일흔셋째가 옮긴 폭 그대로다 —
#    🔴 이 판에서는 「그만큼 떨어져 있는가」를 **뒷걸음**으로 본다(안 움직였다는 증거).
AS_CORE_MOVED_COMMITS=1
AS_CORE_MOVED_FILES=2
# 🔴 **핀만 보면 빈 서브모듈도 통과한다** — 쉰여덟째가 올린 것이 거기 있는지 함께 본다.
AS_CORE_KEEP_FILE=src/schema/portal-approval-delegations.ts
AS_CORE_KEEP_TABLE=portal_approval_delegations
AS_CORE_KEEP_EXPORT=portal-approval-delegations
# 🔴 **예순일곱째가 그 안에 더한 것 — 파일 셋에 칸 넷**(3-ㄹ).
#   파일|DB 칸 이름|속성 이름
#   🔴 넷을 **다** 본다. 하나만 보면 「세 갈래 중 하나만 담긴 공용 스키마」를 못 가른다.
#   🔵 이 판에서 이 표의 뜻은 「**아직 있다**」다 — 🔴 **지우지 않았다.**
AS_CORE_NEW='
src/schema/domestic-order-due-dates.ts|confirmed_at|confirmedAt
src/schema/domestic-order-due-dates.ts|confirmed_by|confirmedBy
src/schema/procedure-template-nodes.ts|share_doc_relative_path|shareDocRelativePath
src/schema/repair-case-flowchart-nodes.ts|share_doc_relative_path|shareDocRelativePath
'
AS_CORE_NEW_WANT=4
# 🔵 **일흔셋째가 공용 스키마에 더한 것** (3-ㅁ)
#   파일|글자|옛 핀의 줄 수|지금 줄 수
#   🔴 **이번 판은 서브모듈이 한 장도 안 움직인다** — 이 절의 뜻은 **뒷걸음**이다:
#      일흔셋째가 더한 그 파일이 **아직 있는가**. 옛 핀(a464752)에는 **0줄**이고
#      지금 핀에는 **4줄**이라 「되감겼는가」가 값으로 갈린다.
#   🔴 **절을 지우지 않았다** — 서브모듈이 다시 움직이는 날 기대값만 되돌리면 된다.
AS_CORE_THIS='
src/schema/domestic-order-quotes.ts|domestic_order_quotes|0|4
'
AS_CORE_THIS_WANT=1
# 🔵 **dss-ui 안이 비지 않았는가** — 핀만 보면 **빈 서브모듈도 통과한다.**
#    메뉴바와 알림 종이 그 안에서 온다 — 비면 앱이 Module not found 로 안 구워진다.
UI_KEEP_FILE=src/index.ts
UI_KEEP_A=notification-bell
UI_KEEP_B=service-menu
UI_MIN_FILES=4
#   열쇠|서브모듈이 있나(yes|no)
#   🔵 여덟 집 다 vendor/dss-ui 가 있다. 🔴 A/S 만 dss-core 가 **하나 더** 있고
#      그것은 3-ㄱ·3-ㄷ·3-ㄹ·3-ㅁ 이 따로 본다.
SUBS='
as|yes
inventory|yes
leave|yes
board|yes
improvements|yes
meters|yes
approvals|yes
auth|yes
'
SUBS_WANT=8
SUBS_YES_WANT=8

# ══ 🔴 바뀐 파일 수 — [실측 2026-12-07] ═══════════════════════════════
#   열쇠|전체|src/|scripts/|drizzle/|vendor+.gitmodules|새 파일|지운 파일|괄호|대괄호|시험
#   🔴🔴 **이 표가 「이번 범위」를 말하는 자리 둘 중 하나다**(다른 하나는 REPOS 의
#      커밋 수). 범위가 늘면 **여기만** 고치면 된다 — 아래 절들은 전부 이 표를 본다.
#   🔵 **지운 파일 칸만 ✗ 를 낸다** — 나머지는 ⚠️ 다(사람이 하나 더 밀 수 있다).
#   🔵 **지움이 여덟 집 다 0 이다.**
#   🔴 **휴가의 「시험 0」이 맞다** — 그 집 시험은 **scripts/test-*.ts** 라
#      *.test.ts 꼴이 아니다. 그 집 등록은 5-ㅇ 이 **따로** 잰다.
#   🔵 **게시판·재고·승인함의 시험은 tests/ 아래**라 src/ 칸에 안 들어간다.
#   🔵 **괄호는 열둘**(집집마다 (app)·(internal) 레이아웃) · **대괄호는 하나**
#      (휴가의 [id]/change). 🔴 **그 셈을 빼지 않았다** — 67번이 0 이었는데 안 빼서
#      68번의 [id] 를 잡았다.
CHANGED='
as|14|13|1|0|0|5|0|1|0|5
inventory|5|4|0|0|0|3|0|1|0|1
leave|24|16|5|0|0|9|0|5|1|0
board|7|4|0|0|0|5|0|1|0|1
improvements|9|8|1|0|0|3|0|2|0|3
meters|5|5|0|0|0|3|0|1|0|2
approvals|5|4|0|0|0|3|0|1|0|1
auth|9|8|0|0|0|3|0|0|0|1
'
CHANGED_WANT=8

# ══ 🔴 npm 명령 수 — [실측 2026-12-07] ════════════════════════════════
#   열쇠|기준|지금
#   🔴 「안 걸린다」도 **값으로 잰다.** 바뀌었는데 안 적어 두면 다음 판이 그 거짓을
#      근거로 「안 구워도 된다」를 꺼낸다(41번이 Missing script 로 데였다).
#   🔴🔴 **두 집이 는다** — 휴가 **33 → 35**(test:kr-holidays · test:proxy-rules) ·
#      게시판 **10 → 11**(test). 🔴 그 둘은 **ㄱ 잣대가 걸리는 집**이다.
#   🔵 승인함도 여기 있다 — **도구 이미지가 없어도** package.json 은 있다.
NPMCOUNT='
as|39|39
inventory|17|17
leave|33|35
board|10|11
improvements|11|11
meters|20|20
approvals|6|6
auth|26|26
'
NPMCOUNT_WANT=8

# ══ 🔴 **도구를 굽는 까닭** — 값으로 가린다 ═══════════════════════════
#   ㄴ) tools 스테이지가 담는 것 중 바뀐 파일 수.
#
#   🔴🔴 **정규식을 | 로 나누는 표에 넣지 않는다 — 정규식 안에 | 가 들어 있다.**
#      [실측 2026-11-25 · 73번의 첫 --go] 처음에는 「열쇠|정규식|기대 수」 로 적었는데,
#      IFS='|' read 가 **정규식을 토막 내어** RE 가 「^(src/」 가 됐다. 그래서
#        grep: Unmatched ( or \(
#      로 grep 이 죽고 수가 **?** 가 되어 **⚠️ 둘**이 났다.
#      🔵 **정규식은 스칼라로 두고** 표에는 **열쇠와 기대 수만** 둔다.
#   🔴🔴 **집마다 담는 것이 다르다. 베끼지 마라**[실측 2026-12-07 · Dockerfile 전수]:
#      · A/S       src · scripts · vendor · 설정 셋      (🔴 **drizzle 을 안 담는다**)
#      · 포털      src · scripts · drizzle · 설정 셋     (🔴 vendor 를 안 담는다)
#      · 휴가      src · scripts · vendor · drizzle · 설정 셋
#      · 게시판    src · scripts · vendor · drizzle · 설정 셋
#      · 재고      src · scripts · drizzle · 설정 셋     (🔴 vendor 를 안 담는다)
#      · 개선요청  src · drizzle · 설정 셋               (🔴 **scripts 도 vendor 도 안 담는다**)
#      · 계측기    src · scripts · 설정 둘               (🔴 **drizzle 도 vendor 도 안 담는다**)
#      · 승인함    🔵 도구가 **없다** — 여기 수는 **앱 이미지가 담는 것**이다
AS_PAYLOAD_RE='^(src/|scripts/|vendor/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
AUTH_PAYLOAD_RE='^(src/|scripts/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
LEAVE_PAYLOAD_RE='^(src/|scripts/|vendor/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
BOARD_PAYLOAD_RE='^(src/|scripts/|vendor/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
INV_PAYLOAD_RE='^(src/|scripts/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
IMP_PAYLOAD_RE='^(src/|drizzle/|package\.json|tsconfig\.json|drizzle\.config\.ts)'
METERS_PAYLOAD_RE='^(src/|scripts/|package\.json|tsconfig\.json)'
APPROVALS_PAYLOAD_RE='^(src/|package\.json|tsconfig\.json)'
payload_re() { # 1 집 열쇠
  case "$1" in
    as)           printf '%s' "$AS_PAYLOAD_RE" ;;
    auth)         printf '%s' "$AUTH_PAYLOAD_RE" ;;
    leave)        printf '%s' "$LEAVE_PAYLOAD_RE" ;;
    board)        printf '%s' "$BOARD_PAYLOAD_RE" ;;
    inventory)    printf '%s' "$INV_PAYLOAD_RE" ;;
    improvements) printf '%s' "$IMP_PAYLOAD_RE" ;;
    meters)       printf '%s' "$METERS_PAYLOAD_RE" ;;
    approvals)    printf '%s' "$APPROVALS_PAYLOAD_RE" ;;
  esac
}
# 🔵 담기지 **않는** 것도 적어 둔다 — 「빠지는 것」을 결함으로 읽지 않게:
#    휴가 docs/ **2장**(HTML) · 개선요청 scripts/test-lists/unit.txt **1장**
#    (그 집은 scripts 를 안 담는다) · 게시판 tests/ **2장** · 재고 tests/ **1장** ·
#    승인함 tests/ **1장**.
TOOLS_PAYLOAD='
as|14
inventory|4
leave|22
board|5
improvements|8
meters|5
approvals|4
auth|9
'
TOOLS_PAYLOAD_WANT=8
# 🔴 **잣대가 살아 있는가를 표본으로 먼저 잰다** — 이것이 있었으면 73번의 그 결함이
#    첫 --check 에서 잡혔다. 담기는 줄 하나와 안 담기는 줄 하나를 함께 묻는다.
PAYLOAD_PROBE_HIT='src/lib/x.ts'
PAYLOAD_PROBE_MISS='docs/x.md'
#   ㄷ) 🔴 **도구의 import 닫힘** — scripts/ 가 그 모듈을 import 로 부르는 자리.
#      파일|그 파일이 import 하는 모듈
#   🔵 **이번 판에도 이 잣대가 안 걸린다** — 과녁(domestic-order-list.ts)이 이번
#      범위에 **0줄**이다. 🔴 그래도 절을 빼지 않고 **잣대가 살아 있는지**를 잰다:
#      그 둘이 아직 그 모듈을 부르는가(2장 · 각 1줄) · 과녁이 바뀐 목록에 몇 줄인가(0).
#      빼면 다음 판이 「ㄷ 는 원래 없는 절」로 읽는다.
TOOL_IMPORTERS='
scripts/lib/delivered-date-sync-survey.ts|../../src/lib/domain/domestic-order-list
scripts/lib/requested-due-date-sync-survey.ts|../../src/lib/domain/domestic-order-list
'
TOOL_IMPORTERS_WANT=2
TOOL_IMPORT_TARGET=src/lib/domain/domestic-order-list.ts
TOOL_IMPORT_TARGET_WANT=0

# ══ 🔴 Dockerfile 이 담는 길 — **서른 줄** ════════════════════════════
#   열쇠|정규식|있어야 하나(yes/no)|사람이 읽을 말
#   🔴🔴 **집마다 정반대인 줄이 넷이다**(drizzle · vendor · scripts · tools 스테이지).
#      **한 줄로 베끼면 둘 중 하나가 반드시 가짜 ✗** 가 된다(62-build.sh:34-35 의 경고).
#   🔴 [실측 2026-12-07] 서른 줄을 전부 grep 으로 값으로 확인했다.
COPYRULES='
as|^COPY .*scripts \./scripts|yes|A/S 도구가 scripts/ 를 담는다 (바뀐 시험 목록 1장이 여기다)
as|^COPY .*src \./src|yes|🔴 A/S 도구가 src/ 를 담는다 — 바뀐 13장이 전부 여기다
as|^COPY .*vendor \./vendor|yes|🔴 A/S 도구가 vendor/ 를 담는다 (dss-core · dss-ui 둘 다)
as|^COPY .*drizzle \./drizzle|no|🔴 A/S 도구는 drizzle/ 을 **안 담는다** — 볼륨이 정본이다
auth|^COPY .*src \./src|yes|포털 도구가 src/ 를 담는다 — 바뀐 8장이 전부 여기다
auth|^COPY .*scripts \./scripts|yes|포털 도구가 scripts/ 를 담는다 (비상구와 check:notify 가 거기 있다)
auth|^COPY .*drizzle \./drizzle|yes|🔴 포털 도구는 drizzle/ 을 **담는다** — A/S 와 **정반대**다
auth|^COPY .*vendor \./vendor|no|🔴 포털 도구는 vendor/ 를 **안 담는다** — 휴가와 **정반대**다
leave|^COPY .*src \./src|yes|휴가 도구가 src/ 를 담는다 — 바뀐 16장이 여기다
leave|^COPY .*scripts \./scripts|yes|휴가 도구가 scripts/ 를 담는다 (시험 5장이 거기다)
leave|^COPY .*vendor \./vendor|yes|🔴 휴가 도구는 vendor/ 를 **담는다** — 포털·재고와 **정반대**다
leave|^COPY .*drizzle \./drizzle|yes|🔴 휴가 도구는 drizzle/ 을 **담는다**(5장)
board|^COPY .*src \./src|yes|게시판 도구가 src/ 를 담는다 — 바뀐 4장이 여기다
board|^COPY .*scripts \./scripts|yes|게시판 도구가 scripts/ 를 담는다 (cleanup:orphans 가 거기 있다)
board|^COPY .*vendor \./vendor|yes|🔴 게시판 도구는 vendor/ 를 **담는다**
board|^COPY .*drizzle \./drizzle|yes|🔴 게시판 도구는 drizzle/ 을 **담는다**(1장)
inventory|^COPY .*src \./src|yes|재고 도구가 src/ 를 담는다 — 바뀐 4장이 여기다
inventory|^COPY .*scripts \./scripts|yes|재고 도구가 scripts/ 를 담는다
inventory|^COPY .*drizzle \./drizzle|yes|🔴 재고 도구는 drizzle/ 을 **담는다**(28장 · A/S 와 정반대)
inventory|^COPY .*vendor \./vendor|no|🔴 재고 도구는 vendor/ 를 **안 담는다**
improvements|^COPY .*src \./src|yes|개선요청 도구가 src/ 를 담는다 — 바뀐 8장이 여기다
improvements|^COPY .*drizzle \./drizzle|yes|🔴 개선요청 도구는 drizzle/ 을 **담는다**(4장)
improvements|^COPY .*scripts \./scripts|no|🔴 개선요청 도구는 scripts/ 를 **안 담는다** — 나머지 여섯과 다르다
improvements|^COPY .*vendor \./vendor|no|🔴 개선요청 도구는 vendor/ 를 **안 담는다**
meters|^COPY .*src \./src|yes|계측기 도구가 src/ 를 담는다 — 바뀐 5장이 전부 여기다
meters|^COPY .*scripts \./scripts|yes|계측기 도구가 scripts/ 를 담는다 (매일 09:00 send-notify 가 거기 있다)
meters|^COPY .*drizzle \./drizzle|no|🔴 계측기 도구는 drizzle/ 을 **안 담는다** — 그 집은 db:migrate 를 운영에서 안 부른다
meters|^COPY .*vendor \./vendor|no|🔴 계측기 도구는 vendor/ 를 **안 담는다**
approvals|^FROM .* AS tools|no|🔴🔴 **승인함에는 도구 스테이지가 없다** — 부를 npm 명령이 여섯뿐이고 DB 도 없다
approvals|^COPY .*public \./public|no|🔴🔴 **승인함 runner 는 public/ 을 안 담는다** — 그 집은 public/ 폴더가 아예 없다
'
COPYRULES_WANT=30

# ══ 🔴 앱 번들에서 쓸 표식 — **기능 열넷은 ASCII · 하나와 뒷걸음은 한글** ══
#   열쇠|갈래(feature|keep|side)|글자|사람이 읽을 말
#   🔴 **공백이 든 표식과 한글이 있다.** 그래서 이 표는 tr -d ' ' 로 읽지 않고
#      **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴 **표식에 | 가 든 것은 하나도 없다**[값으로 확인].
#
#   🔴🔴 **기능 표식을 「코드 줄」에서 따오지 않았다** — minify 가 지역 이름을 갈아
#      치우고, 웹팩이 production 에서 **export 이름까지 줄인다**(mangleExports).
#      71번이 그 함정에 데었다: part.drawingNo, part.note 가 소스에는 1줄인데
#      **번들에서는 0/0** 이었다.
#   🔵 **이번 기능 표식은 전부 「문자열 리터럴」**이다 — 머리말 이름 · 쿠키 이름 ·
#      🔴 그리고 휴가의 **[제헌절]**(공휴일 표의 name·label 값).
#      minify 는 문자열 **내용**을 안 바꾼다.
#   🔵 **81번과 정확히 뒤집혔다** — 거기는 기능이 전부 한글이고 ASCII 가 대조였다.
#      이번엔 **기능 열넷이 ASCII** 이고 한글은 **[제헌절] 하나와 뒷걸음**이다.
#      🔴 그래서 1-ㄷ 이 ✗ 여도 **ASCII 기능 열넷은 안 죽는다** — 대신 [제헌절] 과 한글 뒷걸음이
#      한꺼번에 0** 이 된다. 그때는 **이미지가 아니라 검사가 깨진 것**이다.
#
#   🔴🔴 **아래 수는 전부 「소스에서 센 값」이다 — 번들 수가 아니다.**
#      이 파일은 **한 번도 굽지 않았다 — 재기만 했다.** 🔴 --go 가 번들 수를
#      **처음** 찍는다. 그때 기능 표식이 0 으로 나오면 **되돌리기 전에 --verify 로
#      다시 재고 이 주석부터 보라.**
#
#   🔴 feature = 기준 0 → 지금 1 이상이어야 한다(안 그러면 아무것도 안 가른다)
#      keep    = 기준에도 지금에도 1 이상이어야 한다(뒷걸음을 재는 자리)
#      side    = 🔵 **판정에 안 쓴다.** 값만 찍는다.
APPMARKS='
as|feature|x-rf-service-return-to|🔵 **ASCII** · proxy 가 지금 주소를 싣는 **요청 머리말 이름** (기준 0 → 지금 1파일)
as|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
as|keep|담을 것 없음|🔴 **한글** · 일흔일곱째의 기능 표식이 **뒷걸음으로 내려왔다** — 기준 3 → 지금 3파일
as|keep|전부 담음|🔴 **한글** · 같은 판의 덧말 — 기준 2 → 지금 2파일
as|keep|이 장비의 과거 이력|🔴 **한글** · 같은 판의 과거 이력 상자 제목 — 기준 5 → 지금 5파일
as|keep|처음 들어오는 장비입니다|🔴 **한글** · 같은 판의 「이력이 없을 때」 말 — 기준 3 → 지금 3파일
as|keep|domestic_order_quotes|🔵 **ASCII** · 일흔셋째가 만든 표 이름
as|keep|quoteLinks|🔵 **ASCII** · 일흔셋째의 객체 칸 이름
as|keep|견적서 추가|🔴 **한글** · 일흔셋째의 단추 글자
as|keep|추가 견적 발행일|🔴 **한글** · 일흔셋째의 날짜 칸 이름
as|keep|상기 조치 후 통전검사를 실시하여|🔴 **한글** · 일흔다섯째의 멘트 — 기준 2 → 지금 2파일
as|keep|VPP보호기능이 정상적으로 기능하는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 멘트 마지막 줄 — 기준 1 → 지금 1파일
as|keep|OH로써 이하의 작업을 권장드립니다.|🔴 **한글** · 같은 판의 검사보고서 「조치」 가운데 줄
as|keep|1. 인수 시의 외관과 내부 확인 후 이상이 없는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 「확인내용」 첫 항목
as|keep|이 절차는 끝났습니다|🔴 **한글** · 일흔여섯째의 글자 — 기준 2 → 지금 2파일
as|keep|가지 않은 가지라 그대로 둡니다|🔴 **한글** · 같은 판의 그 말 뒷부분
as|keep|이 건의 내자 견적서에 적은 부품|🔴 **한글** · 같은 판의 물려받기 구역 제목
as|keep|이 건의 내자 견적서 번호에 -1 을 붙인 번호입니다|🔴 **한글** · 같은 판의 발행번호 곁말
as|keep|폴더 이름 (선택)|🔴 **한글** · 일흔한째의 기능 표식이 내려왔다 — 기준 8 → 지금 8파일
as|keep|확장자는 원본과 같게 유지됩니다|🔴 **한글** · 일흔한째가 올린 안내
as|keep|반환 요청|🔴 **한글** · 예순아홉째의 글자 — 기준 8 → 지금 8파일
as|keep|return-candidates|🔵 **ASCII** · 예순아홉째가 올린 통로 주소
as|keep|NO_WAITING_REPAIR_STEP|예순여덟째가 올린 문자열 리터럴
as|keep|shareDocRelativePath|예순일곱째가 올린 칸 이름 (71번 실측 번들 23)
as|keep|도번 / 비고|🔴 **한글**. 예순여섯째가 올린 placeholder 꼬리
as|keep|hasLiveApproval|예순네째가 올린 프롭 이름
as|keep|domesticOrders.completedEdit|예순세째가 올린 권한 열쇠
as|keep|faultTags|예순두째가 올린 칸 이름
as|keep|portal_approval_delegations|쉰여덟째가 올린 글자
as|keep|domesticOrders.view|쉰여섯째가 올린 권한 열쇠
as|side|isScreenRequest|🔵 곁들이 — 이번 판의 **함수 이름**. 🔴 minify 가 줄일 수 있어 판정에 안 쓴다
as|side|UNAUTHENTICATED|🔵 곁들이 — 401 의 code 값. 🔴 **옛 판에도 36파일에 있다** — 아무것도 안 가린다
inventory|feature|x-inventory-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
inventory|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
inventory|keep|portal_approval_delegations|쉰여덟째가 올린 표 이름 — 기준 14 → 지금 14파일
inventory|keep|stock_issue_approval_steps|그 앞 판이 올린 표 이름 — 기준 10 → 지금 10파일
inventory|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
leave|feature|x-leave-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
leave|feature|제헌절|🔴 **한글** · 공휴일 표의 **값 리터럴**(name·label · src/lib/kr-holidays.ts:91·148) — 기준 0 → 지금 2파일 · 🔵 구운 번들에 **1개** 실측
leave|keep|web_portal_approval_delegations|쉰여덟째가 올린 표 이름 — 기준 5 → 지금 5파일
leave|keep|web_approval_steps|쉰여덟째가 올린 표 이름 — 기준 4 → 지금 4파일
leave|keep|"unreachable"|🔵 **ASCII** · 일흔두째가 올린 상태 글자 — 기준 2 → 지금 2파일
leave|keep|DSS 휴가/외근 관리|🔴 **한글** · 일흔두째가 바꾼 이름 — 기준 4 → 지금 4파일
leave|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
board|feature|x-board-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
board|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
board|keep|첨부파일|🔴 **한글** · 게시판 화면의 글자 — 기준 12 → 지금 12파일
board|keep|작성자|🔴 **한글** · 글 목록의 칸 제목이자 찾기 placeholder — 기준 6 → 지금 6파일 · 🔵 구운 번들에 **4개** 실측
board|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
improvements|feature|x-improvements-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
improvements|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
improvements|keep|improvement_requests|🔵 **ASCII** · pgTable 의 표 이름 — 기준 6 → 지금 6파일
improvements|keep|dss-rf-trouble|🔵 **ASCII** · 서비스 목록의 열쇠 리터럴 — 기준 2 → 지금 2파일
improvements|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
meters|feature|x-meters-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
meters|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 2)
meters|keep|web_notifications|🔵 **ASCII** · 쉰여덟째가 보던 표 이름 — 기준 6 → 지금 6파일
meters|keep|calibration|🔵 **ASCII** · 그 집의 뼈대 낱말 — 기준 16 → 지금 16파일
meters|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
approvals|feature|x-approvals-return-to|🔵 **ASCII** · 그 집 proxy 의 요청 머리말 이름 (기준 0 → 지금 1파일)
approvals|feature|sec-fetch-mode|🔵 **ASCII** · 화면 요청과 fetch 를 가르는 머리말 이름 (기준 0 → 1)
approvals|keep|승인함|🔴 **한글** · 그 집 화면의 글자 — 기준 15 → 지금 15파일
approvals|keep|rf-service-system|🔵 **ASCII** · 쉰여덟째가 보던 서비스 열쇠 — 기준 2 → 지금 2파일
approvals|side|isScreenRequest|🔵 곁들이 — **함수 이름**(minify 가 줄일 수 있다)
auth|feature|dss_logout_reauth|🔵 **ASCII** · 로그아웃 표시 **쿠키 이름** (기준 0 → 지금 3파일)
auth|keep|dss.delegations.write|쉰여덟째가 올린 권한 열쇠 — 기준 4 → 지금 4파일
auth|keep|approval_mail_kinds|결재 메일 갈래 — 기준 3 → 지금 3파일
auth|keep|notification_dismissals|종 지움 표 이름 — 기준 6 → 지금 6파일
auth|keep|휴가/외근 관리|🔴 **한글** · 일흔두째가 바꾼 이름 — 기준 18 → 지금 18파일
auth|side|prompt=login|🔵 곁들이 — 🔴 **기준판에도 2파일 있다**(그때는 주석이었다). 판정에 쓰지 마라
'
# 🔴 기능 15 + 뒷걸음 46 + 곁들이 9 = **70**
MARKS_WANT=70
#   🔴 갈래별로도 센다 — 표가 깨져 한 갈래가 통째로 빠지는 것을 막는다.
MARKS_FEATURE_WANT=15
MARKS_KEEP_WANT=46
MARKS_SIDE_WANT=9
# 🔴 **집마다 번들에서 판정에 쓰는 표식 수가 다르다** — 한 수로 뭉뚱그리면
#    여덟 중 일곱이 늘 ✗ 다. (기능 + 뒷걸음. 곁들이는 안 센다)
#    열쇠|그 집에서 판정에 쓰는 표식 수
#    🔵 81번은 여기가 스칼라 둘(AS_MARKS_JUDGE_WANT · LEAVE_MARKS_JUDGE_WANT)이었다 —
#       76-build.sh 의 **표 꼴**로 되살렸다.
#    🔴🔴 **82-deploy.sh 의 같은 표와 as 값이 다르다**(여기 30 · 거기 31) —
#       그 파일이 A/S 뒷걸음 표식을 **하나 더** 들고 있기 때문이다[2026-12-07 실측].
#       🔴 **한쪽 값을 다른 쪽에 베끼지 마라** — 베끼면 --preload 가 가짜 ✗ 를 낸다.
#       🔵 두 파일 다 **제 APPMARKS 로 세는 대조 절**을 갖고 있다(여기 5-ㅂ 앞 ·
#          거기 3-ㄱ-1). 그 절이 베끼기를 잡는다.
MARKS_JUDGE='
as|30
inventory|4
leave|6
board|4
improvements|4
meters|4
approvals|4
auth|5
'
MARKS_JUDGE_WANT=8

# ══ 🔴🔴 **한글 표식 — 이 판에는 열다섯이다** (70→71→72→73→81 에서 가져왔다) ══
#   🔴 **71번의 첫 --go 에서 ✗ 가 났던 자리다. 그 까닭을 그대로 적어 둔다.**
#      71번은 처음에 예순여섯째의 뒷걸음 표식으로 **part.drawingNo, part.note** 를
#      썼다. 「표식은 전부 ASCII」라는 규율을 지키려고 70번의 한글 대신 **같은
#      커밋의 ASCII 쪽**을 고른 것인데, 🔴 **쓰임이 다른 표식을 가져왔다** —
#      그 글자는 70-build.sh 의 **TOOLMARK_ASCII** 이고 **도구 이미지용**이다.
#      [실측 2026-11-25 · 구운 dss-as:6.2 안] server **0** · static **0**.
#   🔴🔴 **이 절이 이번 판에서는 판정에 직접 걸린다** — 기능 표식 열다섯 가운데
#      **[제헌절] 하나가 한글**이다(첫 --go 에서 ASCII 로 골랐던 [kr-holidays] 가
#      **모듈 경로라 번들에 안 남아** 바꾼 것이다). 🔴 이 절이 ✗ 면 그 0 을
#      **결함으로 읽지 마라.**
#      🔴 **뒷걸음 표식에도 한글이 많다**(A/S 의 지난 판 글자들 · 포털의
#      「휴가/외근 관리」 · 게시판의 「첨부파일」·「작성자」 · 승인함의 「승인함」).
#      그 0 을 결함으로 읽으면 멀쩡한 이미지를 되돌린다.
#   🔵 길은 1-ㄴ 과 **같다**: 보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다.
#      🔴 8진 이스케이프로 우회하지 않았다. 백슬래시 한 겹이 조용히 삼켜지는
#         함정이 이 PC 에 적혀 있어 **그 길이 더 위험**하다.
#   🔵 **81번의 여덟을 하나도 안 뺐고 일곱을 더해 열다섯이다** — 더한 일곱은
#      A/S 하나(이 장비의 과거 이력) · 휴가 **둘**(DSS 휴가/외근 관리 · 🔴 **제헌절**) ·
#      포털 하나 · 게시판 둘(첨부파일 · 🔴 **작성자**) · 승인함 하나.
#      🔴 **제헌절·작성자는 첫 --go 뒤에 더한 것**이다 — 그 둘이 이 판의 표식으로
#         들어왔으니 **경계 확인도 함께 받아야** 한다.
#      🔵 [실측 2026-11-26 · 개발 PC] 앞 여덟의 바이트 수:
#         [도번 / 비고] 15 · [재고 관리에서 찾기] 26 · [반환 요청] 13 ·
#         [부품 신청 거두기] 23 · [폴더 이름 (선택)] 22 ·
#         [폴더 이름에 경로 글자] 30 · [파일 이름에 경로 글자] 30 ·
#         [확장자는 원본과 같게 유지됩니다] 45.
#   🔵 [재고 관리에서 찾기] 는 **판정에 안 쓰는 짝**이다 — [도번 / 비고] 와 같은
#      placeholder 의 앞부분이라, 경계가 멀쩡한지 **두 글자로** 재면 「우연히 한 글자만
#      통과」를 가른다.
KO_MARKS='
도번 / 비고
재고 관리에서 찾기
반환 요청
부품 신청 거두기
폴더 이름 (선택)
폴더 이름에 경로 글자
파일 이름에 경로 글자
확장자는 원본과 같게 유지됩니다
이 장비의 과거 이력
DSS 휴가/외근 관리
휴가/외근 관리
첨부파일
작성자
제헌절
승인함
'
KO_MARKS_WANT=15

# ══ 🔴🔴 도구 이미지에서 쓸 표식 — **여덟 (일곱 집을 다 가린다)** ═════
#   열쇠|표식|그 표식이 있어야 하는 파일|기준 줄 수|지금 줄 수
#   🔴 도구 이미지에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탄다 —
#      번들에서 「없다」가 「코드가 없다」와 같은 말이 아니므로 여기서 한 번 더 가른다.
#   🔴 **여덟 다 기준판에도 있던 파일**이다[실측 2026-12-07 · git cat-file] — 새로
#      생긴 파일을 과녁으로 삼으면 「기준 0줄」이 **파일이 없어서 0** 인 것이라
#      아무것도 안 가른다(새 파일은 아래 TOOLMARK_PAIRS 가 [ -f ] 로 묻는다).
#   🔵 **일곱 중 여섯의 과녁이 괄호가 든 경로**다((app)·(internal)) — 이미지 안에서
#      목록을 넘기는 길이 끊기면 **그 여섯이 먼저** missing 으로 떨어진다. 글롭 잣대를
#      따로 둘 필요가 없을 만큼 과녁 자신이 잣대다.
#   🔴🔴 **승인함은 이 표에 없다** — 그 집은 **도구 이미지가 없다.** 그 집의 같은 일은
#      **앱 번들의 ASCII 기능 표식 둘**이 맡는다(APPMARKS). 🔴 「빠뜨린 것」이 아니다.
#   🔵 **포털만 둘이다** — 갈래가 하나뿐이라 **쿠키를 심는 쪽(start)과 그것을 읽어
#      prompt 를 붙이는 쪽(client)**을 둘 다 묻는다. 한쪽만 재면 「반쪽만 담긴 판」을
#      못 가른다.
TOOLMARKS='
astools|RETURN_TO_HEADER|src/app/(app)/layout.tsx|0|2
inventorytools|RETURN_TO_HEADER|src/app/(app)/layout.tsx|0|2
leavetools|RETURN_TO_HEADER|src/app/(internal)/layout.tsx|0|2
boardtools|RETURN_TO_HEADER|src/app/(internal)/layout.tsx|0|2
improvementstools|RETURN_TO_HEADER|src/app/(app)/layout.tsx|0|2
meterstools|RETURN_TO_HEADER|src/app/(internal)/layout.tsx|0|2
authtools|LOGOUT_REAUTH|src/app/api/kakao/start/route.ts|0|3
authtools|authorize-query|src/lib/kakao/client.ts|0|2
'
TOOLMARKS_WANT=8
# 🔴 도구 이미지 **하나가** 몇 개를 돌아야 하는가 — 고리가 한 바퀴만 돌면 잡힌다.
#    열쇠|그 이미지에서 돌 표식 수
#    🔵 81번은 여기가 스칼라(TOOLMARKS_PER_IMAGE_WANT)였다 — 76-build.sh 의 **표 꼴**로
#       되살렸다. 집마다 수가 다르면 한 수로는 못 센다.
TOOLMARKS_PER='
astools|1
inventorytools|1
leavetools|1
boardtools|1
improvementstools|1
meterstools|1
authtools|2
'
TOOLMARKS_PER_WANT=7
# 🔴 그 표식이 가리키는 **짝 파일** — 이번에 생긴 새 파일이다. 열쇠|파일
#    🔵 과녁(옛 파일)이 「새 글자가 들어왔는가」를, 짝이 「**새 파일이 담겼는가**」를 잰다.
#    🔴 새 파일이 빠지면 도구와 앱이 **import 에서 죽는다.**
#    🔵 **tests/ 와 docs/ 는 여기 안 넣는다** — 도구 이미지가 그 폴더를 **안 담는다**
#       (게시판·재고·승인함의 시험은 tests/ 아래이고 휴가의 새 HTML 둘은 docs/ 다).
#       🔴 「없다」가 결함인지 정상인지 이 표로는 못 가르므로 애초에 안 넣는다.
#    🔵 **개선요청은 scripts/ 를 안 담는다** — 그 집 짝은 src/ 둘뿐인 것이 맞다.
#    🔴 **승인함은 줄이 없다** — 도구 이미지가 없는 집이다.
TOOLMARK_PAIRS='
astools|src/proxy.ts
astools|src/lib/auth/proxy-rules.ts
astools|src/lib/auth/return-to.ts
inventorytools|src/proxy.ts
inventorytools|src/lib/auth/proxy-rules.ts
leavetools|src/proxy.ts
leavetools|src/lib/auth/proxy-rules.ts
leavetools|src/lib/kr-holidays.ts
leavetools|src/lib/kr-lunar.ts
leavetools|src/lib/leave/holidays.ts
leavetools|scripts/test-kr-holidays.ts
leavetools|scripts/test-proxy-rules.ts
boardtools|src/proxy.ts
boardtools|src/lib/auth/proxy-rules.ts
boardtools|src/lib/auth/return-to.ts
improvementstools|src/proxy.ts
improvementstools|src/lib/auth/proxy-rules.ts
meterstools|src/proxy.ts
meterstools|src/lib/auth/proxy-rules.ts
authtools|src/lib/kakao/authorize-query.ts
authtools|src/lib/session/logout-reauth.ts
'
TOOLMARK_PAIRS_WANT=21
# ══ 🔵 **지운 파일 — 이미지에 「없어야」 한다** (81번에서 그대로 가져왔다) ══
#   열쇠|지운 파일|그 자리를 대신한 파일
#   🔴🔴 **이번 판은 지운 파일이 0장이다**(여덟 집 전부). 🔵 **그래도 표를 비우지
#      않았다** — 이제 이 표는 **뒷걸음**을 본다: 일흔셋째가 지운 둘이 **되살아나지
#      않았는지**. 되살아났다면 **옛 소스를 구운 것**이고, 그것은 「없는가」를 안 재면
#      영영 안 드러난다.
#   🔵 **같은 줄에서 반대쪽도 센다** — 그 자리를 대신한 파일은 **있어야** 한다.
TOOLMARK_GONE='
astools|src/components/repair-cases/files/upload-file-name.ts|src/lib/domain/contact-folder-upload-folder-name.ts
astools|src/components/repair-cases/files/upload-file-name.test.ts|src/components/repair-cases/files/upload-folder-name.test.ts
'
TOOLMARK_GONE_WANT=2

# ══ 🔴 public/ 기대값 — **집마다 다르다** ═════════════════════════════
#   열쇠|폴더가 있나(yes|no)|이미지 안 파일 수(참고)|**판정에 쓰는 최솟값**
#   🔴🔴 **넷째 칸을 지우지 마라.** 73번이 그 칸을 만든 까닭은 **재고의 public/ 이
#      있는데 비어 보여서**다(.gitkeep 한 장뿐 · ls -1 은 숨은 파일을 안 센다).
#      🔴 **이번 판에는 그런 집이 넷이다**(휴가·개선요청·게시판·재고).
#      A/S 잣대(9개)를 거기 들이대면 **멀쩡한 이미지가 ✗** 다(62번이 그 가짜 ✗ 를
#      냈고 69번이 고쳤다).
#   🔴🔴 **승인함은 yes 가 아니라 no 다** — 그 집은 public/ 폴더가 **아예 없고**
#      Dockerfile 의 runner 도 그 COPY 를 안 한다[실측 2026-12-07]. 🔵 inside_check 에
#      **no 를 기대하는 가지**를 새로 붙였다(81번에는 그 가지가 없었다 — 있었으면
#      「0개인데 있다」로 읽혀 거짓이 ✓ 로 샜다).
PUBLIC_WANT='
as|yes|9|1
inventory|yes|0|0
leave|yes|0|0
board|yes|0|0
improvements|yes|0|0
meters|yes|5|1
approvals|no|0|0
auth|yes|6|1
'
PUBLIC_WANT_N=8

# ══ 🔴 **핵심 파일 표본** — 도구 이미지가 담고 있어야 한다 ════════════
#   🔴 **없는 경로 하나를 함께 묻는다** — 「무조건 yes」인 검사인지 가른다.
#   🔴 **시험 파일(.test.ts)은 안 넣는다** — 이미지에 담기는지가 .dockerignore 에
#      달려 있어, 「없다」가 결함인지 정상인지 이 표로는 못 가른다.
PROBE_MISS=src/__dss_probe_no_such_file__.ts
#   🔴 **A/S 는 81번의 열여섯 장을 하나도 안 뺐다** — 끝의 셋이 **글롭 잣대**다:
#        src/app/api/repair-cases/[id]/attachments/route.ts  ← 대괄호
#        src/app/(app)/repair-cases/[id]/page.tsx            ← 괄호 **그리고** 대괄호
#        src/app/(app)/domestic-orders/page.tsx              ← 괄호
#      🔴 그 셋은 「바뀌었는가」를 재는 것이 **아니다** — **목록을 넘기는 길이
#         끊겼는가**를 재는 잣대다. 끊기면 그 셋이 **먼저** no 로 떨어진다.
AS_KEY_FILES='
src/lib/xlsx/service-report-template.ts
src/lib/domain/service-report-form.ts
src/app/(app)/repair-cases/[id]/report/service-report/page.tsx
src/lib/domain/quote-subject.ts
src/components/quotes/QuoteEditForm.tsx
src/lib/domain/contact-folder-save-file-name.ts
src/lib/domain/contact-folder-upload-folder-name.ts
src/lib/domain/contact-folder-naming.ts
src/lib/domain/attachment-category.ts
src/lib/domain/contact-folder-save-targets.ts
src/lib/storage/contact-folder-archive.ts
src/components/repair-cases/files/FilesScreen.tsx
src/components/repair-cases/files/ShareDocFolderPickerDialog.tsx
src/app/api/repair-cases/[id]/attachments/route.ts
src/app/(app)/repair-cases/[id]/page.tsx
src/app/(app)/domestic-orders/page.tsx
'
AS_KEY_FILES_WANT=16
# 🔴 **포털** — 이번 갈래가 지나는 파일 여섯에 뒷걸음 셋을 더했다.
AUTH_KEY_FILES='
src/lib/kakao/client.ts
src/lib/kakao/authorize-query.ts
src/lib/session/logout-reauth.ts
src/app/api/kakao/start/route.ts
src/app/api/kakao/callback/route.ts
src/app/api/oidc/logout/route.ts
src/lib/notifications/sources.ts
src/lib/notifications/merge.ts
scripts/check-notifications.ts
drizzle/0010_giant_victor_mancha.sql
'
AUTH_KEY_FILES_WANT=10
# 🔴 **휴가** — 끝 둘이 글롭 잣대다(괄호 하나 · 괄호+대괄호 하나).
LEAVE_KEY_FILES='
src/proxy.ts
src/lib/auth/proxy-rules.ts
src/lib/kr-holidays.ts
src/lib/kr-lunar.ts
src/lib/leave/holidays.ts
scripts/test-kr-holidays.ts
drizzle/0004_approval_history_indexes.sql
vendor/dss-ui/src/index.ts
src/app/(internal)/layout.tsx
src/app/(internal)/leave/[id]/change/page.tsx
'
LEAVE_KEY_FILES_WANT=10
# 🔴 **게시판** — vendor 를 담는 집이라 거기도 묻는다.
BOARD_KEY_FILES='
src/proxy.ts
src/lib/auth/proxy-rules.ts
src/lib/auth/return-to.ts
src/app/(internal)/layout.tsx
drizzle/0000_blue_taskmaster.sql
vendor/dss-ui/src/index.ts
'
BOARD_KEY_FILES_WANT=6
# 🔴 **개선요청은 scripts/ 를 안 담는다** — 그래서 이 목록에 scripts/ 가 **없다.**
#    🔴 넣으면 **멀쩡한 이미지가 ✗** 가 된다(76-build.sh 가 같은 자리에서 둘로 나눴다).
IMP_KEY_FILES='
src/proxy.ts
src/lib/auth/proxy-rules.ts
src/app/(app)/layout.tsx
src/app/(app)/page.tsx
drizzle/0003_sad_valkyrie.sql
'
IMP_KEY_FILES_WANT=5
# 🔴 **재고는 tests/ 를 안 담는다**(.dockerignore 가 막는다) — 그 폴더를 넣지 마라.
INV_KEY_FILES='
src/proxy.ts
src/lib/auth/proxy-rules.ts
src/lib/auth/session.ts
src/app/(app)/layout.tsx
drizzle/0027_broad_secret_warriors.sql
'
INV_KEY_FILES_WANT=5
# 🔴 **계측기 도구는 drizzle/ 을 안 담는다** — 그 폴더를 넣지 마라.
METERS_KEY_FILES='
src/proxy.ts
src/lib/auth/proxy-rules.ts
src/app/(internal)/layout.tsx
scripts/send-notify.ts
'
METERS_KEY_FILES_WANT=4
# 🔵 **승인함에는 이 표가 없다** — 도구 이미지가 없고 앱은 **번들**이라 소스 파일을
#    물을 자리가 아예 없다. 그 집의 판정은 **앱 번들의 ASCII 기능 표식 둘**이 한다.

# ══ 🔴🔴 시험 등록 — **방식이 다섯 가지다** ══════════════════════════
#   🔴 **한 집의 방식을 다른 집에 베끼면 그 집의 시험 등록이 아무 검사도 안 받는다.**
#     · A/S · 개선요청 — **목록 파일**(scripts/test-lists/*.txt) · **적어야 돈다**
#     · 포털           — **package.json 의 test 한 줄에 경로를 나열**
#     · 휴가           — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다
#     · 게시판 · 재고 · 계측기 · 승인함 — **글롭**(두면 자동)
#   🔴 그 파일들은 **CRLF** 라 \r 를 걷고 -Fx 로 줄 전체를 맞댄다.
#
# ── A/S — 목록 파일 넷
AS_TESTLIST_MIN_LINES=4000
#   🔵 **빈 줄을 뺀 수**다(grep -c . 로 센다). [실측 2026-12-07]
#      기준 unit 2301 · components 1913 · db 670 · db-safety 14 — 합 **4898**.
#      지금 unit 2316 · components 1913 · db 670 · db-safety 14 — 합 **4913**.
#      🔵 늘어난 15줄 가운데 **시험 경로는 둘**이고 나머지는 까닭을 적은 주석이다.
AS_TESTLIST_LINES_WANT=4913
AS_TESTLIST_LINES_WAS=4898
AS_NEW_TESTS_WANT=2
AS_TESTLIST_FILES='
scripts/test-lists/unit.txt
scripts/test-lists/components.txt
scripts/test-lists/db.txt
scripts/test-lists/db-safety.txt
'
AS_TESTLIST_FILES_WANT=4
#   🔴 **새로 생긴 시험 둘** — 이것이 「등록돼 있는가」의 표본이다.
#      [실측 2026-12-07] 둘 다 unit.txt 에 **1줄씩** 적혀 있다.
#   🔵 **이 둘에는 대괄호가 든 경로가 없다.** 🔴 **대괄호가 든 시험이 다시 생기면
#      여기에는 「목록에 적힌 꼴」(별표)을 적어야 한다** — 실제 경로를 적으면 멀쩡한
#      등록이 **가짜 ✗** 가 된다(App Router 의 [id] 를 그대로 적으면 node 가 글롭
#      문자클래스로 읽어 「tests 0」 으로 지나간다).
AS_NEW_TESTS='
src/lib/auth/proxy-rules.test.ts
src/lib/auth/return-to.test.ts
'
#   🔵 **바뀐 시험 5장 중 새것도 지운 것도 아닌 3장**은 표로 안 적고 **git 에서 그
#      자리에서 뽑아** 한 장씩 묻는다 — 손으로 적으면 한 줄만 틀려도 ✗ 가 흩어진다.
#      🔴 대신 **뽑은 수를 단언한다**(5 − 2 − 0 = 3).
AS_OLD_TESTS_WANT=3
#   🔵 **대괄호가 든 시험 하나가 목록에 별표로 적혀 있다**(뒷걸음).
#      실제경로|목록에 적힌 꼴
#      🔴 **두 쪽을 같은 줄에서 센다** — 「별표 꼴이 1」만 재면 누가 실제 경로로
#         바꿔 적어도 통과한다. 🔵 실제 경로 꼴은 **0** 이어야 한다.
AS_STAR_TESTS='
src/app/api/domestic-orders/[id]/quote-archive-folder/entries/route-source.test.ts|src/app/api/domestic-orders/*/quote-archive-folder/entries/route-source.test.ts
'
AS_STAR_TESTS_WANT=1
#   🔵 **이번 판은 지운 시험이 없다** — 그래도 표를 비워 두고 고리가 0바퀴 돈 것을
#      단언한다(1장이 생기는 날 줄만 더하면 된다).
AS_DELETED_TESTS=''
AS_DELETED_TESTS_WANT=0
# ── 개선요청 — 목록 파일 하나
IMP_TESTLIST=scripts/test-lists/unit.txt
IMP_TESTLIST_LINES_WAS=40
IMP_TESTLIST_LINES_WANT=41
IMP_TESTLIST_MIN=20
IMP_NEW_TEST=src/lib/auth/proxy-rules.test.ts
IMP_KEEP_TEST=src/lib/auth/return-to.test.ts
# ── 휴가 — scripts/test-*.ts 수 == package.json 의 "test: 줄 수
LEAVE_TESTS_WAS=20
LEAVE_TESTS_WANT=22
LEAVE_NEW_TEST=scripts/test-proxy-rules.ts
LEAVE_NEW_TEST2=scripts/test-kr-holidays.ts
# ── 포털 — test 줄의 경로 수 == src 안 *.test.ts 수
AUTH_TESTPATHS_WAS=64
AUTH_TESTPATHS_WANT=65
AUTH_NEW_TEST=src/lib/session/logout-reauth.test.ts
# ── 🔵 글롭 넷 — 적을 목록이 없다. **「글롭이 닿는 자리에 있는가」**를 잰다.
#   열쇠|글롭|기준 장 수|지금 장 수|이번에 생긴 시험
#   🔴🔴 **재고만 글롭이 둘이다**(tests/**/*.test.ts + src/lib/xlsx/*.test.ts).
#      둘째 글롭은 아래 INV_TEST_GLOB2 가 따로 센다 — 빼면 그 넷이 아무 검사도 안 받는다.
#   🔴🔴 **게시판은 기준판에 시험이 0장이었다** — 이번이 **그 집의 첫 시험**이다.
#      🔵 그래서 「줄었는가」 갈래가 그 집에서는 안 걸린다(0 → 1).
GLOBTESTS='
board|tests|0|1|tests/proxy-rules.test.ts
inventory|tests|101|102|tests/proxy-rules.test.ts
meters|src|9|10|src/lib/auth/proxy-rules.test.ts
approvals|tests|22|23|tests/proxy-rules.test.ts
'
GLOBTESTS_WANT=4
INV_TEST_GLOB2='src/lib/xlsx'
INV_TEST_GLOB2_WANT=4

MODE=${1:---check}
OUTARG=${2:-}
if [ -n "$OUTARG" ]; then OUT=$(to_unix "$OUTARG"); else OUT="$DEV/_images-82"; fi
# 🔴🔴 **묶음 자리** — 71-build.sh:831 에서 되살렸다(73번에는 이 변수가 없었다).
#    🔴 **산출물 폴더 안에 만든다.** NAS 로는 images/ 가 아니라 **setup/incoming/** 으로
#       보낸다(자리가 다르다 — 꼬리말의 ③번 차례를 보라).
#    🔵 **이번 판은 안 만든다**(0건) — 그래도 변수를 지우지 않았다. 4-ㅁ 과
#       「셋째 산출물」 절이 이 값으로 「섞여 있지 않은가」를 잰다.
MIGTAR="$OUT/as-migrations.tar.gz"

case "$MODE" in
  --check|--go|--verify) ;;
  *) printf '쓰는 법: %s [--check|--go|--verify] [산출물폴더]\n' "$0"; exit 2 ;;
esac

printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' " 82-build.sh — 일흔여덟째 배포 · 이미지 굽기 ($MODE)"
printf '%s\n' "   저장소 뿌리 : $DEV"
printf '%s\n' "   산출물 자리 : $OUT"
printf '%s\n' "   집          : 🔴🔴 **여덟** (A/S · 재고 · 휴가 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털)"
printf '%s\n' "   굽는 것     : 이미지 $HOWMANY (앱 8 + 도구 7) · 🔵 **묶음 없음**(마이그레이션 0건)"
printf '%s\n' "   마이그레이션: 🔵 **0건** (A/S $AS_SQL_WANT · 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 계측기 3 · 포털 11 **그대로**)"
printf '%s\n' "   서브모듈    : 🔵 dss-ui ${UI_PIN:0:8} **여덟 집 다 그대로** · A/S 의 dss-core ${AS_CORE_PIN:0:8} **그대로**"
printf '%s\n' "   🔵 **묶음을 안 보낸다** — 올릴 .sql 이 0건이라 incoming 을 건드리지 않는다"
printf '%s\n' "   🔴🔴 **승인함에는 도구 이미지가 없다** — tools 스테이지가 없는 집이다(5-ㄱ 이 값으로 잰다)"
printf '%s\n' "   🔵 **PO · RF 이슈관리는 이번에 「안 건드리는 집」이다** (범위에 한 줄도 없다)"
printf '%s\n' "══════════════════════════════════════════════════════════════"

# ══ 표를 읽는 길 ══════════════════════════════════════════════════════
#   🔴 **공백이 든 표(COPYRULES·APPMARKS)는 tr -d ' ' 로 읽지 않는다** — 말이 뭉개진다.
#      그 표는 while IFS='|' read 로만 읽는다.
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
# 🔴 도구 열쇠(astools)에서 저장소 열쇠(as)를 뽑는다 — IMAGES 표의 둘째 칸을
#    믿지 않고 이름 규칙으로 뽑으면 표를 고친 날 한 곳만 바뀐다. 그래서 **표에서**
#    저장소 폴더를 꺼내 쓰고, 이 함수는 **표식 표를 찾는 데만** 쓴다.
repo_key_of() { printf '%s' "${1%tools}"; }

# 「기준 SHA 때 그 글자가 든 src/ 파일 수」 — 🔴 pathspec 에 글롭이 든 경로를
# 넘기지 않는다(src 하나만 넘긴다).
mark_was() { git -C "$1" grep -lF -- "$3" "$2" -- src 2>/dev/null </dev/null | wc -l | tr -d ' '; }
mark_now() { grep -rlF -- "$2" "$1/src" 2>/dev/null | wc -l | tr -d ' '; }

# 🔴 **자주 쓰는 자리는 여기서 한 번 계산한다** — check_all 안에서만 잡으면
#    --verify 가 그 함수를 건너뛰는 날 빈 값으로 돈다(아무것도 안 재는 ✓).
ASD="$DEV/$(field "$(row_by_key "$REPOS" as)" 2)"
COREDIR="$ASD/vendor/dss-core"
UIDIR="$ASD/vendor/dss-ui"
# 🔵 **IVD · IVUIDIR 이 없다** — 재고가 이번 판에 없다(머리말 「왜 없는가」 ①).
#    🔴 재고가 다시 올라가는 판에서는 **73-build.sh:1046-1047 에서 되살려라** —
#       그 집의 서브모듈은 **dss-ui 하나**이고(그 집에는 dss-core 가 없다), 3절의
#       핀 검사와 3-ㄷ 의 작업본 검사가 **셋**이 된다.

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
    say "       & \"C:\\Program Files\\Git\\bin\\bash.exe\" ./82-build.sh $MODE"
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

# ── 1-ㄴ. 🔴 **경로 번역이 정말 꺼졌는가** — 값으로 잰다 (결함 ②) ────
#   🔴 이 절이 없어서 쉰여덟째의 첫 굽기에 **가짜 ✗ 일곱**이 났다. 번역이 켜져
#      있으면 아래 절들의 ✗ 가 **진짜 결함처럼 보인다.**
#   🔵 컨테이너가 하나 필요하다 — 옛 판이든 새 판이든 **있는 것**을 쓴다.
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
  v=$(dockr run --rm -e DSSPROBE="/app/dss-pathconv-probe" --entrypoint sh "$PROBE_IMG" -c 'printf "%s" "$DSSPROBE"' 2>/dev/null | tr -d '\r')
  say "넘긴 값 [/app/dss-pathconv-probe] → 컨테이너가 받은 값 [${v:-못 읽음}]"
  if [ "${v:-}" = "/app/dss-pathconv-probe" ]; then
    ok "경로 번역이 **꺼져 있다** (아래 이미지 안 검사를 믿을 수 있다)"
  elif [ -z "${v:-}" ]; then
    unk "경로 번역" "컨테이너에서 값을 못 받았다"
  else
    bad "🔴 경로 번역이 **살아 있다** — 받은 값이 [${v}] 다"
    say "      🔴 이대로 두면 아래의 표식·파일 검사가 **가짜 ✗** 를 냅니다."
    say "      → PowerShell 에서 이렇게 부르세요(Git Bash 로):"
    say "         & \"C:\\Program Files\\Git\\bin\\bash.exe\" ./82-build.sh $MODE"
    say "      → 그래도 안 꺼지면 이 파일 맨 위의 dockr() 줄을 보세요."
  fi
fi

# ── 1-ㄷ. 🔴🔴 **한글이 컨테이너 경계를 글자 그대로 건너가는가** ─────
#   🔴 **70번에서 통째로 가져왔다**(70-build.sh:741-786). 이 판의 표식 **열다섯**이
#      **한글**이기 때문이다(기능 하나 [제헌절] + 뒷걸음 열넷) — 그 까닭은 KO_MARKS 의
#      주석에 길게 적어 두었다.
#   🔵 길은 1-ㄴ 과 **같다**: 보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다.
#      🔴 8진 이스케이프로 우회하지 않았다. 백슬래시 한 겹이 조용히 삼켜지는
#         함정이 이 PC 에 적혀 있어 **그 길이 더 위험**하다.
say ""
say "── 1-ㄷ. 🔴🔴 **한글이 컨테이너 안까지 글자 그대로 가는가** (표식 **열다섯**이 한글이다)"
say "🔴 이 줄이 ✗ 면 **이미지가 아니라 검사가 깨진 것**입니다 — 아래 한글 표식의"
say "   0 을 결함으로 읽지 마세요."
say "🔵 **이번 판은 기능 표식 열다섯 가운데 열넷이 ASCII 입니다** — 경계가 깨져도"
say "   그 열넷은 안 죽습니다. 🔴 **다만 휴가의 [제헌절] 하나가 한글이고**, 한글"
say "   **뒷걸음이 많습니다** — 경계가 깨지면 **그것들이 한꺼번에 ✗** 입니다."
say "🔵 **대조는 뒷걸음 쪽이 맡습니다** — return-candidates · shareDocRelativePath(둘 다"
say "   ASCII)가 ✓ 인데 **한글만 0** 이면 그것 자체가 「한글 grep 이 안 되는 것」이라는"
say "   증거입니다. 🔴 **그때는 이미지를 되돌리지 마세요.**"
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
    say "      🔵 [실측 2026-11-26 · 개발 PC] 보낸 바이트: [도번 / 비고] 15 ·"
    say "         [재고 관리에서 찾기] 26 · [반환 요청] 13 · [부품 신청 거두기] 23 ·"
    say "         [폴더 이름 (선택)] 22 · [폴더 이름에 경로 글자] 30 ·"
    say "         [파일 이름에 경로 글자] 30 · [확장자는 원본과 같게 유지됩니다] 45."
    say "         🔵 앞의 넷은 70·71·73번이 잰 값과 **같습니다.**"
  else
    bad "본 것 ${KO_SEEN} · 그대로인 것 ${KO_OK} 다 — ${KO_MARKS_WANT} 를 기대했다"
    say "      🔴 **아래 한글 표식의 ✗ 는 전부 이 줄의 결과입니다.** 이미지를 되돌리지 마세요."
  fi
fi

# ── 2. 🔴 저장소 **여덟** ─────────────────────────────────────────────
step "2. 🔴 저장소 **여덟** — 깨끗한가 · 올라가 있나 · 범위가 맞나"
say "🔴 구운 이미지는 **그때 그 작업 폴더의 사진**입니다. 커밋 안 된 줄이 섞이면"
say "   나중에 같은 이미지를 다시 못 만듭니다."
say "🔵 **81번은 집이 하나라 고리가 한 바퀴였습니다** — 🔴 **이번이 그 관문이 일하는"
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
      say "      🔵 **71번에 실제로 그 일이 있었습니다** — 지시서는 50커밋이었고 재 보니"
      say "         51 이었습니다. 더 밀린 한 커밋이 진행현황 HTML 한 장짜리라 **이미지에**"
      say "         **아무 자취도 안 남겼습니다.**"
      say "      🔴🔴 **이번 범위에도 그 「자취 없는 커밋」이 있을 수 있습니다** —"
      say "         휴가의 새 HTML 둘(docs/)이 **어느 도구 이미지에도 안 담깁니다**[실측]."
      say "         그래서 커밋이 늘어도 **5-ㄹ 의 담기는 수가 안 어긋날 수 있습니다**."
      say "      🔴 **표식·파일 수 기대값이 전부 그 범위에서 나온 값**입니다 —"
      say "         5-ㅁ 이 함께 어긋나면 **거기서 멈추고 사람에게 알리세요.**"
      say "      🔴🔴 **drizzle/ 이 함께 어긋나면 더 크게 멈추세요** — 이번 판은"
      say "         **여덟 집 전부 0건**을 전제로 쓰였고, 한 장이 더 밀리면 그 집의"
      say "         **도구 이미지 안 .sql 기대값**(inside_check)과 운영 DB 기대값이"
      say "         **통째로 틀립니다**(4-ㄴ 이 값으로 잡습니다)."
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

# ── 3. 🔴 서브모듈 — **「움직였다」를 값으로 잰다** ───────────────────
step "3. 🔵 서브모듈 — **한 집도 안 움직인다.** 그것을 값으로 잰다"
say "🔴 **81번과 뜻이 뒤집힌 절입니다** — 81번은 「**움직였는가**」를 쟀고 이 판은"
say "   73·76번처럼 「**되감기지 않았는가**」를 잽니다. 재는 값은 거의 같고 판정이 다릅니다."
say "🔵 [실측 2026-12-07 · git submodule status 와 git ls-tree 로 기준판·지금을 둘 다 쟀다]"
say "   · 여덟 집의 vendor/dss-ui 가 **${UI_PIN:0:8} 그대로**"
say "   · A/S 의 vendor/dss-core 가 **${AS_CORE_PIN:0:8} 그대로** (🔵 dss-core 는 A/S·PO 만 씁니다)"
say "🔴 **81번 머리말의 「dss-core 가 움직인다」는 77판에서 따라온 낡은 글이었습니다** —"
say "   실측으로는 81번도 안 움직였습니다. 이 판에서 글과 기대값을 함께 고쳤습니다."
say "🔵 **서브모듈이 아홉입니다** — 여덟 집의 dss-ui + A/S 의 dss-core."
say "🔴 핀 글자가 맞아도 **안이 비어 있을 수 있습니다** — 3-ㄷ 이 안의 파일과 그 안의"
say "   글자를 값으로 세고, **3-ㄹ 이 예순일곱째의 칸 넷**, **3-ㅁ 이 일흔셋째가 더한"
say "   것**을 봅니다(둘 다 **뒷걸음**을 보는 자리입니다)."
ASD="$DEV/$(field "$(row_by_key "$REPOS" as)" 2)"
COREDIR="$ASD/vendor/dss-core"
UIDIR="$ASD/vendor/dss-ui"
pin_of() { git -C "$1" submodule status "$2" 2>/dev/null </dev/null | awk '{print $1}' | tr -d '+-'; }
SUB_SEEN=0
check_pin() { # 1 저장소 2 서브모듈경로 3 기대 핀 4 사람이 읽을 말
  local p
  SUB_SEEN=$((SUB_SEEN+1))
  p=$(pin_of "$1" "$2")
  if [ -z "${p:-}" ]; then
    bad "$1 의 $2 포인터를 못 읽었다 — 서브모듈이 없거나 init 이 안 됐다"
    return
  fi
  if [ "$p" = "$3" ]; then ok "$2 = ${3:0:8} — **적어 둔 핀과 같다** ($4)"
  else
    bad "$2 가 ${p:0:8} 다 — ${3:0:8} 을 기대했다 (🔴 **이 배포본의 전제가 깨졌다**)"
    say "      🔴 멈추고 알리세요. 이 배포본은 그 핀을 전제로 쓰였습니다."
    doubt
  fi
}
say ""
say "── 3-ㄱ. 핀 값 — 🔵 **아홉이 전부 그대로여야 한다** (여덟 집의 dss-ui + A/S 의 dss-core)"
check_pin "$ASD" vendor/dss-core "$AS_CORE_PIN" "🔵 **안 움직였다** — 일흔셋째가 옮긴 그 핀 그대로다"
check_pin "$ASD" vendor/dss-ui   "$UI_PIN"      "🔵 안 움직였다"
# 🔴🔴 **나머지 일곱 집의 dss-ui 를 여기서 함께 본다**(76-build.sh 의 SUBS 고리를
#    되살렸다). 🔴 **지금 핀만 보지 않고 기준판의 핀도 함께** 센다 — 기준판 쪽이
#    다른 값이면 「안 움직였다」가 **아무것도 안 가른다.**
SUBPIN_SEEN=0; SUBPIN_OK=0
while IFS='|' read -r SK SHAS; do
  [ -n "${SK:-}" ] || continue
  [ "$SHAS" = "yes" ] || continue
  [ "$SK" = "as" ] && continue
  SUBPIN_SEEN=$((SUBPIN_SEEN+1))
  RD=$(repo_dir "$SK"); RN=$(repo_name "$SK")
  p=$(pin_of "$RD" vendor/dss-ui)
  b=$(git -C "$RD" ls-tree "$(repo_base "$SK")" vendor/dss-ui 2>/dev/null | awk '{print $3}')
  printf '      %-14s 지금 핀 %s · 기준판 핀 %s\n' "$RN" "${p:-못 읽음}" "${b:-못 읽음}"
  SUB_SEEN=$((SUB_SEEN+1))
  if [ -z "${p:-}" ]; then
    bad "$RN 의 vendor/dss-ui 포인터를 못 읽었다 — 서브모듈이 없거나 init 이 안 됐다"
  elif [ "$p" = "$UI_PIN" ] && [ "${b:-x}" = "$UI_PIN" ]; then
    SUBPIN_OK=$((SUBPIN_OK+1))
    ok "$RN vendor/dss-ui = ${UI_PIN:0:8} — **기준판과 같다**(안 움직였다)"
  elif [ "$p" != "$UI_PIN" ]; then
    bad "$RN 의 핀이 ${p:0:8} 다 — ${UI_PIN:0:8} 을 기대했다 (🔴 **이 배포본의 전제가 깨졌다**)"
    doubt
  else
    bad "$RN 의 기준판 핀이 ${b:-못 읽음} 다 — 그러면 「안 움직였다」가 아무것도 안 가른다"
    doubt
  fi
done <<ENDSUBPIN
$(rows_of "$SUBS")
ENDSUBPIN
say "본 dss-ui(A/S 를 뺀) ${SUBPIN_SEEN} · 그대로인 것 ${SUBPIN_OK} (기대 7 · 7)"
[ "$SUBPIN_SEEN" = "7" ] && [ "$SUBPIN_OK" = "7" ] \
  && ok "나머지 일곱 집의 dss-ui 가 **기준판 핀 그대로다**" \
  || bad "본 것 ${SUBPIN_SEEN} · 그대로인 것 ${SUBPIN_OK} 다 — 7 · 7 을 기대했다"
[ "$SUB_SEEN" = "9" ] && ok "서브모듈 핀 아홉을 다 봤다 (표본이 비지 않았다)" \
  || bad "서브모듈 핀을 ${SUB_SEEN}개만 봤다 — 9개를 기대했다"
# 🔴 **옛 핀 그대로가 아닌가**를 따로 묻는다 — 위의 ✓ 는 「적어 둔 값과 같다」일
#    뿐이고, 적어 둔 값 자체를 잘못 베껴 왔으면 그 ✓ 가 **옛 핀을 통과시킨다.**
#    🔴 **81번과 뜻이 뒤집힌 자리다** — 거기서는 「옛 핀이면 **이번 판이 안 올라간 것**」
#       이었고, 여기서는 「옛 핀이면 **되감긴 것**」이다.
cp0=$(pin_of "$ASD" vendor/dss-core)
say "dss-core 핀: ${cp0:-못 읽음} (일흔셋째 직전의 핀 $AS_CORE_PREV_PIN 이면 **되감긴 것**이다)"
if [ -z "${cp0:-}" ]; then
  unk "dss-core 핀이 옛 것인가" "포인터를 못 읽었다"
elif [ "$cp0" = "$AS_CORE_PREV_PIN" ]; then
  bad "🔴 dss-core 가 **일흔셋째 직전의 핀으로 되감겼다** — 이 판은 그 핀이 그대로여야 한다"
  say "      🔴 그대로 구우면 공용 스키마에서 **일흔셋째가 만든 표가 사라진 채**로 돕니다."
  doubt
else
  ok "dss-core 가 되감기지 **않았다** (옛 핀 ${AS_CORE_PREV_PIN:0:8} 이 아니다)"
fi

say ""
say "── 3-ㄴ. 🔴 **이번 범위가 vendor/ 를 건드렸는가** — **1줄**이어야 한다"
say "🔴 **73번과 기대값이 반대입니다**(거기는 0줄이어야 했습니다). 0 이면 서브모듈"
say "   포인터를 **안 올린 것**이고, 그러면 다른 PC 가 받아도 옛 스키마로 구워집니다."
CHROW=$(row_by_key "$CHANGED" as)
CH_VENDOR=$(field "$CHROW" 6)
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
    say "      🔴 **멈추고 알리세요.** 1 이상이면 **누가 포인터를 움직인 것**이고,"
    say "         그러면 굽는 까닭(5-ㄹ 의 ㄹ)과 도구 표식의 전제가 함께 어긋납니다."
    doubt
  fi
done <<ENDVEN
$(rows_of "$REPOS")
ENDVEN
[ "$VEN_SEEN" = "$REPOS_WANT" ] && [ "$VEN_OK" = "$REPOS_WANT" ] \
  && ok "집 ${REPOS_WANT}곳의 vendor/ 를 다 봤다 (표본이 비지 않았다)" \
  || bad "본 집 ${VEN_SEEN} · 맞는 집 ${VEN_OK} 다 — ${REPOS_WANT} 을 기대했다"
say "      🔵 그래서 **굽는 까닭 ㄹ 이 이번에는 안 걸립니다**(5-ㄹ 이 같은 값으로 잽니다)."
say "         🔴 그래도 **도구는 일곱 집에서 다 굽습니다** — ㄴ 하나로 충분합니다."
# 🔴 서브모듈 **안으로 들어가** 센다 — 포인터 글자만 맞대면 「같은 핀을 다른
#    저장소가 들고 있는」 꼴을 못 가른다.
CORE_ORIGIN_OK=0
if [ -d "$COREDIR/.git" ] || [ -f "$COREDIR/.git" ]; then
  if git -C "$COREDIR" cat-file -e "$AS_CORE_PIN^{commit}" 2>/dev/null; then
    n=$(git -C "$COREDIR" rev-list --count "$AS_CORE_PIN..HEAD" 2>/dev/null)
    say "dss-core 안: 적어 둔 핀 → 지금 HEAD 커밋 ${n:-못 읽음}개 (기대 $AS_CORE_COMMITS_WANT)"
    if [ "${n:-x}" = "$AS_CORE_COMMITS_WANT" ]; then
      ok "dss-core 작업본이 **그 핀 위에 서 있다** (핀보다 앞선 커밋이 없다)"
    else
      bad "dss-core 작업본이 핀보다 ${n:-?}커밋 앞서 있다 — $AS_CORE_COMMITS_WANT 을 기대했다"
      say "      🔴 앞서 있으면 **아직 A/S 에 안 올린 커밋을 굽는 것**입니다."
      git -C "$COREDIR" log --oneline "$AS_CORE_PIN..HEAD" 2>/dev/null | head -5 | sed 's/^/        /'
    fi
  else
    unk "dss-core 커밋 수" "적어 둔 핀 ${AS_CORE_PIN:0:8} 가 그 저장소에 없다"
  fi
  # 🔵 **옛 핀 → 지금 핀 사이에 무엇이 들었나** — 일흔셋째가 옮긴 폭 그대로다.
  #    🔴 **이 판에서는 「그만큼 떨어져 있는가」가 뒷걸음 검사다** — 0 이 되면
  #       되감긴 것이고, 더 늘면 누가 공용 묶음을 더 올린 것이다.
  if git -C "$COREDIR" cat-file -e "$AS_CORE_PREV_PIN^{commit}" 2>/dev/null; then
    mc=$(git -C "$COREDIR" rev-list --count "$AS_CORE_PREV_PIN..$AS_CORE_PIN" 2>/dev/null)
    mf=$(git -C "$COREDIR" diff --name-only "$AS_CORE_PREV_PIN..$AS_CORE_PIN" 2>/dev/null | tr -d '\r' | grep -c . || true)
    say "dss-core 일흔셋째 직전 핀 → 지금 핀: 커밋 ${mc:-?}개 · 바뀐 파일 ${mf:-?}장 (기대 $AS_CORE_MOVED_COMMITS · $AS_CORE_MOVED_FILES)"
    git -C "$COREDIR" log --oneline "$AS_CORE_PREV_PIN..$AS_CORE_PIN" 2>/dev/null | sed 's/^/        /'
    git -C "$COREDIR" diff --name-only "$AS_CORE_PREV_PIN..$AS_CORE_PIN" 2>/dev/null | sed 's/^/        /'
    if [ "${mc:-x}" = "$AS_CORE_MOVED_COMMITS" ] && [ "${mf:-x}" = "$AS_CORE_MOVED_FILES" ]; then
      ok "dss-core 가 **커밋 ${AS_CORE_MOVED_COMMITS}개 · 파일 ${AS_CORE_MOVED_FILES}장**만큼 떨어져 있다 (일흔셋째가 옮긴 그대로다)"
    else
      note "dss-core 가 커밋 ${mc:-?} · 파일 ${mf:-?} 만큼 떨어져 있다 — $AS_CORE_MOVED_COMMITS · $AS_CORE_MOVED_FILES 를 기대했다. **사람이 보세요**"
      say "      🔵 늘었으면 누가 공용 묶음을 더 올린 것입니다 — 3-ㅁ 의 표도 함께 보세요."
      say "      🔴 0 이면 **되감긴 것**입니다."
    fi
  else
    unk "dss-core 가 움직인 폭" "옛 핀 ${AS_CORE_PREV_PIN:0:8} 가 그 저장소에 없다"
  fi
  # 🔴🔴 **origin 에 올라가 있는가** — 안 올라가 있으면 다른 PC 가 그 핀을 못 받아
  #    submodule update 가 그 자리에서 죽는다. 🔵 이 PC 에서는 멀쩡히 구워진다 —
  #    그래서 **여기서 안 재면 영영 안 드러난다.**
  ro=$(git -C "$COREDIR" rev-parse origin/main 2>/dev/null)
  say "dss-core origin/main: ${ro:-못 읽음} (핀 $AS_CORE_PIN 과 같아야 한다)"
  if [ -z "${ro:-}" ]; then
    unk "dss-core 가 origin 에 올라갔는가" "origin/main 을 못 읽었다 — 원격이 없거나 fetch 전이다"
  elif [ "$ro" = "$AS_CORE_PIN" ]; then
    CORE_ORIGIN_OK=1
    ok "dss-core 의 그 커밋이 **origin/main 에 올라가 있다** (다른 PC 도 받을 수 있다)"
  else
    if git -C "$COREDIR" merge-base --is-ancestor "$AS_CORE_PIN" "$ro" 2>/dev/null; then
      CORE_ORIGIN_OK=1
      ok "핀이 origin/main 의 **조상이다** — 올라가 있다 (origin 이 ${ro:0:8} 로 더 앞서 있을 뿐)"
    else
      bad "🔴 dss-core 의 핀이 **origin 에 없다** — 다른 PC 는 그 핀을 못 받는다"
      say "      🔴 먼저 vendor/dss-core 를 밀어 두세요. 안 그러면 submodule update 가"
      say "         그 자리에서 죽고, 이 PC 에서만 되는 이미지가 됩니다."
      doubt
    fi
  fi
else
  bad "vendor/dss-core 가 **비어 있다**(.git 이 없다) — submodule update --init 이 필요하다"
fi

say ""
say "── 3-ㄷ. 🔴 **핀만 보면 빈 서브모듈도 통과한다** — 안의 파일을 값으로 센다"
SUBFILE_SEEN=0
check_sub() { # 1 폴더 2 이름
  SUBFILE_SEEN=$((SUBFILE_SEEN+1))
  local n d
  n=$(ls -1 "$1" 2>/dev/null | wc -l | tr -d ' ')
  if [ "${n:-0}" -ge 3 ] 2>/dev/null; then ok "$2 작업본에 파일이 ${n}개 있다"
  else bad "$2 작업본이 비었다(${n:-?}개) — submodule update --init 이 필요하다"; fi
  d=$(git -C "$1" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  if [ "${d:-1}" = "0" ]; then ok "$2 미커밋 0줄"
  else bad "$2 에 미커밋이 ${d}줄 있다 — 🔴 서브모듈 안을 고치지 마세요"; fi
}
check_sub "$COREDIR" "A/S-core"
check_sub "$UIDIR"   "A/S-ui"
# 🔴🔴 **나머지 일곱 집의 dss-ui 작업본도 본다**(76-build.sh 의 3-ㄷ 고리를 되살렸다).
#    🔴 **파일 수만 세지 않는다** — 그 안에서 **내보내는 글자 둘**(메뉴바·알림 종)을
#       함께 센다. 빈 껍데기가 담기면 앱이 Module not found 로 안 구워진다.
SUBF_SEEN=0; SUBF_OK=0
while IFS='|' read -r SK SHAS; do
  [ -n "${SK:-}" ] || continue
  [ "$SHAS" = "yes" ] || continue
  [ "$SK" = "as" ] && continue
  SUBF_SEEN=$((SUBF_SEEN+1))
  SUBFILE_SEEN=$((SUBFILE_SEEN+1))
  RD=$(repo_dir "$SK"); RN=$(repo_name "$SK"); UI="$RD/vendor/dss-ui"
  n=$(ls -1 "$UI" 2>/dev/null | wc -l | tr -d ' ')
  d=$(git -C "$UI" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  a=$(grep -cF -- "$UI_KEEP_A" "$UI/$UI_KEEP_FILE" 2>/dev/null || true)
  b=$(grep -cF -- "$UI_KEEP_B" "$UI/$UI_KEEP_FILE" 2>/dev/null || true)
  printf '      %-14s 파일 %s개(기대 %s 이상) · 미커밋 %s줄(기대 0) · [%s] %s줄 · [%s] %s줄 (둘 다 1 이상)\n' \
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
say "본 dss-ui 작업본(A/S 를 뺀) ${SUBF_SEEN} · 온전한 것 ${SUBF_OK} (기대 7 · 7)"
[ "$SUBF_SEEN" = "7" ] && [ "$SUBF_OK" = "7" ] \
  && ok "나머지 일곱 집의 dss-ui 작업본을 다 봤다" \
  || bad "본 것 ${SUBF_SEEN} · 온전한 것 ${SUBF_OK} 다 — 7 · 7 을 기대했다"
[ "$SUBFILE_SEEN" = "9" ] && ok "서브모듈 작업본 아홉을 다 봤다 (표본이 비지 않았다)" \
  || bad "서브모듈 작업본을 ${SUBFILE_SEEN}개만 봤다 — 9개를 기대했다"
say "      🔴 **dss-ui 가 비어 있으면 앱이 Module not found 로 안 구워집니다**"
say "         — 메뉴바와 종이 @dss/ui 에서 옵니다(여덟 집이 다 씁니다[실측])."
if [ -f "$COREDIR/$AS_CORE_KEEP_FILE" ]; then
  ok "쉰여덟째가 올린 공용 스키마가 **작업본에 있다** ($AS_CORE_KEEP_FILE)"
  n=$(grep -cF "$AS_CORE_KEEP_TABLE" "$COREDIR/$AS_CORE_KEEP_FILE" 2>/dev/null || true)
  if isnum "${n:-}" && [ "${n:-0}" -ge 1 ]; then
    ok "그 파일이 표 이름 $AS_CORE_KEEP_TABLE 을 적는다 (${n}줄)"
  else
    bad "그 파일에 표 이름 $AS_CORE_KEEP_TABLE 이 없다 — 다른 것을 보고 있다"
  fi
else
  bad "공용 스키마 파일이 **작업본에 없다** — 🔴 핀만 맞고 **파일이 비었다**"
  say "      🔴 그대로 구우면 도구가 @dss/core/schema 에서 그 표를 **못 찾습니다.**"
  say "      → git -C \"$ASD\" submodule update --init --recursive"
fi
n=$(grep -c "$AS_CORE_KEEP_EXPORT" "$COREDIR/src/schema/index.ts" 2>/dev/null || true)
if isnum "${n:-}" && [ "${n:-0}" -ge 1 ]; then
  ok "index.ts 가 그 스키마를 **내보낸다** (${n}줄)"
  say "      🔵 안 내보내면 도구가 Cannot find export 로 죽습니다 — 2026-09-21 에"
  say "         운영에서 도구가 전부 죽은 그 자리입니다."
else
  bad "index.ts 가 그 스키마를 안 내보낸다 — Cannot find export 가 난다"
fi

# 🔴 **예순일곱째가 그 안에 더한 칸 넷이 아직 있는가** — 하나라도 없으면 그 기능이
#    조용히 죽는다(화면은 뜨고 그 칸만 사라진다).
say ""
say "── 3-ㄹ. 🔴 **예순일곱째가 공용 스키마에 더한 칸 넷이 아직 있는가** (뒷걸음 방지)"
say "🔴 **이 절의 뜻은 73번 그대로입니다** — 「이번 판이 더했는가」가 아니라"
say "   「**아직 있는가**」입니다. 🔴 **빼지 않았습니다** — 빼면 서브모듈이 되감긴 날"
say "   아무도 못 잡습니다. 🔵 이번 판이 더한 것은 바로 아래 3-ㅁ 이 따로 봅니다."
say "🔵 칸 이름(snake)과 속성 이름(camel)을 **둘 다** 봅니다 — 한쪽만 있으면 선언이 반쪽입니다."
NEWCOL_SEEN=0; NEWCOL_OK=0
while IFS='|' read -r CF CN CP; do
  [ -n "${CF:-}" ] || continue
  NEWCOL_SEEN=$((NEWCOL_SEEN+1))
  if [ ! -f "$COREDIR/$CF" ]; then
    bad "$CF 이 **작업본에 없다** — 서브모듈을 안 받았다"
    continue
  fi
  a=$(grep -cF -- "$CN" "$COREDIR/$CF" 2>/dev/null || true)
  b=$(grep -cF -- "$CP" "$COREDIR/$CF" 2>/dev/null || true)
  printf '      %-44s [%s] %s줄 · [%s] %s줄\n' "$CF" "$CN" "${a:-?}" "$CP" "${b:-?}"
  if [ "${a:-0}" -ge 1 ] 2>/dev/null && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
    NEWCOL_OK=$((NEWCOL_OK+1))
  else
    bad "$CF 에 $CN / $CP 가 없다 — 칸 이름 ${a:-?}줄 · 속성 ${b:-?}줄 (둘 다 1 이상이어야 한다)"
  fi
done <<ENDNEWCOL
$(rows_of "$AS_CORE_NEW")
ENDNEWCOL
say "본 칸 ${NEWCOL_SEEN} · 갖춘 칸 ${NEWCOL_OK} (기대 $AS_CORE_NEW_WANT · $AS_CORE_NEW_WANT)"
if [ "$NEWCOL_SEEN" = "$AS_CORE_NEW_WANT" ] && [ "$NEWCOL_OK" = "$AS_CORE_NEW_WANT" ]; then
  ok "공용 스키마가 **예순일곱째의 칸 넷을 아직 다 선언한다** (되감기지 않았다)"
else
  bad "본 칸 ${NEWCOL_SEEN} · 갖춘 칸 ${NEWCOL_OK} 다 — $AS_CORE_NEW_WANT 을 기대했다"
  say "      🔴 **서브모듈을 안 받았거나 옛 핀으로 되감겼습니다.** 3-ㄱ 을 다시 보세요."
  doubt
fi

# 🔵 **일흔셋째가 공용 스키마에 더한 것이 아직 있는가** — 뒷걸음을 보는 자리다.
say ""
say "── 3-ㅁ. 🔵 **일흔셋째가 공용 스키마에 더한 것이 아직 있는가** (옛 핀 0줄 → 지금 4줄)"
say "🔴🔴 **이번 판은 서브모듈이 한 장도 안 움직였습니다** — 이 절의 뜻이 **뒷걸음**입니다:"
say "   일흔셋째가 더한 그 파일이 **되감기지 않았는가**. 옛 핀(일흔셋째 직전)에는"
say "   **0줄**이고 지금 핀에는 **4줄**이라 「되감겼는가」가 값으로 갈립니다."
say "🔴 **절을 지우지 않았습니다** — 지우면 서브모듈이 다시 움직이는 날 없는 채로"
say "   베껴집니다(73번에는 이 절이 없었고 71번이 만들었습니다)."
say "🔴 **기준은 옛 핀의 그 파일**에서 셉니다 — 지금 파일만 보면 「원래 있던 것」과"
say "   못 가릅니다. 🔵 옛 핀이 0 이어야 이 표식이 판을 **가릅니다.**"
CTH_SEEN=0; CTH_OK=0
while IFS='|' read -r CF CM CWAS CNOW; do
  [ -n "${CF:-}" ] || continue
  CTH_SEEN=$((CTH_SEEN+1))
  if [ ! -f "$COREDIR/$CF" ]; then
    bad "$CF 이 **작업본에 없다** — 서브모듈을 안 받았다"
    continue
  fi
  was=$(git -C "$COREDIR" show "$AS_CORE_PREV_PIN:$CF" 2>/dev/null </dev/null | grep -cF -- "$CM" || true)
  now=$(grep -cF -- "$CM" "$COREDIR/$CF" 2>/dev/null || true)
  printf '      %-40s [%s] 옛 핀 %s줄 → 지금 %s줄 (기대 %s → %s)\n' \
    "$CF" "$CM" "${was:-?}" "${now:-?}" "$CWAS" "$CNOW"
  if [ "${was:-x}" = "$CWAS" ] && [ "${now:-x}" = "$CNOW" ]; then
    CTH_OK=$((CTH_OK+1))
  elif [ "${was:-x}" != "$CWAS" ]; then
    bad "$CF 의 옛 핀에 그 글자가 ${was:-?}줄 있다 — $CWAS 를 기대했다"
    say "      🔴 0 이 아니면 그 표식은 **이 판을 안 가릅니다.** 다른 글자를 고르세요."
    doubt
  else
    bad "$CF 의 지금 줄이 ${now:-?} 다 — $CNOW 을 기대했다. 🔴 **서브모듈이 되감겼다**"
    doubt
  fi
done <<ENDCTH
$(rows_of "$AS_CORE_THIS")
ENDCTH
say "본 것 ${CTH_SEEN} · 맞는 것 ${CTH_OK} (기대 $AS_CORE_THIS_WANT · $AS_CORE_THIS_WANT)"
if [ "$CTH_SEEN" = "$AS_CORE_THIS_WANT" ] && [ "$CTH_OK" = "$AS_CORE_THIS_WANT" ]; then
  ok "공용 스키마에 **일흔셋째가 만든 표가 그대로 있다** (되감기지 않았다)"
  say "      🔴 **그 파일이 사라진 채로 구우면** 도구가 @dss/core/schema 에서 그 표를"
  say "         못 찾습니다 — 기타건 견적서 화면이 통째로 죽습니다."
else
  bad "본 것 ${CTH_SEEN} · 맞는 것 ${CTH_OK} 다 — $AS_CORE_THIS_WANT 을 기대했다"
  doubt
fi
# 🔵 **표 이름도 같은 파일에서 한 번 본다** — 「다른 파일을 보고 있다」를 가른다.
n=$(grep -cF -- "$AS_ENUM_NAME" "$COREDIR/src/schema/domestic-order-quotes.ts" 2>/dev/null || true)
say "      그 파일이 표 이름 [$AS_ENUM_NAME] 을 적는가: ${n:-?}줄 (기대 1 이상)"
[ "${n:-0}" -ge 1 ] 2>/dev/null && ok "표 이름이 같은 파일에 있다 (과녁을 제대로 보고 있다)" \
  || bad "그 파일에 표 이름 $AS_ENUM_NAME 이 없다 — **다른 파일을 보고 있다**"

# ── 4. 🔵 마이그레이션 — **여덟 집 전부 0건이다** (절은 하나도 안 뺐다) ──
step "4. 🔵 마이그레이션 — **0건** (A/S $AS_SQL_WANT · 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 계측기 3 · 포털 11 **그대로**)"
say "🔴 **절을 하나도 안 뺐습니다** — 기대값만 0 으로 두었습니다. 빼면 1건이 생기는"
say "   날 아무도 다시 안 넣습니다."
say "🔴🔴 **.sql 이 도는 자리가 집마다 세 가지입니다:**"
say "     · **volume** — A/S 만. 도구 이미지 안은 **0장**이고 /volume1/dss/as-migrations 가 붙습니다"
say "     · **image**  — 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 포털 11 이 **이미지 안**에 구워집니다"
say "     · **none**   — 🔴 **계측기.** 그 집 도구는 drizzle/ 을 **아예 안 담습니다**"
say "   🔴 한 잣대로 뭉뚱그리면 **셋 중 둘이 반드시 가짜 ✗** 입니다(62·69번의 경고)."
say "🔵 **승인함은 drizzle/ 폴더 자체가 없습니다** — 4-ㅂ 이 「없다」를 값으로 잽니다."
say "🔵 **drizzle 는 밀린 것을 한 트랜잭션에 넣습니다** — 밀린 것이 0건이라 그 함정"
say "   자체가 안 걸립니다."

# 4-ㄱ. 🔴 **잣대가 살아 있는가를 먼저 잰다** — 표본 여덟
say ""
say "── 4-ㄱ. 🔴 지우는 문장 잣대가 **살아 있는가** (표본 여덟으로 먼저 잰다)"
say "🔴 표본이 비어서 공짜로 통과하는 일을 막는 절입니다. 잣대가 죽어 있으면"
say "   아래 「지우는 문장 0줄」이 **아무것도 안 재는 ✓** 가 됩니다."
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
say "🔴 **여덟째가 이번 판에 새로 넣은 표본**입니다 — 0134 의 실물꼴입니다."
say "   🔵 작은따옴표는 (quote) 로 적었습니다 — 이 파일 안에서 따옴표를 겹치지 않으려고"
say "      그랬고, 잣대가 보는 것은 DROP/TRUNCATE/DELETE FROM 뿐이라 판정이 안 달라집니다."

# 4-ㄴ. 수 세기 — 🔵 **일곱 집을 고리로 돈다** (76-build.sh 의 꼴로 되살렸다)
say ""
say "── 4-ㄴ. 저장소 drizzle/ 을 센다 (.sql 수 == meta/_journal.json 의 idx 수)"
say "🔴 **.sql 과 idx 가 다르면** 목록에 없는 파일이 있다는 뜻이고, drizzle 이 그것을"
say "   **아예 모릅니다**(적용이 0건으로 조용히 끝납니다)."
say "🔴 **「없다」만 재면 번호가 빗나가도 통과합니다** — 반대쪽 「있는가」를 **같은"
say "   줄에서** 함께 셉니다(70번이 그 꼴로 **두 판 연속** 아무것도 안 막았습니다)."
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
  printf '      %-14s .sql %-4s · idx %-4s (기대 %s · %s) · 범위의 drizzle/ 변경 %s줄(기대 %s) · 도는 자리 %s\n' \
    "$RN" "${s:-?}" "${j:-?}" "$MN" "$MN" "${dn:-?}" "$MIG_DIFF_WANT" "$MWHERE"
  printf '      %-14s %s 이 있는가 %s(기대 1) · %s 이 생겼는가 %s(기대 0)\n' \
    "" "$MLAST" "${lastn:-?}" "$MNEXT" "${nx:-?}"
  if [ "${s:-x}" = "$MN" ] && [ "${j:-x}" = "$MN" ] && [ "${dn:-x}" = "$MIG_DIFF_WANT" ] \
     && [ "${lastn:-0}" = "1" ] && [ "${nx:-1}" = "0" ]; then
    MIGCK_OK=$((MIGCK_OK+1))
    ok "$RN 가 ${MN}장 그대로이고 범위가 drizzle/ 을 **0줄 건드렸다** (올릴 것이 없다)"
  else
    bad "$RN 이 .sql ${s:-?} · idx ${j:-?} · 변경 ${dn:-?}줄 · $MLAST ${lastn:-?} · $MNEXT ${nx:-?} 다"
    say "      🔴 이 배포본은 **0건**을 전제로 쓰였습니다. 1 이상이면 그 집의 **도구"
    say "         이미지 안 .sql 기대값**과 운영 DB 기대값이 통째로 달라집니다."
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
  || bad "본 집 ${MIGCK_SEEN} · 맞는 집 ${MIGCK_OK} 다 — ${MIGS_WANT} 을 기대했다. MIGS 표가 깨졌다"
# 🔵 **A/S 가 이번 판에 올릴 장** — 0장이다. 🔴 **고리를 지우지 않았다**(0바퀴를 단언한다).
TN=0; TNSEEN=0
for t in $AS_NEW_MIGS; do
  TNSEEN=$((TNSEEN+1))
  a=$(ls -1 "$ASD/drizzle/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  b=$(ls -1 "$ASD/drizzle/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
  printf '      %-6s .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-0}" "${b:-0}"
  [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && TN=$((TN+1))
done
say "A/S 가 이번 판에 올릴 장 — 본 것 ${TNSEEN} · 짝으로 있는 것 ${TN} (기대 $AS_NEW_MIGS_WANT · $AS_NEW_MIGS_WANT)"
if [ "$TNSEEN" = "$AS_NEW_MIGS_WANT" ] && [ "$TN" = "$AS_NEW_MIGS_WANT" ]; then
  ok "**0장을 다 봤다** (고리가 0바퀴 돌았고 그것이 맞다 — 묶음을 안 만든다)"
  say "      🔴 **고리를 지우지 않았습니다** — 1건이 생기는 날 AS_NEW_MIGS 만 채우면 그대로 돕니다."
else
  bad "A/S 가 올릴 .sql 이 ${TN}/${AS_NEW_MIGS_WANT} 장이다. 이 배포본의 전제가 깨졌다"
  doubt
fi

# 4-ㄷ. 🔴 **장마다** 생김새를 본다 — enum 값을 더하기만 하는가
say ""
say "── 4-ㄷ. 🔵 **새 .sql 의 생김새** — 🔵 이번 판은 **0장**이다 (고리가 0바퀴 돈다)"
say "🔴 **고리 꼴을 한 글자도 안 건드렸습니다** — 71번은 두 장, 74·77번은 한 장이었고"
say "   이번은 0장입니다. 🔴 **「0 이니 빼자」가 아닙니다** — 빼면 1건이 생기는 날"
say "   아무도 다시 안 넣습니다. 🔵 아래가 「0장을 다 봤다」를 값으로 단언합니다."
MIGSHAPE_SEEN=0; MIGSHAPE_OK=0; AVSUM=0; ACSUM=0
for t in $AS_NEW_MIGS; do
  MIGSHAPE_SEEN=$((MIGSHAPE_SEEN+1))
  P=$(ls -1 "$ASD/drizzle/${t}"_*.sql 2>/dev/null | head -1)
  if [ -z "${P:-}" ] || [ ! -f "$P" ]; then
    bad "$t 의 .sql 을 못 찾았다"
    continue
  fi
  REL=${P#"$ASD/"}
  added=$(git -C "$ASD" diff --diff-filter=A --name-only "$(repo_base as)..main" -- drizzle 2>/dev/null | tr -d '\r' | grep -cFx "$REL" || true)
  raw=$(grep -ciE "$DESTRUCTIVE_RE" "$P" 2>/dev/null || true)
  net=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -ciE "$DESTRUCTIVE_RE" || true)
  ct=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -c 'CREATE TABLE' || true)
  ins=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -c 'INSERT INTO' || true)
  upd=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -v 'ON UPDATE' | grep -c 'UPDATE ' || true)
  rn=$(grep -ciE 'RENAME' "$P" 2>/dev/null || true)
  ac=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -c 'ADD COLUMN' || true)
  av=$(grep -v "$SQL_COMMENT_RE" "$P" 2>/dev/null | grep -c 'ADD VALUE' || true)
  en=$(grep -cF "$AS_ENUM_NAME" "$P" 2>/dev/null || true)
  ev=$(grep -cF "$AS_ENUM_VALUE" "$P" 2>/dev/null || true)
  eb=$(grep -cF "$AS_ENUM_BEFORE" "$P" 2>/dev/null || true)
  isnum "${av:-}" && AVSUM=$((AVSUM + av))
  isnum "${ac:-}" && ACSUM=$((ACSUM + ac))
  printf '      %-6s %s\n' "$t" "$REL"
  printf '        새파일 %s · 지우는문장 날것 %s/걷은뒤 %s(기대 %s) · ADD VALUE %s(기대 0) · ADD COLUMN %s(기대 0)\n' \
    "${added:-0}" "${raw:-?}" "${net:-?}" "$MIG_DROP_WANT" "${av:-?}" "${ac:-?}"
  printf '        CREATE TABLE %s(기대 1 이상) · INSERT %s(기대 0) · UPDATE %s(기대 0) · RENAME %s(기대 0)\n' \
    "${ct:-?}" "${ins:-?}" "${upd:-?}" "${rn:-?}"
  printf '        새 표 [%s] %s줄 · 같은 이름 [%s] %s줄 · 부모 표 [%s] %s줄 (셋 다 1 이상이어야 한다)\n' \
    "$AS_ENUM_NAME" "${en:-?}" "$AS_ENUM_VALUE" "${ev:-?}" "$AS_ENUM_BEFORE" "${eb:-?}"
  if [ "${added:-0}" = "1" ] && [ "${net:-x}" = "$MIG_DROP_WANT" ] && [ "${ins:-1}" = "0" ] \
     && [ "${upd:-1}" = "0" ] && [ "${ct:-0}" -ge 1 ] 2>/dev/null && [ "${rn:-1}" = "0" ] \
     && [ "${av:-1}" = "$AS_ADDVALUE_WANT" ] && [ "${ac:-1}" = "$AS_ADDCOL_WANT" ] \
     && [ "${en:-0}" -ge 1 ] 2>/dev/null && [ "${ev:-0}" -ge 1 ] 2>/dev/null && [ "${eb:-0}" -ge 1 ] 2>/dev/null; then
    MIGSHAPE_OK=$((MIGSHAPE_OK+1))
    ok "$t 이 **이번 범위의 새 파일**이고 **표를 만들기만 한다**"
  else
    bad "$t 이 기대와 다르다 — 새파일 ${added:-?} · 지우는문장 ${net:-?} · INSERT ${ins:-?} · UPDATE ${upd:-?} · CREATE TABLE ${ct:-?} · RENAME ${rn:-?} · ADD VALUE ${av:-?} · ADD COLUMN ${ac:-?}"
    say "      🔴 **UPDATE 나 INSERT 가 0 이 아니면 멈추세요** — 같은 트랜잭션에서 새 enum"
    say "         값을 쓰는 판이고, 그러면 **쪼개도 안 넘어갑니다.**"
    say "      🔴 RENAME 이 0 이 아니면 **칸이 둔갑하는 판**입니다 — db:generate 가 TTY"
    say "         없이 물어볼 수 없을 때 「이름 바꾸기」로 답한 판이 그런 꼴로 나옵니다."
    doubt
  fi
done
say "본 장 ${MIGSHAPE_SEEN} · 온전한 장 ${MIGSHAPE_OK} (기대 $AS_NEW_MIGS_WANT · $AS_NEW_MIGS_WANT)"
say "ADD VALUE 합 ${AVSUM} (기대 $AS_ADDVALUE_WANT) · ADD COLUMN 합 ${ACSUM} (기대 $AS_ADDCOL_WANT)"
if [ "$MIGSHAPE_SEEN" = "$AS_NEW_MIGS_WANT" ] && [ "$MIGSHAPE_OK" = "$AS_NEW_MIGS_WANT" ]; then
  if [ "$AS_NEW_MIGS_WANT" = "0" ]; then
    ok "**0장을 다 봤다** (고리가 0바퀴 돌았고 그것이 맞다)"
  else
    ok "그 장을 **다 보고 다 온전했다** (표본이 비지 않았다)"
  fi
else
  bad "본 장 ${MIGSHAPE_SEEN} · 온전한 장 ${MIGSHAPE_OK} 다 — $AS_NEW_MIGS_WANT 을 기대했다"
fi
# 🔴 **두 쪽을 같은 줄에서 센다** — 한쪽만 재면 과녁이 빗나가도 통과한다.
if [ "$AVSUM" = "$AS_ADDVALUE_WANT" ] && [ "$ACSUM" = "$AS_ADDCOL_WANT" ]; then
  ok "ADD VALUE 가 ${AS_ADDVALUE_WANT}개이고 ADD COLUMN 은 ${AS_ADDCOL_WANT}개다 (이 판은 **칸을 안 더한다**)"
else
  note "ADD VALUE ${AVSUM} · ADD COLUMN ${ACSUM} 이다 — $AS_ADDVALUE_WANT · $AS_ADDCOL_WANT 를 기대했다. **사람이 보세요**"
  say "      🔵 ADD COLUMN 이 1 이상이면 **칸이 함께 생기는 판**이라 82-deploy.sh 의"
  say "         NEWCOLS 표에 그 칸을 **더해야** 합니다(71번이 그 꼴이었습니다)."
fi

# 4-ㄹ. 🔵 창 안 여덟 — 묶음을 통째로 갈아 끼우므로 창 안을 다 본다
say ""
say "── 4-ㄹ. 🔵 A/S 창 안 여덟($AS_KEEP_MIGS) — .sql 과 스냅샷이 짝으로 있는가"
say "🔴 **묶음은 drizzle/ 폴더를 통째로 갈아 끼웁니다** — 한 장이라도 스냅샷이"
say "   빠지면 다음 판의 db:generate 가 엉뚱한 차이를 만들어 냅니다."
say "🔵 **이번 판은 묶음을 안 만듭니다** — 그래도 이 절을 **그대로 둡니다**(뒷걸음)."
say "   누가 스냅샷을 지우면 다음에 1건이 생기는 날 그때야 드러납니다."
KEEP_MISS=""
KEEP_SEEN=0
for t in $AS_KEEP_MIGS; do
  KEEP_SEEN=$((KEEP_SEEN+1))
  a=$(ls -1 "$ASD/drizzle/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  b=$(ls -1 "$ASD/drizzle/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
  printf '      %-6s .sql %s · 스냅샷 %s\n' "$t" "${a:-0}" "${b:-0}"
  [ "${a:-0}" -ge 1 ] 2>/dev/null || KEEP_MISS="$KEEP_MISS $t(sql)"
  [ "${b:-0}" -ge 1 ] 2>/dev/null || KEEP_MISS="$KEEP_MISS $t(snapshot)"
done
if [ "$KEEP_SEEN" = "$AS_KEEP_MIGS_WANT" ] && [ -z "${KEEP_MISS:-}" ]; then
  ok "창 안 ${AS_KEEP_MIGS_WANT}장이 .sql 과 스냅샷을 다 갖췄다"
else
  bad "본 것 ${KEEP_SEEN}장 · 빠진 것:${KEEP_MISS:- 없음} (${AS_KEEP_MIGS_WANT}장을 기대했다)"
fi

# 4-ㅁ. 🔵 묶음 — **이번 판은 아예 안 만든다**
say ""
say "── 4-ㅁ. 🔵 **묶음** — 이번 판은 **안 만듭니다**(A/S 의 drizzle/ 이 0줄 바뀌었다)"
say "🔴 **묶음은 A/S 전용입니다** — 그 집만 .sql 이 볼륨에서 돕니다."
say "🔴 **여기서 ✗ 를 내는 자리는 하나입니다** — 산출물 폴더에 **묶음이 남아 있는 것**."
say "   🔵 그것이 있으면 사람이 **보낼 것이 열여섯인 줄 알고** 옛 판을 올립니다"
say "      (쉰여섯째·쉰일곱째가 두 판 연속 그 자리를 밟았습니다)."
say "🔵 [실측 2026-12-03] NAS 의 setup/incoming 에는 일흔셋째가 보낸 **136장**짜리가"
say "   그대로 있습니다 — ${OLD_MIGTAR_SIZE}바이트 · md5 ${OLD_MIGTAR_MD5}."
say "   🔵 **그대로 두는 것이 맞습니다.** 지우지도 덮지도 마세요."
if [ -f "$MIGTAR" ]; then
  msz0=$(stat -c %s "$MIGTAR" 2>/dev/null || wc -c < "$MIGTAR")
  mm50=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  bad "🔴 산출물 폴더에 묶음이 **있다** — ${msz0:-?}바이트 · md5 ${mm50:-?}. 지우세요"
  say "      🔴 두고 보내면 **엉뚱한 판**이 A/S 볼륨을 덮습니다(이번 판은 묶음이 없습니다)."
  say "      → rm \"$MIGTAR\""
  if [ "${mm50:-x}" = "$OLD_MIGTAR_MD5" ]; then
    say "      🔵 **그것은 일흔셋째의 묶음**입니다(136장) — 이미 적용된 그것입니다."
  fi
else
  ok "산출물 폴더에 묶음이 **없다** (🔵 이번 판은 안 만드는 것이 맞다)"
fi

# 4-ㅂ. 🔴 **승인함에는 drizzle/ 폴더 자체가 없어야 한다** (이 절이 이번에 생겼다)
say ""
say "── 4-ㅂ. 🔵 **승인함은 DB 가 없다** — drizzle/ 폴더가 **생기면 ✗**"
say "🔴 **76-build.sh 의 4-ㄹ(RF이슈)을 꼴 그대로 가져왔습니다.** 그 집은 DB 가 없고"
say "   운영 compose 에도 그 집 DB 가 없습니다 — 폴더가 생겼다면 전제가 통째로 바뀐 것입니다."
APD=$(repo_dir approvals)
if [ -d "$APD/drizzle" ]; then
  bad "dss-approvals 에 drizzle/ 폴더가 **생겼다** — DB 가 없는 저장소가 전제였다. 멈추고 알릴 것"
  doubt
else
  ok "dss-approvals 에 drizzle/ 폴더가 없다 (DB 가 없는 저장소 — 전제 그대로)"
fi

say ""
say "🔵 **운영이 지금 들고 있어야 하는 수** — $PROD_MIGS_NOTE"
say "   🔴 **개발 PC 에서는 못 잽니다.** 82-deploy.sh --check 가 DB 에 물어 확인하고,"
say "      어긋나면 **거기서 멈춥니다.** 어긋나면 그것은 **이 배포와 무관한 다른 사고**입니다."
say "   🔴 A/S 는 마이그레이션이 **볼륨**에서 돕니다(/volume1/dss/as-migrations) —"
say "      **이미지 안에는 .sql 이 한 장도 없습니다**(inside_check 가 값으로 잽니다)."
say "      🔵 이번 판은 올릴 것이 0건이라 **볼륨이 $AS_SQL_WANT장 그대로**여야 합니다."
say "   🔴 **옛 폴더(_images-58 … _images-81)의 as-migrations.tar.gz 를 보내지 마세요** —"
say "      그것들은 128·129·131·132·134·135·136장짜리이고, 보내면 **엉뚱한 판이 볼륨을 덮습니다.**"
say "   🔵 **나머지 다섯은 반대입니다** — 재고 28 · 휴가 5 · 게시판 1 · 개선요청 4 · 포털 11 은"
say "      .sql 이 **도구 이미지 안**에서 돕니다(inside_check 가 그 수를 셉니다)."
say "   🔴 **계측기는 또 다릅니다** — 그 집 도구는 drizzle/ 을 **아예 안 담습니다**(0장)."

# ══════════════════════════════════════════════════════════════════════
# ── 5. 🔴 담는 길 · 굽는 까닭 · 소스가 새 코드를 담고 있나 ────────────
# ══════════════════════════════════════════════════════════════════════
step "5. 🔴 담는 길 · 굽는 까닭 · 소스가 새 코드를 담고 있나"

# 5-ㄱ. Dockerfile 이 담는 길
say "── 5-ㄱ. Dockerfile 의 COPY 줄 — 🔴 **집마다 정반대인 줄이 넷이다**"
say "🔴 **drizzle 줄** — A/S 와 계측기는 **no**, 나머지 다섯은 **yes** 입니다."
say "   A/S 는 **볼륨이 정본**이고, 계측기 도구는 그 폴더를 **아예 안 담습니다.**"
say "🔴 **vendor 줄** — A/S·휴가·게시판만 **yes** 입니다(포털·재고·개선요청·계측기는 no)."
say "🔴 **scripts 줄** — **개선요청만 no** 입니다."
say "🔴🔴 **승인함은 꼴이 아예 다릅니다** — tools 스테이지가 **없고** runner 가 public/ 도"
say "   **안 담습니다.** 🔵 그 「없음」 둘을 값으로 잽니다."
say "   🔴 한 줄로 베끼면 둘 중 하나가 **가짜 ✗** 가 됩니다(62-build.sh:34-35 의 경고)."
COPY_SEEN=0
while IFS='|' read -r RK RE WANT MSG; do
  [ -n "${RK:-}" ] || continue
  COPY_SEEN=$((COPY_SEEN+1))
  DF="$(repo_dir "$RK")/Dockerfile"
  if [ ! -f "$DF" ]; then bad "$(repo_name "$RK") 의 Dockerfile 이 없다 ($DF)"; continue; fi
  n=$(grep -cE "$RE" "$DF" 2>/dev/null || true)
  ln=$(grep -nE "$RE" "$DF" 2>/dev/null | head -1 | cut -d: -f1)
  if [ "$WANT" = "yes" ]; then
    if [ "${n:-0}" -ge 1 ] 2>/dev/null; then ok "$MSG (${ln:-?}줄)"
    else bad "$(repo_name "$RK") 의 Dockerfile 에 그 COPY 가 **없다** — $MSG"; doubt; fi
  else
    if [ "${n:-1}" = "0" ]; then ok "$MSG"
    else bad "$(repo_name "$RK") 의 Dockerfile 에 그 COPY 가 **있다**(${ln}줄) — $MSG"; doubt; fi
  fi
done <<ENDCOPY
$(rows_of "$COPYRULES")
ENDCOPY
[ "$COPY_SEEN" = "$COPYRULES_WANT" ] && ok "COPY 규칙 ${COPYRULES_WANT}줄을 다 봤다 (표본이 비지 않았다)" \
  || bad "COPY 규칙을 ${COPY_SEEN}줄만 봤다 — ${COPYRULES_WANT}줄을 기대했다. 표가 깨졌다"

# 5-ㄴ. .dockerignore 가 .next 를 막는가 — **집마다**
say ""
say "── 5-ㄴ. .dockerignore 가 .next 를 막는가 — 막아야 dev 서버를 안 내려도 된다"
DI_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  RK=$(field "$r" 1); RN=$(field "$r" 3)
  DI_SEEN=$((DI_SEEN+1))
  DI="$(repo_dir "$RK")/.dockerignore"
  if [ ! -f "$DI" ]; then bad "$RN 에 .dockerignore 가 없다 — 🔴 호스트의 .next 가 섞여 들어간다"; continue; fi
  n=$(grep -c '^\.next' "$DI" 2>/dev/null || true)
  say "$RN 의 .dockerignore 에 ^.next 줄 ${n:-?}개 (기대 1 이상)"
  [ "${n:-0}" -ge 1 ] 2>/dev/null && ok "$RN .dockerignore 가 .next 를 막는다" \
    || bad "$RN .dockerignore 가 .next 를 **안 막는다** — dev 서버를 내리고 구워야 한다"
done <<ENDDI
$(rows_of "$REPOS")
ENDDI
[ "$DI_SEEN" = "$REPOS_WANT" ] && ok ".dockerignore 를 ${REPOS_WANT}집에서 다 봤다" \
  || bad ".dockerignore 를 ${DI_SEEN}집만 봤다"

# 5-ㄷ. 🔴 **굽는 까닭 ㄱ** — npm 명령 수 (집마다)
say ""
say "── 5-ㄷ. 🔴 굽는 까닭 **ㄱ** — npm 명령이 늘었나 (scripts 블록 안만 센다)"
say "🔴 「안 걸린다」도 **값으로 잽니다.** 바뀌었는데 0 으로 적어 두면 다음 판이"
say "   그 거짓을 근거로 「안 구워도 된다」를 꺼냅니다(41번이 Missing script 로 데였습니다)."
NPM_SEEN=0
while IFS='|' read -r RK WAS NOW; do
  [ -n "${RK:-}" ] || continue
  NPM_SEEN=$((NPM_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  a=$(git -C "$RD" show "$RB:package.json" 2>/dev/null </dev/null | count_scripts)
  b=$(count_scripts < "$RD/package.json")
  say "$RN npm 명령 — 기준 ${a:-?} → 지금 ${b:-?} (적어 둔 값 $WAS → $NOW)"
  if [ "${a:-x}" = "$WAS" ] && [ "${b:-x}" = "$NOW" ]; then
    if [ "$WAS" = "$NOW" ]; then ok "$RN npm 명령이 안 늘었다 — **ㄱ 잣대가 안 걸린다**"
    else ok "$RN npm 명령이 $WAS → $NOW 로 늘었다 — 🔴 **ㄱ 잣대가 걸린다**"; fi
  else
    bad "$RN npm 명령이 ${a:-?} → ${b:-?} 다 — $WAS → $NOW 를 기대했다"
    say "      🔴 늘었으면 **도구를 안 구우면 Missing script** 가 납니다."
    doubt
  fi
  pk=$(git -C "$RD" diff --numstat "$RB..main" -- package.json package-lock.json tsconfig.json drizzle.config.ts 2>/dev/null | wc -l | tr -d ' ')
  say "   $RN 의 의존성·설정 파일 넷 중 바뀐 것 ${pk:-?}장 (기대 0)"
  if [ "${pk:-1}" = "0" ]; then
    ok "$RN 의 의존성·설정 파일이 **한 장도 안 바뀌었다**"
  else
    note "$RN 에서 그 넷 중 ${pk}장이 바뀌었다 — 0을 기대했다. **이미지 크기가 뛸 수 있습니다.** 사람이 보세요"
  fi
done <<ENDNPM
$(rows_of "$NPMCOUNT")
ENDNPM
[ "$NPM_SEEN" = "$NPMCOUNT_WANT" ] && ok "npm 명령 수를 ${NPMCOUNT_WANT}집에서 다 봤다" \
  || bad "npm 명령 수를 ${NPM_SEEN}집만 봤다"
say "🔴 **strict 를 다섯 집에 둔 근거가 위 줄들입니다** — 의존성·설정 파일이 한 장도"
say "   안 바뀌었습니다. 🔵 게시판·계측기·승인함은 **지난 판 tar 가 오래돼** loose 입니다."
say "🔴🔴 **휴가(33→35)와 게시판(10→11)만 ㄱ 잣대가 걸립니다** — 나머지 여섯은 안 걸리고,"
say "   그래도 **ㄴ 잣대**로 굽습니다."
say "   🔵 A/S 는 명령이 **39개**이고 그 안에 **db:preflight 와 check:* 가 있습니다** —"
say "      82-deploy.sh 의 --migrate 가 그 집에서만 **db:preflight 를 돌려 대기 0건**을"
say "      값으로 받는 까닭입니다. 🔴 그 명령이 없는 집(재고 17 · 포털 26 · 휴가 35 · …)에"
say "      그것을 부르면 **Missing script** 로 멈춥니다(41번의 그 실패)."
say "   🔴 **승인함은 명령이 여섯뿐이고 db:migrate 도 없습니다** — 도구 이미지가 없는 까닭입니다."
# 🔵 뒷걸음 — 쉰여덟째가 더한 heic2any 가 그대로 있는가(빠지면 아이폰 사진이 다시 막힌다)
n=$(grep -c '"heic2any"' "$ASD/package.json" 2>/dev/null || true)
say "heic2any (쉰여덟째가 더한 것) — ${n:-?}줄 (기대 1)"
[ "${n:-x}" = "1" ] && ok "heic2any 가 그대로 있다 (뒷걸음친 나무가 아니다)" \
  || bad "heic2any 가 ${n:-?}줄이다 — 1 을 기대했다"

# 5-ㄹ. 🔴 **굽는 까닭 ㄴ·ㄷ·ㄹ**
say ""
say "── 5-ㄹ. 🔴 굽는 까닭 **ㄴ** — tools 가 담는 것 중 바뀐 파일"
say "🔴 **정규식은 표가 아니라 스칼라에서 꺼냅니다**(정규식 안에 | 가 있어 표가 토막납니다)."
say "🔴 **잣대부터 잽니다** — 정규식이 깨져 있으면 아래 수가 통째로 거짓이 됩니다."
AS_LIST=$(git -C "$ASD" diff --name-only "$(repo_base as)..main" 2>/dev/null | tr -d '\r')
# 🔴🔴 **81번은 여기가 「case 로 미리 담아 둔 목록」이었다**(as) · LEAVE_LIST) —
#    그 꼴이면 집이 늘 때마다 **두 자리를 고쳐야** 하고, 한쪽을 빠뜨리면 그 집의 수가
#    조용히 **0** 이 된다(81번에는 쓰이지 않는 leave) 가지가 그대로 남아 있었다).
#    🔵 그래서 76-build.sh 처럼 **고리 안에서 그때그때 git 으로 뽑는다.**
#    🔵 AS_LIST 는 아래 ㄷ·ㄹ 절과 5-ㅁ 이 다시 쓰므로 **위에서 한 번 더 잡아 둔다.**
PAY_SEEN=0; PAY_OK=0
while IFS='|' read -r RK WANT; do
  [ -n "${RK:-}" ] || continue
  PAY_SEEN=$((PAY_SEEN+1))
  RN=$(repo_name "$RK")
  # 🔴 **정규식은 표가 아니라 스칼라에서 꺼낸다**(그 까닭은 표 주석에).
  RE=$(payload_re "$RK")
  if [ -z "${RE:-}" ]; then
    bad "$RN 의 담기는 길 정규식을 못 꺼냈다 — payload_re 에 그 열쇠가 없다"
    continue
  fi
  # 🔴 **잣대부터 잰다** — 정규식이 깨져 있으면 아래 수가 통째로 거짓이 된다.
  #    [실측 2026-11-25] 처음 판은 여기가 없어서 깨진 정규식이 ⚠️ 로만 새어 나왔다.
  ph=$(printf '%s\n' "$PAYLOAD_PROBE_HIT" | grep -cE "$RE" 2>/dev/null || true)
  pm=$(printf '%s\n' "$PAYLOAD_PROBE_MISS" | grep -cE "$RE" 2>/dev/null || true)
  say "$RN 잣대 표본 — [$PAYLOAD_PROBE_HIT] ${ph:-?}(기대 1) · [$PAYLOAD_PROBE_MISS] ${pm:-?}(기대 0)"
  if [ "${ph:-x}" = "1" ] && [ "${pm:-x}" = "0" ]; then
    ok "$RN 의 담기는 길 정규식이 **살아 있다** (아래 수를 믿을 수 있다)"
  else
    bad "$RN 의 정규식이 **깨졌다** — 표본이 ${ph:-?}·${pm:-?} 다 (1·0 을 기대했다)"
    say "      🔴 grep 이 Unmatched ( 로 죽으면 아래 수가 **?** 가 됩니다 — 그 꼴을"
    say "         이 줄이 먼저 잡습니다(2026-11-25 에 실제로 그 일이 있었습니다)."
    doubt
    continue
  fi
  L=$(git -C "$(repo_dir "$RK")" diff --name-only "$(repo_base "$RK")..main" 2>/dev/null | tr -d '\r')
  all=$(printf '%s\n' "$L" | grep -c . || true)
  pay=$(printf '%s\n' "$L" | grep -cE "$RE" || true)
  if [ "$RK" = "approvals" ]; then
    say "$RN — **앱 이미지**가 담는 것 중 바뀐 파일 ${pay:-?} / ${all:-?} 장 (적어 둔 값 $WANT · 🔵 도구가 없는 집이다)"
  else
    say "$RN — tools 가 담는 것 중 바뀐 파일 ${pay:-?} / ${all:-?} 장 (적어 둔 값 $WANT)"
  fi
  if [ "${pay:-x}" = "$WANT" ]; then
    PAY_OK=$((PAY_OK+1))
    if [ "${pay:-0}" -ge 1 ] 2>/dev/null; then
      ok "🔴 $RN 의 **ㄴ 잣대가 걸린다** — ${pay}장이 이미지 안으로 들어간다"
    else
      ok "$RN 의 ㄴ 잣대가 안 걸린다 (담기는 것 중 바뀐 것이 0장이다)"
    fi
  else
    note "$RN 의 ㄴ 수가 ${pay:-?} 다 — $WANT 을 기대했다. **사람이 보세요**"
    say "      🔵 커밋이 하나 더 밀렸으면 여기가 먼저 어긋납니다(2절의 ⚠️ 와 짝입니다)."
  fi
done <<ENDPAY
$(rows_of "$TOOLS_PAYLOAD")
ENDPAY
say "본 집 ${PAY_SEEN} · 맞는 집 ${PAY_OK} (기대 $TOOLS_PAYLOAD_WANT · $TOOLS_PAYLOAD_WANT)"
[ "$PAY_SEEN" = "$TOOLS_PAYLOAD_WANT" ] && ok "ㄴ 잣대를 ${TOOLS_PAYLOAD_WANT}집에서 다 봤다" \
  || bad "ㄴ 잣대를 ${PAY_SEEN}집만 봤다 — ${TOOLS_PAYLOAD_WANT}집을 기대했다"
say "🔴🔴 **빠지는 것을 결함으로 읽지 마세요** — 집마다 담기는 길이 다릅니다:"
say "   · **A/S 는 drizzle/ 을 안 담습니다**(5-ㄱ 의 as|drizzle|no) — 볼륨이 정본입니다."
say "     🔵 이번 판은 그 폴더가 **0줄** 바뀌어 빠질 것도 없습니다."
say "   · **휴가의 docs/ 2장**(새 HTML)은 어느 COPY 에도 안 걸립니다 — 24 중 22 입니다."
say "   · **개선요청의 scripts/test-lists/unit.txt 1장**은 그 집이 scripts/ 를 **안 담아**"
say "     빠집니다 — 9 중 8 입니다. 🔴 그래도 **그 등록은 5-ㅇ 이 작업본에서 잽니다.**"
say "   · **게시판 tests/ 2장 · 재고 tests/ 1장 · 승인함 tests/ 1장**도 안 담깁니다."
say "   🔵 73번에는 **재고의 「39 중 26」**(tests/ 12장과 API.md 를 .dockerignore 가"
say "      막는다)이 함께 적혀 있었습니다 — 되살릴 때 69번의 그 글도 함께 보세요."

say ""
say "ㄷ) 🔵 **도구의 import 닫힘** — 🔴 **이번 판에도 안 걸린다.** 잣대만 재 둔다"
say "🔴 **그래도 절을 빼지 않습니다** — 빼면 다음 판이 「ㄷ 는 원래 없는 절」로 읽고,"
say "   그 둘이 옛 몸통으로 도는 사고를 아무도 못 잡습니다."
IMP_SEEN=0; IMP_OK=0
tn=$(printf '%s\n' "$AS_LIST" | grep -cFx "$TOOL_IMPORT_TARGET" || true)
say "바뀐 목록에 $TOOL_IMPORT_TARGET 이 ${tn:-?}줄 (기대 $TOOL_IMPORT_TARGET_WANT)"
if [ "${tn:-x}" = "$TOOL_IMPORT_TARGET_WANT" ]; then
  ok "그 모듈이 **이번 범위에 ${TOOL_IMPORT_TARGET_WANT}줄이다** — ㄷ 잣대는 안 걸린다"
else
  note "그 모듈이 바뀐 목록에 ${tn:-?}줄이다 — $TOOL_IMPORT_TARGET_WANT 을 기대했다. **사람이 보세요**"
  say "      🔵 1 이면 ㄷ 가 되살아난 것이라 **굽는 까닭이 하나 더 는 것**입니다 —"
  say "         그래서 ⚠️ 로만 셉니다(막을 일이 아닙니다)."
fi
while IFS='|' read -r F IMP; do
  [ -n "${F:-}" ] || continue
  IMP_SEEN=$((IMP_SEEN+1))
  if [ ! -f "$ASD/$F" ]; then bad "$F 가 없다 — 표가 틀렸다"; continue; fi
  n=$(grep -cF -- "$IMP" "$ASD/$F" 2>/dev/null || true)
  printf '      %-48s [%s] %s줄\n' "$F" "$IMP" "${n:-?}"
  if [ "${n:-0}" -ge 1 ] 2>/dev/null; then IMP_OK=$((IMP_OK+1))
  else bad "$F 가 그 모듈을 안 부른다 — 표가 틀렸다"; fi
done <<ENDIMP
$(rows_of "$TOOL_IMPORTERS")
ENDIMP
say "본 것 ${IMP_SEEN} · 부르는 것 ${IMP_OK} (기대 $TOOL_IMPORTERS_WANT · $TOOL_IMPORTERS_WANT)"
if [ "$IMP_SEEN" = "$TOOL_IMPORTERS_WANT" ] && [ "$IMP_OK" = "$TOOL_IMPORTERS_WANT" ]; then
  ok "ㄷ 잣대가 **살아 있다** — 도구 스크립트 ${IMP_OK}장이 아직 그 모듈을 부른다"
else
  bad "본 것 ${IMP_SEEN} · 부르는 것 ${IMP_OK} 다 — ${TOOL_IMPORTERS_WANT} 을 기대했다"
  doubt
fi

say ""
say "ㄹ) 🔵 **공용 스키마(vendor/*)가 움직였나** — 🔵 **이번에는 안 걸린다**"
say "   🔵 3-ㄴ 과 **같은 값을 여기서 다시 셉니다** — 3절은 「포인터가 움직였는가」를,"
say "      여기는 「**굽는 까닭이 되는가**」를 말합니다. 뜻이 다르면 질의도 따로 두는"
say "      것이 이 저장소의 규율입니다. 🔴 **절을 빼지 않았습니다.**"
ven0=$(printf '%s\n' "$AS_LIST" | grep -cE '^(vendor/|\.gitmodules)' || true)
say "   A/S 의 vendor/ · .gitmodules ${ven0:-?}줄 (기대 $CH_VENDOR)"
if [ "${ven0:-x}" = "$CH_VENDOR" ]; then
  if [ "${ven0:-0}" -ge 1 ] 2>/dev/null; then
    ok "🔴 **ㄹ 잣대가 걸린다** — 공용 스키마가 움직였다"
    say "      🔴 **도구를 안 구우면 옛 스키마로 db:migrate 를 돌리게 됩니다.**"
  else
    ok "ㄹ 잣대가 **안 걸린다** (공용 스키마가 안 움직였다 — 73·76번과 같다)"
    say "      🔵 그래도 **도구는 일곱 집에서 다 굽습니다** — ㄴ 하나로 충분합니다."
    say "      🔵 그리고 **되감기지 않았는지**는 3-ㄱ 이 따로 쟀습니다."
  fi
else
  bad "A/S 의 vendor/ 변경이 ${ven0:-?}줄이다 — $CH_VENDOR 을 기대했다"
  doubt
fi
say "   그 핀이 origin 에 올라가 있나: ${CORE_ORIGIN_OK:-0} (기대 1 — 3-ㄴ 에서 쟀다)"
[ "${CORE_ORIGIN_OK:-0}" = "1" ] && ok "지금 핀의 커밋이 **origin 에도 있다** (다른 PC 가 같은 이미지를 만들 수 있다)" \
  || bad "그 커밋이 origin 에 없다 — **이 PC 에서만 되는 이미지가 된다.** 3-ㄴ 을 보세요"
say ""
say "ㅁ) 🔵 **마이그레이션이 0건이다** — 4절이 값으로 쟀다(여덟 집 전부)"
say "   🔵 **그래서 이 파일은 묶음을 안 만듭니다.** 🔴 **절은 그대로 둡니다**(셋째"
say "      산출물 · migtar_inside · --verify 의 묶음 절) — 1건이 생기는 날"
say "      **AS_NEW_MIGS 만 채우면** 그 한 벌이 다시 돕니다."
say "   🔴 A/S tools 가 drizzle/ 을 **안 담는다**는 사실은 그대로입니다(5-ㄱ) —"
say "      운영에서는 /app/drizzle 에 **볼륨**이 붙고, 새 .sql 은 **묶음으로만** 갑니다."
say "      🔴 **안 보내면 db:migrate 가 0건으로 조용히 끝나고 겉으로는 성공으로 보입니다**"
say "         (31·39번이 겪었습니다). 🔵 이번 판은 보낼 것이 애초에 없습니다."
say "   🔵 **나머지 다섯은 그 반대입니다** — .sql 이 **도구 이미지 안에** 구워져 갑니다."
say "      거기 마이그레이션이 생기는 판에서는 **묶음이 아니라 도구 태그**를 올립니다."
say ""
say "🔴 **결론: 열다섯을 굽는다. 묶음은 안 만든다.** 집마다 까닭이 다릅니다:"
say "   · A/S       — **ㄴ(14장)**. ㄱ(39→39) · ㄷ(import) · ㄹ(공용 스키마)은 안 걸린다"
say "   · 재고      — **ㄴ(4장)**"
say "   · 휴가      — **ㄱ(33→35)과 ㄴ(22장)** 둘 다 걸린다"
say "   · 게시판    — **ㄱ(10→11)과 ㄴ(5장)** 둘 다 걸린다"
say "   · 개선요청  — **ㄴ(8장)**"
say "   · 계측기    — **ㄴ(5장)**"
say "   · 포털      — **ㄴ(9장)**"
say "   · 승인함    — 🔵 **도구 이미지가 없다**(tools 스테이지가 없는 집이다)"
say "   🔴 **도구를 꼭 굽습니다** — src/ 가 도구 이미지 안으로 들어가고, 그 안에서"
say "      db:preflight·db:migrate·check:* 가 **그 소스로** 돕니다. 안 구우면 운영의"
say "      도구가 **옛 몸통**으로 돕니다."
say "   🔵 반대 방향의 사고도 이 저장소에 적혀 있습니다 — 「마이그레이션 0건이니"
say "      도구는 안 굽는다」가 틀려 비상구 둘을 못 올린 적이 있고, 이튿날에는"
say "      거꾸로 「명령이 늘어난 것」을 놓쳐 Missing script 가 났습니다."

# 5-ㅁ. 바뀐 파일 수
say ""
say "── 5-ㅁ. 바뀐 파일 수 (🔴 2절의 ⚠️ 와 짝인 자리다)"
CH_SEEN=0
while IFS='|' read -r RK WALL WSRC WSCR WDRZ WVEN WNEW WDEL WPAR WBRK WTST; do
  [ -n "${RK:-}" ] || continue
  CH_SEEN=$((CH_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  # 🔴🔴 **81번은 여기가 case 였다**(as 하나만 담고 나머지는 빈 글자) — 집이 늘면
  #    그 case 를 함께 고쳐야 하고, 안 고치면 그 집의 수가 **전부 0** 으로 나와
  #    ⚠️ 가 쏟아진다. 🔵 76-build.sh 처럼 **고리 안에서 git 으로 뽑는다.**
  L=$(git -C "$RD" diff --name-only "$RB..main" 2>/dev/null | tr -d '\r')
  all=$(printf '%s\n' "$L" | grep -c . || true)
  src=$(printf '%s\n' "$L" | grep -c '^src/' || true)
  scr=$(printf '%s\n' "$L" | grep -c '^scripts/' || true)
  drz=$(printf '%s\n' "$L" | grep -c '^drizzle/' || true)
  ven=$(printf '%s\n' "$L" | grep -cE '^(vendor/|\.gitmodules)' || true)
  par=$(printf '%s\n' "$L" | grep -cF '(' || true)
  brk=$(printf '%s\n' "$L" | grep -cF '[' || true)
  tst=$(printf '%s\n' "$L" | grep -cE '\.test\.tsx?$' || true)
  new=$(git -C "$RD" diff --diff-filter=A --name-only "$RB..main" 2>/dev/null | grep -c . || true)
  del=$(git -C "$RD" diff --diff-filter=D --name-only "$RB..main" 2>/dev/null | grep -c . || true)
  printf '      %-10s 전체 %-4s src %-4s scripts %-3s drizzle %-3s vendor %-2s 새 %-3s 지움 %-2s 괄호 %-2s 대괄호 %-2s 시험 %s\n' \
    "$RN" "${all:-?}" "${src:-?}" "${scr:-?}" "${drz:-?}" "${ven:-?}" "${new:-?}" "${del:-?}" "${par:-?}" "${brk:-?}" "${tst:-?}"
  printf '      %-10s (적어 둔 값) %-4s     %-4s         %-3s         %-3s        %-2s    %-3s      %-2s      %-2s        %-2s      %s\n' \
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
  || bad "바뀐 파일 수를 ${CH_SEEN}집만 봤다"
say "🔵 **이번 범위에는 괄호가 든 경로가 열둘이고 대괄호가 하나입니다**(여덟 집 합):"
GLB_PAR=0; GLB_BRK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  RK=$(field "$r" 1); RD=$(repo_dir "$RK"); RB=$(repo_base "$RK")
  L=$(git -C "$RD" diff --name-only "$RB..main" 2>/dev/null | tr -d '\r')
  p=$(printf '%s\n' "$L" | grep -cF '(' || true); b2=$(printf '%s\n' "$L" | grep -cF '[' || true)
  isnum "${p:-}" && GLB_PAR=$((GLB_PAR + p))
  isnum "${b2:-}" && GLB_BRK=$((GLB_BRK + b2))
  printf '%s\n' "$L" | grep -F '(' | sed "s|^|        $(repo_name "$RK") |"
  printf '%s\n' "$L" | grep -F '[' | sed "s|^|        $(repo_name "$RK") |"
done <<ENDGLB
$(rows_of "$REPOS")
ENDGLB
say "   괄호 합 ${GLB_PAR} (기대 12) · 대괄호 합 ${GLB_BRK} (기대 1)"
if [ "$GLB_PAR" = "12" ] && [ "$GLB_BRK" = "1" ]; then
  ok "괄호 12 · 대괄호 1 — 적어 둔 것과 같다 (글롭 잣대를 어디에 둘지가 이 수에서 나온다)"
else
  note "괄호 ${GLB_PAR} · 대괄호 ${GLB_BRK} 다 — 12 · 1 을 기대했다. 사람이 보세요"
fi
say "   🔴 **그 셈을 빼지 않았습니다** — 67번이 0 이었는데 안 빼서 68번의 [id] 를"
say "      잡았습니다. 🔵 **이번에는 도구 표식의 과녁 일곱 중 여섯이 괄호가 든 경로**라"
say "      그 길이 끊기면 **표식 쪽에서 먼저** missing 으로 떨어집니다."
say "   🔴🔴 **시험 목록 파일에서는 대괄호를 별표로 적습니다** — A/S 목록에 그 실물이"
say "      하나 있습니다(5-ㅇ 이 두 꼴을 갈라서 잽니다). 이미지 안에서 [ -f ] 로 묻는"
say "      자리와는 **꼴이 다릅니다.**"
say "   🔵 목록을 넘기는 길은 here 문서 + grep -Fx 로만 썼고 컨테이너 안에서는"
say "      set -f 로 글롭을 끕니다."

# 5-ㅂ. 🔴 표식 — 소스에서 먼저 센다
say ""
say "── 5-ㅂ. 🔴 표식 — **소스에서 먼저 센다** (기능 0→N · 뒷걸음 N→N · 곁들이는 찍기만)"
say "🔵 **이번 기능 표식은 열다섯이고 열넷이 ASCII 문자열 리터럴**입니다 — 요청 머리말"
say "   이름(x-…-return-to) · 브라우저 머리말 이름(sec-fetch-mode) · 쿠키 이름"
say "   (dss_logout_reauth). minify 는 문자열 **내용**을 안 바꿉니다."
say "🔴🔴 **열다섯째는 한글입니다 — 휴가의 [제헌절]**(공휴일 표의 값 리터럴)."
say "   🔴 첫 --go 에서는 그 자리에 **[kr-holidays]** 를 썼는데 **번들에 0** 이었습니다 —"
say "      그 글자는 소스에서 **import 경로 하나와 주석 넷**뿐이고, 웹팩이 **경로를**"
say "      **모듈 번호로 바꾸고 주석을 지웁니다.** 🔵 그때도 **기능은 담겨 있었습니다**"
say "      (같은 이미지에서 [제헌절] 1 · [설날] 2 · [대체공휴일] 1 · [성탄절] 1)."
say "   🔴 **그래서 규칙을 값으로 적어 둡니다 —**"
say "      🔵 **남는 것**: 화면·값으로 쓰이는 문자열 리터럴 · DB 표 이름 · 권한 열쇠 ·"
say "         머리말 이름 · 쿠키 이름"
say "      🔴 **안 남는 것**: 모듈 경로(import) · **주석** · 지역 변수 이름 · export 이름"
say "      🔴 표식을 고를 때 **「소스에 몇 줄 있나」만 세지 마세요** — **주석인지 코드인지**"
say "         가려야 합니다. 이번 판의 첫 --go 에서 난 ✗ 둘이 전부 그것이었습니다."
say "🔴 **81번과 거의 뒤집혔습니다** — 거기는 기능이 전부 한글이고 ASCII 가 대조였습니다."
say "   🔵 이번엔 **기능 열넷이 ASCII** 이고 한글은 **[제헌절] 하나와 뒷걸음**입니다."
say "      🔴 그래서 1-ㄷ 이 ✗ 면 **[제헌절] 과 한글 뒷걸음이 한꺼번에 0** 이 됩니다 —"
say "      그때는 **이미지가 아니라 검사가 깨진 것**입니다."
say "🔴 **export 이름과 함수 이름은 곁들이로만 둡니다** — 웹팩이 production 에서 줄입니다"
say "   (mangleExports). isScreenRequest 가 바로 그 꼴이라 **판정에 안 씁니다.**"
say "🔴 **아래 수는 전부 소스에서 센 값입니다** — 번들 수는 --go 가 처음 찍습니다."
MK_SEEN=0; MK_FEAT=0; MK_KEEP=0; MK_SIDE=0
while IFS='|' read -r RK KIND MK NOTE1; do
  [ -n "${RK:-}" ] || continue
  MK_SEEN=$((MK_SEEN+1))
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  a=$(mark_was "$RD" "$RB" "$MK"); b=$(mark_now "$RD" "$MK")
  printf '      %-10s %-7s %-44s 기준 %-4s → 지금 %-4s  (%s)\n' "$RN" "$KIND" "[$MK]" "${a:-?}" "${b:-?}" "$NOTE1"
  case "$KIND" in
    feature)
      MK_FEAT=$((MK_FEAT+1))
      if [ "${a:-x}" = "0" ] && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
        ok "$RN 기능 표식 [$MK] 이 **이번 판에만 있다**"
      else
        bad "$RN 기능 표식 [$MK] 이 기준 ${a:-?} → 지금 ${b:-?} 다 — 0 → 1 이상을 기대했다"
        say "      🔴 기준판에도 있으면 그 표식은 **아무것도 안 가릅니다.**"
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
say "본 표식 ${MK_SEEN} (기대 $MARKS_WANT) · 기능 ${MK_FEAT}(기대 $MARKS_FEATURE_WANT) · 뒷걸음 ${MK_KEEP}(기대 $MARKS_KEEP_WANT) · 곁들이 ${MK_SIDE}(기대 $MARKS_SIDE_WANT)"
if [ "$MK_SEEN" = "$MARKS_WANT" ] && [ "$MK_FEAT" = "$MARKS_FEATURE_WANT" ] \
   && [ "$MK_KEEP" = "$MARKS_KEEP_WANT" ] && [ "$MK_SIDE" = "$MARKS_SIDE_WANT" ]; then
  ok "표식 ${MARKS_WANT}개를 갈래별로 다 봤다 (표본이 비지 않았다)"
else
  bad "표식 수가 어긋난다 — APPMARKS 표가 깨졌다"
fi
# 🔴🔴 **MARKS_JUDGE 표가 여덟 줄인가** — 한 집이 빠지면 inside_check 의 기대값이
#    **빈 글자**가 되어 그 집의 번들 표식이 **아무 검사도 안 받는다.**
#    🔵 그 자리에서 ✗ 를 내게도 해 두었지만, **굽기 전에** 여기서 먼저 잡는다.
MJ_SEEN=0; MJ_SUM=0
while IFS='|' read -r JK JN; do
  [ -n "${JK:-}" ] || continue
  MJ_SEEN=$((MJ_SEEN+1))
  isnum "${JN:-}" && MJ_SUM=$((MJ_SUM + JN))
  # 🔴 표의 수와 **APPMARKS 에서 실제로 센 수**가 같은가 — 손으로 두 번 적은 값이다.
  f=$(rows_of "$APPMARKS" | grep -c "^${JK}|feature|" || true)
  k=$(rows_of "$APPMARKS" | grep -c "^${JK}|keep|" || true)
  s=$((f + k))
  printf '      %-14s 판정에 쓰는 표식 — 표 %s · APPMARKS 실측 %s (기능 %s + 뒷걸음 %s)\n' "$JK" "$JN" "$s" "$f" "$k"
  [ "$s" = "$JN" ] || bad "MARKS_JUDGE 의 [$JK] 가 $JN 인데 APPMARKS 에는 ${s}개다 — 두 표가 어긋난다"
done <<ENDMJ
$(rows_of "$MARKS_JUDGE")
ENDMJ
say "MARKS_JUDGE 줄 수 ${MJ_SEEN} (기대 $MARKS_JUDGE_WANT) · 합 ${MJ_SUM} (기대 $((MARKS_FEATURE_WANT + MARKS_KEEP_WANT)))"
if [ "$MJ_SEEN" = "$MARKS_JUDGE_WANT" ] && [ "$MJ_SUM" = "$((MARKS_FEATURE_WANT + MARKS_KEEP_WANT))" ]; then
  ok "MARKS_JUDGE 가 ${MARKS_JUDGE_WANT}줄이고 합이 기능+뒷걸음과 같다 (빠진 집이 없다)"
else
  bad "MARKS_JUDGE 가 ${MJ_SEEN}줄 · 합 ${MJ_SUM} 이다 — ${MARKS_JUDGE_WANT}줄 · $((MARKS_FEATURE_WANT + MARKS_KEEP_WANT)) 를 기대했다"
  doubt
fi
say "🔵 뒷걸음 표식이 **마흔여섯**인 까닭: 지난 판들이 올린 글자를 하나씩 잡고 있습니다 —"
say "   **하나도 빼지 마세요.** 🔵 A/S 가 스물여덟이고 나머지 일곱 집이 열여덟입니다."
say "🔴🔴 **81번의 기능 표식 넷이 뒷걸음으로 내려왔습니다** — [담을 것 없음] ·"
say "   [전부 담음] · [이 장비의 과거 이력] · [처음 들어오는 장비입니다]. 사흘 전에"
say "   올라가 오늘은 「있다」가 아무것도 안 가르므로 **뒷걸음으로 내렸습니다.**"
say "   🔴 **지우지 않았습니다** — 지우면 그 기능이 사라진 날 아무도 못 잡습니다."
say "🔴 뒷걸음에 **한글이 많습니다** — A/S 의 지난 판 글자들 · 포털의 [휴가/외근 관리] ·"
say "   휴가의 [DSS 휴가/외근 관리] · 게시판의 [첨부파일]·[작성자] · 승인함의 [승인함]."
say "   🔴 71번이 그 자리에서 데었습니다 — ASCII 로 쓰려고 같은 커밋의"
say "      part.drawingNo, part.note 를 골랐는데, 그것은 70번의 **도구 이미지용**"
say "      표식이라 **번들에서 0/0** 이었습니다(part 가 지역 이름이라 minify 가"
say "      갈아 치웁니다). [실측 2026-11-25 · dss-as:6.2]"
say "   🔵 한글이 경계를 건너가는지는 **1-ㄷ 절이 바이트로** 쟀습니다(이번엔 **열다섯**)."

# 5-ㅅ. 🔴 도구 이미지용 표식 — **여덟 (일곱 집을 다 가린다)**
say ""
say "── 5-ㅅ. 🔴 **도구 이미지용 표식 여덟** — 일곱 집을 다 가린다 · 소스에서 먼저 센다"
say "🔴 도구에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탑니다 — 번들에서"
say "   「없다」가 「코드가 없다」와 같은 말이 아니므로 **여기서 한 번 더** 가릅니다."
say "🔴 **기준에 0줄이었다는 것도 git 에서 직접 셉니다**(적어 둔 값을 안 믿습니다)."
say "🔴 **과녁 여덟 다 기준판에도 있던 파일**입니다 — 새로 생긴 파일을 과녁으로 삼으면"
say "   「기준 0줄」이 **파일이 없어서 0** 인 것이라 아무것도 안 가릅니다."
say "   🔵 그래서 이번에 생긴 새 파일들은 과녁으로 안 쓰고 **짝**으로 둡니다(아래)."
say "🔵 **과녁 일곱 중 여섯이 괄호가 든 경로**((app)·(internal))라 이미지 안에서"
say "   **글롭 잣대를 겸합니다** — 길이 끊기면 그 여섯이 먼저 missing 으로 떨어집니다."
say "🔴🔴 **포털만 둘입니다** — 쿠키를 **심는 쪽**(api/kakao/start)과 그것을 읽어"
say "   prompt 를 붙이는 **쪽**(lib/kakao/client)을 둘 다 묻습니다. 한쪽만 재면"
say "   「반쪽만 담긴 판」을 못 가릅니다."
say "🔴🔴 **승인함은 이 표에 없습니다** — 도구 이미지가 **없는 집**입니다. 그 집의 판정은"
say "   **앱 번들의 ASCII 기능 표식 둘**이 맡습니다. 🔴 「빠뜨린 것」이 아닙니다."
TM_SEEN=0
while IFS='|' read -r TK MK FILE WAS_WANT NOW_WANT; do
  [ -n "${TK:-}" ] || continue
  TM_SEEN=$((TM_SEEN+1))
  RK=$(repo_key_of "$TK")
  RD=$(repo_dir "$RK"); RN=$(repo_name "$RK"); RB=$(repo_base "$RK")
  if [ ! -f "$RD/$FILE" ]; then bad "$RN — $FILE 이 없다 (표식을 둘 자리가 없다)"; continue; fi
  # 🔴 **과녁 파일이 기준판에도 있었는가** — 없었으면 「기준 0줄」이 공짜 ✓ 다.
  if git -C "$RD" cat-file -e "$RB:$FILE" 2>/dev/null; then
    ok "$RN 의 과녁 파일이 **기준판에도 있었다** (「기준 0줄」이 공짜 ✓ 가 아니다)"
  else
    bad "$RN 의 과녁 파일이 기준판에 **없었다** — 그러면 기준 0줄은 아무것도 안 가른다"
    say "      🔴 기준판에도 있던 파일을 과녁으로 고르세요."
    doubt
  fi
  was=$(git -C "$RD" show "$RB:$FILE" 2>/dev/null </dev/null | grep -cF -- "$MK" || true)
  n=$(grep -cF -- "$MK" "$RD/$FILE" 2>/dev/null || true)
  say "$RN [$MK] in $FILE — 기준 ${was:-?}줄 → 지금 ${n:-?}줄 (기대 $WAS_WANT → $NOW_WANT)"
  if [ "${was:-x}" = "$WAS_WANT" ]; then
    ok "$RN 의 그 파일 안에서는 기준판에 **${WAS_WANT}줄**이었다 (이 표식이 판을 **가른다**)"
  else
    bad "$RN 의 기준판 그 파일에 그 글자가 ${was:-?}줄 있다 — $WAS_WANT 을 기대했다"
    say "      🔴 0 이 아니면 그 표식은 **이 판을 안 가릅니다.** 다른 글자를 고르세요."
    doubt
  fi
  if [ "${n:-x}" = "$NOW_WANT" ]; then ok "$RN 의 도구 표식이 그 파일에 ${n}줄 있다"
  elif [ "${n:-0}" -ge 1 ] 2>/dev/null; then note "$RN 에서 그 글자가 ${n}줄이다 — $NOW_WANT 을 기대했다. 사람이 보세요"
  else bad "$RN 의 도구 표식이 그 파일에 **없다** — 표가 틀렸다"; fi
done <<ENDTM
$(rows_of "$TOOLMARKS")
ENDTM
[ "$TM_SEEN" = "$TOOLMARKS_WANT" ] && ok "도구 표식 ${TOOLMARKS_WANT}개를 다 봤다 (세 갈래를 다 가렸다)" \
  || bad "도구 표식을 ${TM_SEEN}개만 봤다 — ${TOOLMARKS_WANT}개를 기대했다. TOOLMARKS 표가 깨졌다"
# 🔴 그 표식이 가리키는 **짝 파일**이 작업본에 있는가
TP_SEEN=0
while IFS='|' read -r TK PF; do
  [ -n "${TK:-}" ] || continue
  TP_SEEN=$((TP_SEEN+1))
  RD=$(repo_dir "$(repo_key_of "$TK")")
  if [ -f "$RD/$PF" ]; then ok "짝 파일이 작업본에 있다 ($PF)"
  else bad "$PF 이 작업본에 **없다** — 화면이 import 에서 죽는다"; fi
done <<ENDTP
$(rows_of "$TOOLMARK_PAIRS")
ENDTP
[ "$TP_SEEN" = "$TOOLMARK_PAIRS_WANT" ] && ok "짝 파일 ${TOOLMARK_PAIRS_WANT}장을 다 봤다" \
  || bad "짝 파일을 ${TP_SEEN}장만 봤다 — ${TOOLMARK_PAIRS_WANT}장을 기대했다"
say "🔵 **짝 파일 ${TOOLMARK_PAIRS_WANT}장은 전부 이번에 생긴 새 파일**입니다 — 과녁(옛 파일)이 「새 글자가"
say "   들어왔는가」를 재고, 짝이 「**새 파일이 담겼는가**」를 잽니다. 🔴 새 파일이"
say "   빠지면 도구와 앱이 **import 에서 죽습니다.**"
say "   🔵 **tests/ 와 docs/ 는 일부러 뺐습니다** — 도구 이미지가 그 폴더를 안 담아"
say "      「없다」가 결함인지 정상인지 이 표로는 못 가릅니다."
say "   🔵 **개선요청은 scripts/ 를 안 담아** 그 집 짝이 src/ 둘뿐이고, **승인함은"
say "      도구가 없어** 줄이 아예 없습니다. 🔴 그 집의 새 파일 셋은 **앱 번들의"
say "      기능 표식 둘**이 대신 가립니다."
# 🔴🔴 **지운 파일이 작업본에서도 사라졌는가** — 이 절이 이번에 생겼다(73번은 지운
#    파일이 0장이라 없었다). 🔵 **같은 줄에서 반대쪽도 센다** — 대신 선 파일은 있어야 한다.
say ""
say "   🔵 **이번 판은 지운 파일이 0장입니다**(여덟 집 전부) — 아래는 **뒷걸음**입니다:"
say "      일흔셋째가 지운 둘이 **되살아나지 않았는가**(되살아났으면 옛 소스를 구운 것)."
TG_SEEN=0; TG_OK=0
while IFS='|' read -r TK GF RF; do
  [ -n "${TK:-}" ] || continue
  TG_SEEN=$((TG_SEEN+1))
  RD=$(repo_dir "$(repo_key_of "$TK")")
  g=no; [ -f "$RD/$GF" ] && g=yes
  r2=no; [ -f "$RD/$RF" ] && r2=yes
  printf '      지운 것 [%s] %s (기대 no) · 대신 선 것 [%s] %s (기대 yes)\n' "$GF" "$g" "$RF" "$r2"
  if [ "$g" = "no" ] && [ "$r2" = "yes" ]; then
    TG_OK=$((TG_OK+1))
  elif [ "$g" = "yes" ]; then
    bad "$GF 이 **작업본에 아직 있다** — 이 판은 그것을 지웠다. 범위가 틀렸다"
    doubt
  else
    bad "$RF 이 **작업본에 없다** — 지운 자리를 대신할 파일이 없다"
    doubt
  fi
done <<ENDTG
$(rows_of "$TOOLMARK_GONE")
ENDTG
say "   본 것 ${TG_SEEN} · 맞는 것 ${TG_OK} (기대 $TOOLMARK_GONE_WANT · $TOOLMARK_GONE_WANT)"
[ "$TG_SEEN" = "$TOOLMARK_GONE_WANT" ] && [ "$TG_OK" = "$TOOLMARK_GONE_WANT" ] \
  && ok "지운 파일 ${TOOLMARK_GONE_WANT}장이 사라졌고 대신 선 파일이 다 있다" \
  || bad "본 것 ${TG_SEEN} · 맞는 것 ${TG_OK} 다 — ${TOOLMARK_GONE_WANT} 을 기대했다"
say "   🔵 **이미지 안에서도 같은 것을 묻습니다**(inside_check 의 astools 가지) —"
say "      작업본에서 없어진 것이 **이미지에도 없는지**는 다른 질문입니다."
# 5-ㅇ. 🔴🔴 시험 등록 — **A/S 는 목록 파일이다. 적어야 돈다**
say ""
say "── 5-ㅇ. 🔴🔴 시험 등록 — **방식이 다섯 가지다**"
say "🔴 **한 집의 방식을 다른 집에 베끼면 그 집의 시험 등록이 아무 검사도 안 받습니다:**"
say "     ① A/S · 개선요청 — **목록 파일**(scripts/test-lists/*.txt) · **적어야 돈다**"
say "     ② 포털           — **package.json 의 test 한 줄에 경로를 나열**"
say "     ③ 휴가           — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다"
say "     ④ 게시판 · 재고 · 계측기 · 승인함 — **글롭**(두면 자동)"
say "       🔴 **재고는 글롭이 둘**입니다(tests/**/*.test.ts + src/lib/xlsx/*.test.ts)"
say "🔴 적어야 도는 방식(①②③)은 **빠뜨리면 그 시험이 오류 없이 조용히 안 돕니다.**"
say ""
say "   ── ① A/S — **목록 파일 넷**"
TL=$(cat "$ASD"/scripts/test-lists/*.txt 2>/dev/null | tr -d '\r')
lines=$(printf '%s\n' "$TL" | grep -c . || true)
TLBASE=0; TLB_SEEN=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  TLB_SEEN=$((TLB_SEEN+1))
  n=$(git -C "$ASD" show "$(repo_base as):$f" 2>/dev/null </dev/null | tr -d '\r' | grep -c . || true)
  isnum "${n:-}" || n=0
  TLBASE=$((TLBASE + n))
done <<ENDTLB
$(rows_of "$AS_TESTLIST_FILES")
ENDTLB
say "목록 줄 수 — 기준 ${TLBASE} (본 파일 ${TLB_SEEN}장) → 지금 ${lines:-?} (적어 둔 값 $AS_TESTLIST_LINES_WAS → $AS_TESTLIST_LINES_WANT)"
if [ "$TLB_SEEN" != "$AS_TESTLIST_FILES_WANT" ]; then
  bad "기준판 목록을 ${TLB_SEEN}장만 봤다 — ${AS_TESTLIST_FILES_WANT}장을 기대했다"
fi
if ! isnum "${lines:-}" || [ "${lines:-0}" -lt "$AS_TESTLIST_MIN_LINES" ]; then
  bad "목록을 ${lines:-못 읽음}줄밖에 못 읽었다 — 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 아래를 못 믿는다"
elif [ "${TLBASE:-0}" -lt "$AS_TESTLIST_MIN_LINES" ]; then
  bad "기준판 목록이 ${TLBASE}줄이다 — git show 가 비었을 수 있다. 아래를 못 믿는다"
elif [ "${lines}" -lt "${TLBASE}" ]; then
  bad "목록이 ${TLBASE} → ${lines} 로 **줄었다** — 🔴 누가 시험 등록을 **지웠다**"
  say "      🔴 등록이 빠지면 그 시험은 **오류 없이 조용히 안 돕니다.** 멈추고 알리세요."
  say "      🔵 **다만 이번 판은 시험 하나를 일부러 지웠습니다**(upload-file-name.test.ts) —"
  say "         그래도 새로 든 다섯과 까닭을 적은 주석이 더 많아 **합은 늘어야** 합니다."
elif [ "${lines}" = "${TLBASE}" ] && [ "${AS_NEW_TESTS_WANT}" = "0" ]; then
  # 🔵 **새 시험 파일이 0 인 판에서는 줄 수가 같은 것이 맞다**(2026-12-03). 목록은
  #    파일 단위라, 기존 파일에 시험을 더해도 줄이 안 는다.
  #    🔴 74번에는 이 갈래가 없어서 **멀쩡한 판이 ✗** 였다 — 그 판은 새 파일이
  #    다섯이라 「같으면 빠진 것」이 늘 참이었다.
  ok "목록 줄 수가 ${lines} **그대로다** (새 시험 파일이 0 장이라 맞는 값이다)"
elif [ "${lines}" = "${TLBASE}" ]; then
  bad "목록 줄 수가 ${lines} **그대로다** — 새 시험이 ${AS_NEW_TESTS_WANT}장인데 한 줄도 안 늘었다"
  say "      🔴 **등록이 통째로 빠졌습니다.** 그것들은 조용히 안 돕니다."
  doubt
else
  ok "목록이 ${TLBASE} → ${lines} 로 **늘었다** (새 시험 ${AS_NEW_TESTS_WANT}장이 등록된 꼴이다)"
  say "      🔴 **줄 수만으로는 「등록됐다」를 말할 수 없습니다** — 이 저장소의 목록"
  say "         파일은 **까닭을 적은 주석**도 담습니다(이번에 늘어난 36줄 중 시험 경로는"
  say "         **다섯**뿐이고 하나는 **지워졌습니다**). 아래가 **경로를 하나씩** 묻습니다."
  [ "${lines}" = "$AS_TESTLIST_LINES_WANT" ] && ok "적어 둔 값 $AS_TESTLIST_LINES_WANT 과도 같다" \
    || note "적어 둔 값은 $AS_TESTLIST_LINES_WANT 인데 ${lines} 다 — 사람이 보세요"
  [ "${TLBASE}" = "$AS_TESTLIST_LINES_WAS" ] && ok "기준판 줄 수도 적어 둔 값 $AS_TESTLIST_LINES_WAS 과 같다" \
    || note "기준판이 ${TLBASE}줄이다 — $AS_TESTLIST_LINES_WAS 을 기대했다. 사람이 보세요"
fi
nt=$(git -C "$ASD" diff --diff-filter=A --name-only "$(repo_base as)..main" 2>/dev/null | tr -d '\r' | grep -cE '\.test\.tsx?$' || true)
dt=$(git -C "$ASD" diff --diff-filter=D --name-only "$(repo_base as)..main" 2>/dev/null | tr -d '\r' | grep -cE '\.test\.tsx?$' || true)
say "A/S 에서 **새로 생긴** 시험 ${nt:-?}개 (기대 $AS_NEW_TESTS_WANT) · **지운** 시험 ${dt:-?}개 (기대 $AS_DELETED_TESTS_WANT)"
if [ "${nt:-x}" = "$AS_NEW_TESTS_WANT" ] && [ "${dt:-x}" = "$AS_DELETED_TESTS_WANT" ]; then
  ok "새 시험 ${AS_NEW_TESTS_WANT}개 · 지운 시험 ${AS_DELETED_TESTS_WANT}개다 (🔴 **둘 다 등록을 재야 한다** — 아래가 잰다)"
else
  bad "새 시험 ${nt:-?}개 · 지운 시험 ${dt:-?}개다 — $AS_NEW_TESTS_WANT · $AS_DELETED_TESTS_WANT 을 기대했다"
  doubt
fi
if [ "${lines:-0}" -ge "$AS_TESTLIST_MIN_LINES" ] 2>/dev/null; then
  # ── ① 새 시험 다섯이 목록에 등록돼 있는가 (이 절의 본체다)
  got=0; seen=0
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    seen=$((seen+1))
    n=$(printf '%s\n' "$TL" | grep -cFx -- "$t" || true)
    if [ "${n:-0}" -ge 1 ] 2>/dev/null; then got=$((got+1)); else printf '        🔴 안 적힘 %s\n' "$t"; fi
  done <<ENDNEWT
$(rows_of "$AS_NEW_TESTS")
ENDNEWT
  probe=$(printf '%s\n' "$TL" | grep -cFx -- "$PROBE_MISS" || true)
  say "새 시험 — 본 것 ${seen} · 적혀 있는 것 ${got} (기대 $AS_NEW_TESTS_WANT · $AS_NEW_TESTS_WANT) · 없는 경로 ${probe:-?}줄(기대 0)"
  if [ "${probe:-1}" != "0" ]; then
    bad "**없는 경로가 목록에 있다고 나왔다** — 줄 전체 일치가 깨졌다. 위 수도 못 믿는다"
  elif [ "$seen" = "$AS_NEW_TESTS_WANT" ] && [ "$got" = "$AS_NEW_TESTS_WANT" ]; then
    ok "🔴 **새 시험 ${AS_NEW_TESTS_WANT}개가 전부 목록에 등록돼 있다** (조용히 안 도는 시험이 없다)"
    say "      🔵 **이번 다섯에는 대괄호가 든 경로가 없습니다** — 있으면 목록에는 **별표로**"
    say "         적어야 하고, 이 표에도 **그 꼴로** 적어야 합니다(AS_NEW_TESTS 의 주석)."
  else
    bad "등록된 것이 ${got}/${AS_NEW_TESTS_WANT} 개다 — 🔴 **빠진 것은 오류 없이 조용히 안 돈다**"
    doubt
  fi
  # ── ② 🔴🔴 **지운 시험이 목록에서 빠졌는가** (이 절이 이번에 생겼다)
  #    🔴 남아 있으면 npm test 가 없는 파일을 찾다 깨진다.
  #    🔵 **같은 줄에서 반대쪽도 센다** — 대신 선 시험은 **적혀 있어야** 한다.
  #    🔵 [실측] 목록의 **주석에는 옛 이름이 아직 남아 있다** — 그래서 **-Fx 로만** 센다.
  say ""
  say "   🔴🔴 **지운 시험이 목록에서 빠졌는가** (「있는가」만 재면 지우는 판을 못 막는다)"
  dgot=0; dseen=0
  while IFS='|' read -r DT RT; do
    [ -n "${DT:-}" ] || continue
    dseen=$((dseen+1))
    a=$(printf '%s\n' "$TL" | grep -cFx -- "$DT" || true)
    b=$(printf '%s\n' "$TL" | grep -cFx -- "$RT" || true)
    c=$(printf '%s\n' "$TL" | grep -cF -- "$(basename "$DT")" || true)
    printf '        지운 것 [%s] 줄전체 %s(기대 0) · 글자만 %s(참고)\n' "$DT" "${a:-?}" "${c:-?}"
    printf '        대신 선 것 [%s] 줄전체 %s(기대 1 이상)\n' "$RT" "${b:-?}"
    if [ "${a:-1}" = "0" ] && [ "${b:-0}" -ge 1 ] 2>/dev/null; then dgot=$((dgot+1))
    elif [ "${a:-1}" != "0" ]; then
      bad "지운 시험이 목록에 **아직 적혀 있다** — npm test 가 없는 파일을 찾다 깨진다"
      doubt
    else
      bad "대신 선 시험이 목록에 **없다** — 그 자리가 통째로 비었다"
      doubt
    fi
  done <<ENDDELT
$(rows_of "$AS_DELETED_TESTS")
ENDDELT
  say "   본 것 ${dseen} · 맞는 것 ${dgot} (기대 $AS_DELETED_TESTS_WANT · $AS_DELETED_TESTS_WANT)"
  [ "$dseen" = "$AS_DELETED_TESTS_WANT" ] && [ "$dgot" = "$AS_DELETED_TESTS_WANT" ] \
    && ok "지운 시험이 목록에서 빠졌고 대신 선 시험이 적혀 있다" \
    || bad "본 것 ${dseen} · 맞는 것 ${dgot} 다 — $AS_DELETED_TESTS_WANT 을 기대했다"
  say "      🔵 **「글자만」 수가 0 이 아니어도 괜찮습니다** — 목록 파일의 주석이 그 이름을"
  say "         까닭으로 적어 두었기 때문입니다. 🔴 **그래서 줄 전체(-Fx)로만 판정합니다.**"
  # ── ③ 🔴🔴 **대괄호가 든 시험은 별표로 적혀 있어야 한다**
  #    🔴 두 쪽을 같은 줄에서 센다 — 실제 경로 꼴은 **0**, 별표 꼴은 **1 이상**.
  say ""
  say "   🔴🔴 **대괄호가 든 시험은 목록에 별표로 적혀 있어야 한다**"
  say "      🔵 App Router 의 [id] 를 그대로 적으면 node 가 **글롭 문자클래스**로 읽어"
  say "         「tests 0」 으로 지나갑니다(scripts/run-test-list.mjs 머리말)."
  sgot=0; sseen=0
  while IFS='|' read -r RT ST; do
    [ -n "${RT:-}" ] || continue
    sseen=$((sseen+1))
    a=$(printf '%s\n' "$TL" | grep -cFx -- "$RT" || true)
    b=$(printf '%s\n' "$TL" | grep -cFx -- "$ST" || true)
    printf '        실제 경로 꼴 %s(기대 0) · 별표 꼴 %s(기대 1 이상)\n' "${a:-?}" "${b:-?}"
    printf '          실제 [%s]\n          별표 [%s]\n' "$RT" "$ST"
    if [ "${a:-1}" = "0" ] && [ "${b:-0}" -ge 1 ] 2>/dev/null; then sgot=$((sgot+1))
    elif [ "${a:-1}" != "0" ]; then
      bad "대괄호가 든 경로가 목록에 **그대로 적혀 있다** — 그 시험은 조용히 안 돈다"
      doubt
    else
      bad "별표 꼴이 목록에 **없다** — 그 시험이 아예 등록돼 있지 않다"
      doubt
    fi
  done <<ENDSTART
$(rows_of "$AS_STAR_TESTS")
ENDSTART
  say "   본 것 ${sseen} · 맞는 것 ${sgot} (기대 $AS_STAR_TESTS_WANT · $AS_STAR_TESTS_WANT)"
  [ "$sseen" = "$AS_STAR_TESTS_WANT" ] && [ "$sgot" = "$AS_STAR_TESTS_WANT" ] \
    && ok "대괄호가 든 시험이 **별표 꼴로** 등록돼 있다 (실제 경로 꼴은 없다)" \
    || bad "본 것 ${sseen} · 맞는 것 ${sgot} 다 — $AS_STAR_TESTS_WANT 을 기대했다"
  # ── ④ 바뀐 시험 중 **새것도 지운 것도 아닌 것**이 아직 적혀 있는가 (git 에서 뽑는다)
  # 🔴🔴 **가리는 쪽도 git 에서 뽑는다.** AS_NEW_TESTS 표는 **목록 파일에 적힌 꼴**을
  #    들고 있어서 대괄호 자리가 **별표**가 될 수 있다 — git 이 주는 **실제 경로**와
  #    안 맞고, 그러면 그 한 장이 「새것이 아닌 것」으로 흘러들어 **멀쩡한 판에서
  #    seen 이 하나 더** 나온다(71번에서 실제로 그 ✗ 가 날 자리였다).
  # 🔴🔴 **지운 것도 여기서 빼야 한다** — 73번에는 지운 시험이 0장이라 그 가지가
  #    없었다. 안 빼면 **목록에 없는 것이 당연한 한 장**이 ✗ 로 샌다.
  # 🔵 대괄호가 든 옛 시험은 **별표 꼴로도 함께 묻는다**(③ 이 꼴을 못 박았다).
  got=0; seen=0
  OLDT=$(printf '%s\n' "$AS_LIST" | grep -E '\.test\.tsx?$' || true)
  NEWT=$(git -C "$ASD" diff --diff-filter=A --name-only "$(repo_base as)..main" 2>/dev/null | tr -d '\r' | grep -E '\.test\.tsx?$' || true)
  DELT=$(git -C "$ASD" diff --diff-filter=D --name-only "$(repo_base as)..main" 2>/dev/null | tr -d '\r' | grep -E '\.test\.tsx?$' || true)
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    # 새 파일이면 건너뛴다 — 위 ① 이 이미 물었다.
    # 🔴 **grep -q 를 if 에 바로 물리지 않는다**(함정 ⑦) — **세어서 담는다.**
    isnew=$(printf '%s\n' "$NEWT" | grep -cFx -- "$t" || true)
    isnum "${isnew:-}" || isnew=0
    [ "${isnew}" -ge 1 ] && continue
    # 지운 파일이면 건너뛴다 — 위 ② 가 이미 물었다(목록에 **없는 것이 맞다**).
    isdel=$(printf '%s\n' "$DELT" | grep -cFx -- "$t" || true)
    isnum "${isdel:-}" || isdel=0
    [ "${isdel}" -ge 1 ] && continue
    seen=$((seen+1))
    s2=$(printf '%s' "$t" | sed 's/\[[^]]*\]/*/g')
    n=$(printf '%s\n' "$TL" | grep -cFx -- "$t" || true)
    n2=$(printf '%s\n' "$TL" | grep -cFx -- "$s2" || true)
    if [ "${n:-0}" -ge 1 ] 2>/dev/null; then got=$((got+1))
    elif [ "${n2:-0}" -ge 1 ] 2>/dev/null; then
      got=$((got+1))
      printf '        🔵 별표 꼴로 적혀 있다 %s\n' "$s2"
    else
      printf '        🔴 안 적힘 %s\n' "$t"
    fi
  done <<ENDOLDT
$OLDT
ENDOLDT
  say "바뀐 시험 중 **새것도 지운 것도 아닌 것** — 본 것 ${seen} · 적혀 있는 것 ${got} (기대 $AS_OLD_TESTS_WANT · $AS_OLD_TESTS_WANT)"
  if [ "$seen" = "$AS_OLD_TESTS_WANT" ] && [ "$got" = "$AS_OLD_TESTS_WANT" ]; then
    ok "앞선 판들이 등록한 ${AS_OLD_TESTS_WANT}장이 **아직 다 적혀 있다** (등록을 지운 사람이 없다)"
  else
    bad "본 것 ${seen} · 적혀 있는 것 ${got} 다 — ${AS_OLD_TESTS_WANT} 을 기대했다"
    say "      🔴 **본 것이 0 이면 그 고리가 안 돈 것**입니다 — 3 − 0 − 0 = 3 이 기대값입니다."
    doubt
  fi
fi
n=0; tlseen=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  tlseen=$((tlseen+1))
  [ -f "$ASD/$f" ] && n=$((n+1)) || printf '        없음 %s\n' "$f"
done <<ENDASL
$(rows_of "$AS_TESTLIST_FILES")
ENDASL
say "목록 파일 — 본 것 ${tlseen} · 있는 것 ${n} (기대 $AS_TESTLIST_FILES_WANT)"
if [ "$tlseen" = "$AS_TESTLIST_FILES_WANT" ] && [ "$n" = "$AS_TESTLIST_FILES_WANT" ]; then
  ok "A/S 시험 목록 파일 ${AS_TESTLIST_FILES_WANT}장이 다 있다"
else
  bad "A/S 목록 파일이 ${n}/${AS_TESTLIST_FILES_WANT} 장이다"
fi
TESTWAY_SEEN=1

# ── ② 🔴 개선요청 — **목록 파일 하나**(76-build.sh 의 ④ 절을 되살렸다)
say ""
say "   ── ② 개선요청 — **목록 파일**(scripts/test-lists/unit.txt) · 적어야 돈다"
say "      🔴 **A/S 와 같은 방식이지만 파일이 하나**입니다. 그리고 그 집 도구 이미지는"
say "         **scripts/ 를 안 담아** 이 파일이 이미지에 안 들어갑니다 — 🔴 그래도"
say "         **등록은 작업본에서 재야** 합니다(안 그러면 그 시험이 조용히 안 돕니다)."
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
IMD=$(repo_dir improvements)
ITL=$(cat "$IMD/$IMP_TESTLIST" 2>/dev/null | tr -d '\r')
il=$(printf '%s\n' "$ITL" | grep -c . || true)
ilb=$(git -C "$IMD" show "$(repo_base improvements):$IMP_TESTLIST" 2>/dev/null </dev/null | tr -d '\r' | grep -c . || true)
say "      목록 줄 수 — 기준 ${ilb:-?} → 지금 ${il:-?} (적어 둔 값 $IMP_TESTLIST_LINES_WAS → $IMP_TESTLIST_LINES_WANT)"
if ! isnum "${il:-}" || [ "${il:-0}" -lt "$IMP_TESTLIST_MIN" ]; then
  bad "개선요청 목록을 ${il:-못 읽음}줄밖에 못 읽었다 — 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 아래를 못 믿는다"
elif [ "${il}" -lt "${ilb:-0}" ] 2>/dev/null; then
  bad "개선요청 목록이 ${ilb} → ${il} 로 **줄었다** — 🔴 누가 시험 등록을 **지웠다**"
  doubt
elif [ "${il:-x}" = "$IMP_TESTLIST_LINES_WANT" ] && [ "${ilb:-x}" = "$IMP_TESTLIST_LINES_WAS" ]; then
  ok "개선요청 목록이 ${IMP_TESTLIST_LINES_WAS} → ${IMP_TESTLIST_LINES_WANT} 로 늘었다 (새 시험 하나가 등록된 꼴이다)"
else
  note "개선요청 목록이 ${ilb:-?} → ${il:-?} 줄이다 — $IMP_TESTLIST_LINES_WAS → $IMP_TESTLIST_LINES_WANT 를 기대했다. 사람이 보세요"
fi
if [ "${il:-0}" -ge "$IMP_TESTLIST_MIN" ] 2>/dev/null; then
  a=$(printf '%s\n' "$ITL" | grep -cFx -- "$IMP_NEW_TEST" || true)
  b=$(printf '%s\n' "$ITL" | grep -cFx -- "$IMP_KEEP_TEST" || true)
  probe=$(printf '%s\n' "$ITL" | grep -cFx -- "$PROBE_MISS" || true)
  say "      새 시험 [$IMP_NEW_TEST] ${a:-?}줄(기대 1 이상) · 뒷걸음 [$IMP_KEEP_TEST] ${b:-?}줄(기대 1 이상) · 없는 경로 ${probe:-?}줄(기대 0)"
  if [ "${probe:-1}" != "0" ]; then
    bad "**없는 경로가 목록에 있다고 나왔다** — 줄 전체 일치가 깨졌다. 위 수도 못 믿는다"
  elif [ "${a:-0}" -ge 1 ] 2>/dev/null && [ "${b:-0}" -ge 1 ] 2>/dev/null; then
    ok "🔴 **개선요청의 새 시험이 목록에 등록돼 있다** (뒷걸음 한 장도 아직 적혀 있다)"
  else
    bad "개선요청 — 새 시험 ${a:-?} · 뒷걸음 ${b:-?} 다. 🔴 **빠진 것은 조용히 안 돈다**"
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
$ITL
ENDIMPL
  say "      목록의 경로 ${seen}개 · 파일이 없는 것 ${miss}개 (기대 0)"
  [ "$miss" = "0" ] && [ "${seen:-0}" -ge 1 ] 2>/dev/null \
    && ok "개선요청 목록의 경로 ${seen}개가 **전부 실제로 있다**" \
    || bad "경로 ${seen}개 · 없는 것 ${miss}개다 — 0 을 기대했다"
fi

# ── ③ 🔴 포털 — **package.json 의 test 한 줄에 경로를 나열**(71·76번에서 되살렸다)
say ""
say "   ── ③ 포털 — **package.json 의 test 한 줄에 경로를 나열**한다"
say "      🔴 A/S 의 목록 파일 방식이나 글롭 방식으로 착각해 빼면 그 집의"
say "         시험 등록이 **아무 검사도 안 받습니다.**"
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
AUD=$(repo_dir auth)
ap=$(count_test_paths < "$AUD/package.json")
apb=$(git -C "$AUD" show "$(repo_base auth):package.json" 2>/dev/null </dev/null | count_test_paths)
af=$(find "$AUD/src" -name "*.test.ts" 2>/dev/null | wc -l | tr -d ' ')
say "      test 줄의 경로 수 — 기준 ${apb:-?} → 지금 ${ap:-?} (적어 둔 값 $AUTH_TESTPATHS_WAS → $AUTH_TESTPATHS_WANT)"
say "      src 안 *.test.ts 파일 수 ${af:-?} (🔴 **경로 수와 같아야 한다**)"
if [ "${apb:-x}" = "$AUTH_TESTPATHS_WAS" ] && [ "${ap:-x}" = "$AUTH_TESTPATHS_WANT" ] && [ "${af:-x}" = "$AUTH_TESTPATHS_WANT" ]; then
  ok "포털 — 나열된 경로 ${AUTH_TESTPATHS_WANT}개와 실제 시험 파일 ${AUTH_TESTPATHS_WANT}장이 **딱 맞는다**"
else
  bad "포털 — 경로 ${apb:-?}→${ap:-?} · 파일 ${af:-?} 다 (기대 $AUTH_TESTPATHS_WAS → $AUTH_TESTPATHS_WANT · $AUTH_TESTPATHS_WANT)"
  say "        🔴 파일이 더 많으면 **등록이 빠진 시험**이 있다는 뜻입니다."
  doubt
fi
n=$(grep -cF -- "$AUTH_NEW_TEST" "$AUD/package.json" 2>/dev/null || true)
say "      새 시험 [$AUTH_NEW_TEST] 이 package.json 에 ${n:-?}줄 (기대 1 이상)"
[ "${n:-0}" -ge 1 ] 2>/dev/null && ok "🔴 **포털의 새 시험이 그 줄에 적혀 있다**" \
  || { bad "포털의 새 시험이 package.json 에 **없다** — 조용히 안 돈다"; doubt; }
# 🔴 **바뀐 시험이 그 줄에 적혀 있는가** — 한 장씩 묻는다.
miss=0; seen=0
CHT=$(git -C "$AUD" diff --name-only "$(repo_base auth)..main" 2>/dev/null | tr -d '\r' | grep -E '\.test\.tsx?$' || true)
while IFS= read -r t; do
  [ -n "$t" ] || continue
  seen=$((seen+1))
  n=$(grep -cF -- "$t" "$AUD/package.json" 2>/dev/null || true)
  [ "${n:-0}" -ge 1 ] 2>/dev/null || { miss=$((miss+1)); printf '        🔴 안 적힘 %s\n' "$t"; }
done <<ENDAUTHT
$CHT
ENDAUTHT
say "      이번에 바뀐 시험 ${seen}장 · 안 적힌 것 ${miss}장 (기대 1 · 0)"
[ "$seen" = "1" ] && [ "$miss" = "0" ] \
  && ok "포털에서 **이번에 바뀐 시험 1장이 그 줄에 적혀 있다**" \
  || bad "본 것 ${seen} · 안 적힌 것 ${miss} 다 — 1 · 0 을 기대했다"

# ── ④ 🔴 휴가 — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다
say ""
say "   ── ④ 휴가 — **package.json 의 test:* 줄**이 scripts/test-*.ts 를 가리킨다"
say "      🔴 그 집에는 *.test.ts 꼴이 **하나도 없습니다** — 5-ㅁ 의 시험 칸이 0 인 것이"
say "         맞고, 등록은 **여기서만** 잽니다."
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
LVD=$(repo_dir leave)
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
for t in "$LEAVE_NEW_TEST" "$LEAVE_NEW_TEST2"; do
  n=$(grep -cF -- "$t" "$LVD/package.json" 2>/dev/null || true)
  say "      새 시험 [$t] 이 package.json 에 ${n:-?}줄 (기대 1 이상)"
  [ "${n:-0}" -ge 1 ] 2>/dev/null && ok "🔴 **그 새 시험이 등록돼 있다**" \
    || { bad "그 새 시험이 package.json 에 **없다** — 조용히 안 돈다"; doubt; }
done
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

# ── ⑤ 🔵 글롭 넷 — 게시판 · 재고 · 계측기 · 승인함
say ""
say "   ── ⑤ 게시판 · 재고 · 계측기 · 승인함 — **글롭**(두면 자동)"
say "      🔴 적을 목록이 없으므로 **「글롭이 닿는 자리에 있는가」**를 잽니다."
say "      🔴🔴 **게시판은 기준판에 시험이 0장이었습니다** — 이번이 **그 집의 첫 시험**입니다."
TESTWAY_SEEN=$((TESTWAY_SEEN+1))
GT_SEEN=0; GT_OK=0
while IFS='|' read -r GK GDIR GWAS GNOW GNEW; do
  [ -n "${GK:-}" ] || continue
  GT_SEEN=$((GT_SEEN+1))
  RD=$(repo_dir "$GK"); RN=$(repo_name "$GK"); RB=$(repo_base "$GK")
  nowN=$(find "$RD/$GDIR" -name '*.test.ts' 2>/dev/null | wc -l | tr -d ' ')
  wasN=$(git -C "$RD" ls-tree -r "$RB" --name-only 2>/dev/null | tr -d '\r' | grep -c "^$GDIR/.*\.test\.ts$" || true)
  inplace=no; [ -f "$RD/$GNEW" ] && inplace=yes
  printf '      %-14s %s/**/*.test.ts — 기준 %s → 지금 %s (적어 둔 값 %s → %s) · 새 시험 [%s] %s (기대 yes)\n' \
    "$RN" "$GDIR" "${wasN:-?}" "${nowN:-?}" "$GWAS" "$GNOW" "$GNEW" "$inplace"
  if [ "${wasN:-x}" = "$GWAS" ] && [ "${nowN:-x}" = "$GNOW" ] && [ "$inplace" = "yes" ]; then
    GT_OK=$((GT_OK+1))
    ok "$RN — 글롭이 닿는 자리에 ${GNOW}장이 있고 새 시험이 **그 안에** 있다"
  else
    bad "$RN — 기준 ${wasN:-?} → 지금 ${nowN:-?} · 새 시험 $inplace 다 (기대 $GWAS → $GNOW · yes)"
    say "        🔴 **글롭 밖에 두면 오류 없이 조용히 안 돕니다** — 그 집은 적을 목록이 없습니다."
    doubt
  fi
done <<ENDGT
$(rows_of "$GLOBTESTS")
ENDGT
say "      본 집 ${GT_SEEN} · 맞는 집 ${GT_OK} (기대 $GLOBTESTS_WANT · $GLOBTESTS_WANT)"
[ "$GT_SEEN" = "$GLOBTESTS_WANT" ] && [ "$GT_OK" = "$GLOBTESTS_WANT" ] \
  && ok "글롭 네 집을 다 봤다 (표본이 비지 않았다)" \
  || bad "본 집 ${GT_SEEN} · 맞는 집 ${GT_OK} 다 — ${GLOBTESTS_WANT} 을 기대했다"
# 🔴🔴 **재고만 글롭이 둘이다** — 둘째를 빼면 그 넷이 아무 검사도 안 받는다.
IVD=$(repo_dir inventory)
n2=$(ls -1 "$IVD/$INV_TEST_GLOB2"/*.test.ts 2>/dev/null | wc -l | tr -d ' ')
say "      🔴 재고의 **둘째 글롭** $INV_TEST_GLOB2/*.test.ts — ${n2:-?}장 (기대 $INV_TEST_GLOB2_WANT)"
if [ "${n2:-x}" = "$INV_TEST_GLOB2_WANT" ]; then
  ok "재고의 둘째 글롭이 ${INV_TEST_GLOB2_WANT}장을 닿는다 (🔴 **그 집은 글롭이 둘이다**)"
else
  bad "재고의 둘째 글롭이 ${n2:-?}장이다 — ${INV_TEST_GLOB2_WANT}장을 기대했다"
  say "        🔴 그 넷을 빼면 **xlsx 시험이 통째로 안 돕니다.**"
  doubt
fi
say ""
say "   본 등록 방식 ${TESTWAY_SEEN}가지 (기대 5)"
[ "$TESTWAY_SEEN" = "5" ] && ok "시험 등록을 **다섯 가지 방식으로 다 봤다** (표본이 비지 않았다)" \
  || bad "등록 방식을 ${TESTWAY_SEEN}가지만 봤다 — 5가지를 기대했다"

# ── 6. 태그 ───────────────────────────────────────────────────────────
#   🔴 **기대값이 모드마다 뒤집힌다.**
#      --check·--go : 아직 **없어야** 한다(같은 태그를 덮으면 되돌릴 판이 사라진다)
#      --verify     : **있어야** 한다(이미 구운 것을 다시 재는 모드다)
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
      say "      🔵 이미 구우셨다면 **다시 굽지 말고** --verify 로 그것을 재세요:"
      say "         & \"C:\\Program Files\\Git\\bin\\bash.exe\" ./82-build.sh --verify"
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
    say "      🔴 **옛 tar 가 섞여 있으면 보낼 때 헷갈립니다.** 보내기 전에 이 폴더에서"
    say "         옛 tar 를 먼저 지우세요(쉰여섯째·쉰일곱째가 **두 판 연속** 그 자리를 밟았습니다)."
    say "      🔴🔴 **이번 판은 묶음을 만듭니다** — 여기 as-migrations.tar.gz 가 보이면"
    say "         **옛 판의 것일 수 있습니다.** 🔵 --go 는 **지우고 다시 만듭니다**(그래서"
    say "         섞일 일이 없습니다). 🔴 다만 **--go 를 안 돌리고 그대로 보내면** 옛"
    say "         134장짜리가 올라갑니다 — 4-ㅁ 이 md5 로 그것을 가릅니다."
  fi
else
  say "$OUT 가 아직 없다 — --go 때 만든다 (--check 는 아무것도 안 만든다)"
  ok "산출물 자리를 쓸 수 있다"
fi
# 🔴 7-ㄴ. dev 서버 — 🔵 **떠 있는 것이 정상이다**
say ""
say "── 7-ㄴ. dev 서버 — **막지는 않는다. 값으로 찍는다**"
say "🔵 docker build 는 dev 서버를 안 내려도 됩니다(.dockerignore 가 .next 를 막습니다 — 5-ㄴ)."
say "🔵 **여덟(3000·3800·3700·3400·3500·3300·3900·3100)과 DB 둘(5442·5444)이**"
say "   **떠 있는 것이 정상입니다** — 🔴 **끄지 마세요.**"
say "   🔵 5444 는 **포털 DB** 입니다 — 이번 판에 올라가는 집의 것입니다."
say "   🔵 **안 떠 있어도 막지 않습니다** — 이 줄은 판정에 쓰이지 않습니다."
say "🔴 그래도 찍는 까닭: 그 포트가 떠 있으면 **호스트의 npm run build** 가 .next 를"
say "   두고 다투고, 그 탓에 난 tsc 오류를 코드 탓으로 오해한 적이 있습니다."
say "   🔵 이 파일은 **호스트의 npm run build 를 한 번도 안 부릅니다** — docker build 만 합니다."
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
#   🔴 앱과 도구는 담긴 것이 다르다 — 앱은 **번들**, 도구는 **소스 그대로**다.
#   🔴🔴 **도구 가지 안에서 집마다 정반대인 자리가 넷이다** — 한 잣대로 뭉뚱그리면
#      **일곱 중 여섯이 반드시 가짜 ✗** 가 된다(62·69번의 경고):
#        · /app/drizzle 안 .sql — A/S **0장** · 계측기 **0장** · 재고 28 · 포털 11 ·
#          휴가 5 · 개선요청 4 · 게시판 1
#        · /app/vendor/dss-ui   — A/S·휴가·게시판은 **있어야** · 나머지 넷은 **없어야**
#        · /app/scripts         — 개선요청만 **없어야**
#        · /templates           — A/S 만 재는 자리다(양식 볼륨)
#   🔵 **승인함에는 도구 이미지가 없다** — 그 집은 앱 가지만 돈다.
#   🔵 **A/S 가지에는 자리가 둘 더 있다**: 공용 스키마(vendor/dss-core)와
#      **지운 파일 둘이 되살아나지 않았는가**(TOOLMARK_GONE · 뒷걸음).
IMGFAIL=0
INSIDE_RAN=0
dock() { dockr run --rm --entrypoint sh "$@" 2>/dev/null | tr -d '\r'; }

# 🔴 **도구 이미지 안 .sql 기대값** — MIGS 표에서 꺼낸다(손으로 두 번 적지 않는다).
#    🔴 A/S(volume)와 계측기(none)는 **0장**이고 나머지 다섯은 그 집의 장 수다.
img_sql_want() { # 1 저장소 열쇠
  local row w where
  row=$(row_by_key "$MIGS" "$1")
  w=$(field "$row" 2); where=$(field "$row" 5)
  case "${where:-}" in
    image) printf '%s' "$w" ;;
    *)     printf '0' ;;
  esac
}
# 🔴 **핵심 파일 표본은 이미지마다 다르다** — 76-build.sh 의 key_files() 를 되살렸다.
#    🔵 **승인함은 여기 없다** — 도구가 없고 앱은 번들이라 소스 파일을 물을 자리가 없다.
key_files() { # 1 이미지 열쇠
  case "$1" in
    astools)           printf '%s' "$AS_KEY_FILES" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES" ;;
    boardtools)        printf '%s' "$BOARD_KEY_FILES" ;;
    improvementstools) printf '%s' "$IMP_KEY_FILES" ;;
    inventorytools)    printf '%s' "$INV_KEY_FILES" ;;
    meterstools)       printf '%s' "$METERS_KEY_FILES" ;;
  esac
}
key_files_want() { # 1 이미지 열쇠
  case "$1" in
    astools)           printf '%s' "$AS_KEY_FILES_WANT" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES_WANT" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES_WANT" ;;
    boardtools)        printf '%s' "$BOARD_KEY_FILES_WANT" ;;
    improvementstools) printf '%s' "$IMP_KEY_FILES_WANT" ;;
    inventorytools)    printf '%s' "$INV_KEY_FILES_WANT" ;;
    meterstools)       printf '%s' "$METERS_KEY_FILES_WANT" ;;
  esac
}
# 🔴 **vendor/dss-ui 를 도구가 담아야 하는 집** — A/S · 휴가 · 게시판 셋뿐이다.
#    🔴 나머지 넷(포털·재고·개선요청·계측기)은 **없는 것이 정상**이다.
tool_wants_vendor() { # 1 이미지 열쇠 → yes|no
  case "$1" in
    astools|leavetools|boardtools) printf 'yes' ;;
    *)                             printf 'no' ;;
  esac
}
# 🔴 **scripts/ 를 도구가 담아야 하는 집** — 개선요청만 아니다.
tool_wants_scripts() { # 1 이미지 열쇠 → yes|no
  case "$1" in
    improvementstools) printf 'no' ;;
    *)                 printf 'yes' ;;
  esac
}

# 🔴 목록 하나를 이미지 안에서 한 장씩 묻는다 — **없는 경로 하나를 함께** 묻는다.
#    🔴 set -f 로 글롭을 끈다. **이번 A/S 목록에는 괄호·대괄호가 든 경로가 둘 있다**
#       (이번 범위 밖에서 일부러 끌어온 잣대 두 장이다 — AS_KEY_FILES 의 주석)
#       — set -f 가 없으면 그 줄이 파일 이름 확장으로 읽혀 **없는 것으로 나온다.**
ask_files() { # 1 태그 2 목록(줄바꿈) 3 기대 수 4 사람이 부르는 말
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
#    🔵 넷째 인자는 **판정에 안 쓰는 곁들이 값**이다.
bundle_mark() { # 1 태그 2 글자 3 사람이 부르는 말 4 (선택) 곁들여 찍을 글자
  local v s t d ds dt
  v=$(dockr run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF "$M" /app/.next/static 2>/dev/null | wc -l)"' 2>/dev/null | tr -d '\r')
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '      [%s] — .next/server %s개 · .next/static %s개 (🔴 합이 1 이상이어야 한다)\n' "$2" "${s:-?}" "${t:-?}"
  if [ -n "${4:-}" ]; then
    d=$(dockr run --rm -e M="$4" --entrypoint sh "$1" -c \
      'printf "%s %s\n" "$(grep -rlF "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF "$M" /app/.next/static 2>/dev/null | wc -l)"' 2>/dev/null | tr -d '\r')
    ds=$(printf '%s' "$d" | awk '{print $1}'); dt=$(printf '%s' "$d" | awk '{print $2}')
    printf '      [%s] — server %s개 · static %s개 (🔵 **판정에 안 쓰는 곁들이 값**)\n' "$4" "${ds:-?}" "${dt:-?}"
  fi
  if isnum "${s:-}" && isnum "${t:-}" && [ "$((s + t))" -ge 1 ]; then
    printf '  ✓ %s\n' "$3"
  else
    printf '  ✗ %s — **없다.** 올리지 마세요\n' "$3"; IMGFAIL=1
    printf '%s\n' "      🔵 **검사 자신을 먼저 의심하세요.** 🔴 **이 파일의 표식은 번들에서 한 번도"
    printf '%s\n' "         안 세어 봤습니다** — 이 판은 굽기 전에 쓰였고, 여기가 **처음** 세는"
    printf '%s\n' "         자리입니다(71번은 구운 뒤 열여덟을 다 세어 적었습니다)."
    printf '%s\n' "      🔵 71번이 **구운 번들에서** 확인해 둔 것(참고): 뒷걸음 열 중 아홉이 ≥1 이고"
    printf '%s\n' "         shareDocRelativePath 는 **23개**였습니다. **뒷걸음이 0 이면 진짜 결함**입니다."
    printf '%s\n' "      🔴 **기능 표식이 0 이면** 그것이 **객체 칸 이름**(autoAdvancedOnPoIssuedDate)인지"
    printf '%s\n' "         **문자열 리터럴**(NO_WAITING_REPAIR_STEP)인지 보세요 — 뒤쪽이 0 이면"
    printf '%s\n' "         **그 코드가 안 담긴 것**이고, 앞쪽만 0 이면 **minify 가 칸 이름까지 줄인 것**"
    printf '%s\n' "         입니다(그때는 이미지가 아니라 **이 검사**를 고치세요)."
    printf '%s\n' "      🔴 **그 글자가 한글이면 1-ㄷ 절부터 보세요** — ASCII 표식이 ✓ 인데"
    printf '%s\n' "         한글만 0 이면 그것은 **검사 탓**입니다(이미지를 되돌리지 마세요)."
    printf '%s\n' "      🔴 **코드 줄에서 따온 글자는 번들에 안 남습니다** — 지역 이름은 minify 가"
    printf '%s\n' "         갈아 치우고 export 이름은 웹팩이 줄입니다(part.drawingNo, part.note 가"
    printf '%s\n' "         71번에서 그 실물이었습니다 — 소스 1줄 · 번들 0/0)."
    if [ -n "${4:-}" ] && isnum "${ds:-}" && isnum "${dt:-}" && [ "$((ds + dt))" -ge 1 ]; then
      printf '%s\n' "      🔴 **곁들이 글자는 1 이상입니다** — 즉 이미지가 통째로 비어 있지는 않습니다."
      printf '%s\n' "         🔵 이 판의 곁들이는 **export 이름**(PO_ISSUED_REPAIR_WAITING_METADATA ·"
      printf '%s\n' "            showDomesticOrderDueDateConfirmControls)이라 **남는 것이 오히려 뜻밖**입니다."
      printf '%s\n' "         🔵 이미지를 다시 굽기 전에 **이 검사를 먼저 보세요** — 다른 글자로"
      printf '%s\n' "            재면 지문이 안 바뀝니다(74-build.sh --verify)."
    else
      printf '%s\n' "      🔴 **곁들이 글자도 0 입니다** — 옛 소스를 구웠거나, 경로 번역이 살아"
      printf '%s\n' "         있습니다(1-ㄴ 절이 ✓ 였는지 보세요)."
      printf '%s\n' "         🔵 다만 이 판의 곁들이는 **export 이름**이라 **멀쩡한 판에서도 0 일 수**"
      printf '%s\n' "            **있습니다** — 곁들이 0 만으로 결함이라 단정하지 마세요."
    fi
  fi
}

# 🔵 **판정에 안 쓰고 찍기만 하는 곁들이.**
#    🔴 이 판의 곁들이 둘은 **export 이름**이라 번들에 남는지 모른다 — 그래서
#       ✗ 를 안 내고 값만 남긴다. 다음 판이 「그때 번들에 남았나」를 이 로그에서
#       읽을 수 있다(71번이 TONE_COUNT 로 같은 일을 했고, 그 값은 **0** 이었다).
bundle_note() { # 1 태그 2 글자 3 사람이 부르는 말
  local v s t
  v=$(dockr run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF "$M" /app/.next/static 2>/dev/null | wc -l)"' 2>/dev/null | tr -d '\r')
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '      [%s] — server %s개 · static %s개 (🔵 **판정에 안 씀** — %s)\n' "$2" "${s:-?}" "${t:-?}" "$3"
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
  # 🔴🔴 **「required params for Postgres driver」 를 기대값에 더했다**(76-build.sh 에서
  #    가져왔다). [실측 2026-12-02] 휴가·개선요청 도구는 그 말로 멈추고 포털 도구만
  #    「DATABASE_URL is not set」 으로 멈춘다 — **같은 뜻의 다른 말**이다(앞의 둘은
  #    drizzle-kit 이, 뒤의 하나는 그 집 drizzle.config.ts 가 먼저 던진다).
  #    🔴 그 말을 안 넣으면 **멀쩡한 도구 둘이 ⚠️** 로 샌다(76번이 그 꼴을 겪었다).
  elif printf '%s' "$v" | grep -qiE 'DATABASE_URL|환경변수|connection string|ECONNREFUSED|getaddrinfo|AUTH_|PORTAL_|SSO_|required params for Postgres driver'; then
    printf '  ✓ npm run %s 가 import 까지 갔고 바깥에는 안 닿았다 (기대한 답)\n' "$2"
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
inside_check() { # 1 열쇠(as|astools) 2 태그 3 타깃(-=앱)
  # 🔴 **몇 번 실제로 돌았는지 센다.** [실측 2026-11-18] 이 함수를 쓰는 자리보다
  #    **뒤에** 정의해 두었더니 「command not found」만 한 줄 찍히고 --verify 가
  #    **✗ 0 으로 통과**했다. 아무것도 안 재는 ✓ 의 실물이다.
  INSIDE_RAN=$((INSIDE_RAN + 1))
  KEY=$1; TAG=$2; TGT=$3
  IMGFAIL=0
  RK=$(repo_key_of "$KEY")
  PR=$(row_by_key "$PUBLIC_WANT" "$RK")
  PW=$(field "$PR" 2); PN_WANT=$(field "$PR" 3); PMIN=$(field "$PR" 4)
  if [ "$TGT" = "-" ]; then
    # ── 앱 이미지 (번들이다 — 소스가 없다)
    printf '\n    ── %s 안을 센다 (**번들**이다 — 소스가 없다)\n' "$TAG"
    v=$(dock "$TAG" -c "test -f /app/server.js && echo yes || echo no")
    printf '      /app/server.js: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ runner 스테이지가 맞다 (node server.js 를 안다)\n'
    else printf '  ✗ /app/server.js 가 없다 — **runner 가 아닌 것을 구웠다.** 올리지 마세요\n'; IMGFAIL=1; fi
    # 🔴🔴 **public/ 의 기대값이 집마다 다르다**(PUBLIC_WANT 의 주석).
    #    A/S 9개 · 포털 6개 · 계측기 5개는 차 있고, 휴가·개선요청·게시판·재고는
    #    **있는데 비어 보이는 것이 정상**이다(.gitkeep 한 장뿐 — ls -1 은 숨은 파일을
    #    안 센다). 🔴 A/S 잣대를 거기 들이대면 **멀쩡한 이미지가 ✗** 다(62번의 가짜 ✗).
    #    🔴🔴 **승인함은 폴더가 아예 없어야 한다**(PW=no) — 81번에는 그 가지가 없어서
    #       「no 인데 0개」가 **아무것도 안 재는 ✓** 로 샐 자리였다. 가지를 새로 붙였다.
    v=$(dock "$TAG" -c 'if [ -d /app/public ]; then printf "yes %s\n" "$(ls -1 /app/public 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    pst=$(printf '%s' "$v" | awk '{print $1}'); pn=$(printf '%s' "$v" | awk '{print $2}')
    printf '      /app/public: %s (파일 %s개 · 기대 %s · 참고 %s개 · 판정 최솟값 %s)\n' \
      "${pst:-못 읽음}" "${pn:-?}" "${PW:-?}" "${PN_WANT:-?}" "${PMIN:-?}"
    if [ "${pst:-}" != "${PW:-}" ]; then
      printf '  ✗ /app/public 이 %s 다 — %s 를 기대했다\n' "${pst:-못 읽음}" "${PW:-?}"; IMGFAIL=1
      printf '%s\n' "      🔵 없어야 할 집에 생겼으면 Dockerfile 이 바뀐 것이고, 있어야 할 집에"
      printf '%s\n' "         없으면 정적 파일이 404 가 되고 COPY 가 멈춘 것입니다."
    elif [ "${PW:-}" = "no" ]; then
      printf '  ✓ public/ 이 **아예 없다** (🔴 **이 집은 없는 것이 정상**이다 — runner 가 그 COPY 를 안 한다)\n'
      printf '%s\n' "      🔵 [실측 2026-12-07] 승인함 Dockerfile 의 runner 에는 public COPY 줄이"
      printf '%s\n' "         **한 줄도 없습니다**(5-ㄱ 이 같은 것을 소스에서 쟀습니다)."
    elif [ "${pn:-0}" -ge "${PMIN:-1}" ] 2>/dev/null; then
      if [ "${PMIN:-1}" = "0" ]; then
        printf '  ✓ public/ 폴더가 있다 (%s개 — 🔵 **이 집은 비어 보이는 것이 정상**이다)\n' "$pn"
        printf '%s\n' "      🔵 .gitkeep 한 장뿐이고 ls -1 은 숨은 파일을 안 셉니다 — A/S 의 9개를"
        printf '%s\n' "         여기 들이대면 **가짜 ✗** 가 납니다(69-build.sh 의 그 자리)."
      else
        printf '  ✓ public/ 이 담겼다 (%s개 · 참고 %s개)\n' "$pn" "${PN_WANT:-?}"
      fi
    else
      printf '  ✗ public/ 은 있는데 파일이 %s개다 — %s개 이상(참고 %s)을 기대했다\n' \
        "${pn:-?}" "${PMIN:-1}" "${PN_WANT:-?}"; IMGFAIL=1
    fi
    # 🔴 **표식을 APPMARKS 표에서 그 집 것만 꺼내 돈다** — 집마다 다르다.
    #    🔵 이 판은 기능 15 + 뒷걸음 46 + 곁들이 9 이고, **집마다 판정에 쓰는 수**는
    #       MARKS_JUDGE 표가 들고 있다(A/S 30 · 포털 5 · 휴가 6 · 나머지 넷 4).
    SIDE=$(rows_of "$APPMARKS" | while IFS='|' read -r R K M N; do
             [ "$R" = "$RK" ] && [ "$K" = "side" ] && printf '%s\n' "$M"; done | head -1)
    MKRAN=0
    while IFS='|' read -r R K M N; do
      [ -n "${R:-}" ] || continue
      [ "$R" = "$RK" ] || continue
      case "$K" in
        feature)
          MKRAN=$((MKRAN+1))
          bundle_mark "$TAG" "$M" "번들에 **이번 판의 글자**가 있다 ($N)" "${SIDE:-}"
          ;;
        keep)
          MKRAN=$((MKRAN+1))
          bundle_mark "$TAG" "$M" "지난 판이 올린 글자가 그대로 있다 — 뒷걸음친 나무가 아니다 ($N)"
          ;;
        side)
          bundle_note "$TAG" "$M" "$N"
          ;;
      esac
    done <<ENDBM
$(rows_of "$APPMARKS")
ENDBM
    # 🔴 **집마다 기대 수가 다르다** — 한 수로 뭉뚱그리면 여덟 중 일곱이 늘 ✗ 다.
    #    🔴🔴 **81번은 여기가 case 였다**(as · leave 둘만 알고 나머지는 0) — 집이 늘면
    #       그 case 를 함께 고쳐야 하고, 안 고치면 「기대 0」이 되어 **아무것도 안 재는**
    #       **✓** 가 된다. 🔵 76-build.sh 처럼 **표에서 꺼낸다.**
    MKWANT=$(field "$(row_by_key "$MARKS_JUDGE" "$RK")" 2)
    printf '      이 집에서 **판정에 쓴 표식** %s개 (기대 %s)\n' "$MKRAN" "${MKWANT:-?}"
    if [ -z "${MKWANT:-}" ]; then
      printf '  ✗ MARKS_JUDGE 표에 [%s] 줄이 **없다** — 그 집의 기대값이 빈 글자가 되어 아무것도 안 잰다\n' "$RK"; IMGFAIL=1
    elif [ "$MKRAN" = "$MKWANT" ]; then
      printf '  ✓ %s 번들 표식 %s개를 다 돌았다 (표본이 비지 않았다)\n' "$RK" "$MKWANT"
      printf '%s\n' "      🔵 **기능 표식 열넷은 ASCII 문자열 리터럴**이라 minify 를 타도 남습니다."
      printf '%s\n' "      🔴 **열다섯째 [제헌절] 만 한글입니다.**"
      printf '%s\n' "      🔴 **[제헌절] 이나 한글 뒷걸음만 0 이면 1-ㄷ 절부터 보세요** — 그때는"
      printf '%s\n' "         이미지가 아니라 검사가 깨진 것입니다(ASCII 기능 표식이 ✓ 인 것이 그 증거입니다)."
    else
      printf '  ✗ %s 번들 표식을 %s개만 돌았다 — %s개를 기대했다. APPMARKS 표가 깨졌다\n' "$RK" "$MKRAN" "$MKWANT"; IMGFAIL=1
    fi
  else
    # ── 도구 이미지 (소스가 글자 그대로 있다)
    printf '\n    ── %s 안을 센다 (**소스가 글자 그대로** 있다)\n' "$TAG"
    v=$(dock "$TAG" -c "test -f /app/package.json && echo yes || echo no")
    printf '      /app/package.json: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ tools 스테이지가 맞다\n'
    else printf '  ✗ /app/package.json 이 없다 — **runner 를 구웠다.** --target tools 를 빠뜨렸다\n'; IMGFAIL=1; fi
    v=$(dock "$TAG" -c "test -d /app/node_modules/tsx && echo yes || echo no")
    printf '      /app/node_modules/tsx: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ tsx 가 있다\n'
    else printf '  ✗ tsx 가 없다 — tsx 로 도는 도구가 그 자리에서 죽는다\n'; IMGFAIL=1; fi
    # 🔴🔴 **도구 표식이 둘이라 고리로 돈다** — 71번은 row_by_key 로 **한 줄만**
    #    꺼냈다. 그 함수는 맞는 줄을 **이어 붙여** 돌려주므로 두 줄이면 글자가
    #    통째로 깨진다. 🔴 **몇 개를 돌았는지 끝에서 단언한다**(고리가 한 바퀴만
    #    돌면 ㄱ 갈래만 재고 ㄷ 갈래는 **아무 검사도 안 받는다**).
    #    🔵 경로를 **상대로 넘기고** /app/ 를 컨테이너 안에서 붙인다(함정 ⑪).
    #    🔵 yes/no 가 아니라 **센 줄 수**를 받는다 — 0 과 「못 읽음」을 가른다.
    TMRAN=0
    while IFS='|' read -r TK TMK TMF TMWAS TMW; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$KEY" ] || continue
      TMRAN=$((TMRAN+1))
      v=$(dockr run --rm -e M="$TMK" -e F="$TMF" --entrypoint sh "$TAG" -c \
        'p="/app/$F"; if [ -f "$p" ]; then printf "hit %s\n" "$(grep -cF -- "$M" "$p")"; else printf "missing 0\n"; fi' 2>/dev/null | tr -d '\r')
      tst=$(printf '%s' "$v" | awk '{print $1}'); tn=$(printf '%s' "$v" | awk '{print $2}')
      printf '      도구 표식 [%s] in %s — 파일 %s · 그 글자 %s줄 (기대 hit · %s)\n' \
        "$TMK" "$TMF" "${tst:-못 읽음}" "${tn:-?}" "${TMW:-1}"
      if [ "${tst:-}" = "hit" ] && [ "${tn:-0}" -ge 1 ] 2>/dev/null; then
        printf '  ✓ **그 갈래의 코드가 담겼다** (%s줄)\n' "$tn"
        printf '%s\n' "      🔵 앱 이미지는 **같은 작업본에서 같은 실행으로** 굽습니다 — 2절이 그"
        printf '%s\n' "         작업본의 HEAD 와 미커밋 0 을 확인했으므로 앱에도 들어 있습니다."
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
    # 🔴🔴 **81번은 여기가 스칼라(TOOLMARKS_PER_IMAGE_WANT)였다** — 집마다 수가 다르면
    #    한 수로는 못 센다. 🔵 76-build.sh 처럼 **표에서 꺼낸다.**
    TMW=$(field "$(row_by_key "$TOOLMARKS_PER" "$KEY")" 2)
    printf '      이 이미지에서 돈 도구 표식 %s개 (기대 %s)\n' "$TMRAN" "${TMW:-?}"
    if [ -z "${TMW:-}" ]; then
      printf '  ✗ TOOLMARKS_PER 표에 [%s] 줄이 **없다** — 기대값이 빈 글자가 되어 아무것도 안 잰다\n' "$KEY"; IMGFAIL=1
    elif [ "$TMRAN" = "$TMW" ]; then
      printf '  ✓ 도구 표식 %s개를 다 돌았다 (이 집의 자리를 다 가렸다)\n' "$TMW"
    else
      printf '  ✗ 도구 표식을 %s개만 돌았다 — %s개를 기대했다. **한 자리가 아무 검사도 안 받았다**\n' \
        "$TMRAN" "${TMW:-?}"; IMGFAIL=1
    fi
    # ── 🔴 **핵심 파일 표본** — 이미지마다 다른 목록이다(key_files()).
    KF=$(key_files "$KEY"); KFW=$(key_files_want "$KEY")
    if [ -z "${KF:-}" ] || [ -z "${KFW:-}" ]; then
      printf '  ✗ key_files() 에 [%s] 가 **없다** — 그 이미지가 핵심 파일 검사를 **한 번도 안 받는다**\n' "$KEY"; IMGFAIL=1
    else
      ask_files "$TAG" "$KF" "$KFW" "$(repo_name "$RK") 의 핵심 파일"
      printf '%s\n' "      🔵 **괄호가 든 경로가 그 자체로 글롭 잣대**입니다 — 목록을 넘기는 길이"
      printf '%s\n' "         끊기면 그 줄이 **먼저 no 로** 떨어져 「옛 소스가 담겼다」와 갈립니다."
    fi
    # ── 🔴🔴 **/app/drizzle 안 .sql — 집마다 정반대다**
    #    A/S(volume) **0장** · 계측기(none) **0장** · 나머지 다섯은 그 집의 장 수.
    #    🔴 한 잣대로 뭉뚱그리면 **둘 중 하나가 반드시 가짜 ✗** 다(69-deploy.sh 의 경고).
    W=$(img_sql_want "$RK")
    v=$(dock "$TAG" -c "ls /app/drizzle/*.sql 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
    if [ "${W:-0}" = "0" ]; then
      printf '      /app/drizzle 안 .sql: %s개 (🔴 **기대 0** — 이 집은 이미지가 정본이 아니다)\n' "${v:-?}"
      if isnum "${v:-}" && [ "${v:-1}" = "0" ]; then
        printf '  ✓ drizzle/ 이 비어 있다 (A/S 는 볼륨이 정본 · 계측기는 그 폴더를 아예 안 담는다)\n'
      else
        printf '  ✗ drizzle/ 에 .sql 이 %s장 들었다 — 볼륨과 이미지 중 어느 것이 도는지 못 가른다\n' "${v:-?}"; IMGFAIL=1
      fi
    else
      j=$(dock "$TAG" -c "grep -o '\"idx\"' /app/drizzle/meta/_journal.json 2>/dev/null | wc -l"); j=$(printf '%s' "$j" | tr -d ' ')
      printf '      /app/drizzle 안 .sql: %s장 · idx %s개 (기대 %s · %s — 🔴 **이미지가 정본이다**)\n' "${v:-?}" "${j:-?}" "$W" "$W"
      if [ "${v:-x}" = "$W" ] && [ "${j:-x}" = "$W" ]; then
        printf '  ✓ 마이그레이션 %s장이 **이미지 안에** 구워졌다 (목록도 %s개다)\n' "$W" "$W"
        printf '%s\n' "      🔴 **A/S 는 여기가 0장이어야 합니다**(볼륨이 정본) — 한 잣대로 뭉뚱그리면"
        printf '%s\n' "         둘 중 하나가 반드시 가짜 ✗ 입니다."
      else
        printf '  ✗ .sql %s장 · idx %s개다 — %s 를 기대했다\n' "${v:-?}" "${j:-?}" "$W"; IMGFAIL=1
        printf '%s\n' "      🔴 .dockerignore 가 drizzle/ 을 막으면 **빈 폴더가 담기고** 적용이 0건으로"
        printf '%s\n' "         조용히 끝납니다. 🔴 수가 다르면 **옛 소스를 구운 것**입니다."
      fi
    fi
    # ── 🔴🔴 **vendor/dss-ui — 담아야 하는 집이 셋뿐이다**(A/S·휴가·게시판)
    VW=$(tool_wants_vendor "$KEY")
    v=$(dock "$TAG" -c 'if [ -d /app/vendor/dss-ui/src ]; then printf "yes %s\n" "$(ls -1 /app/vendor/dss-ui/src 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    vst=$(printf '%s' "$v" | awk '{print $1}'); vn=$(printf '%s' "$v" | awk '{print $2}')
    printf '      /app/vendor/dss-ui/src: %s (파일 %s개 · 기대 %s)\n' "${vst:-못 읽음}" "${vn:-?}" "$VW"
    if [ "$VW" = "yes" ]; then
      if [ "${vst:-}" = "yes" ] && [ "${vn:-0}" -ge 1 ] 2>/dev/null; then
        printf '  ✓ 이 집 도구에 @dss/ui 가 담겼다 (src 가 그것을 import 한다)\n'
      else
        printf '  ✗ 이 집 도구에 vendor/dss-ui 가 **없다** — Cannot find module 이 난다\n'; IMGFAIL=1
      fi
    else
      if [ "${vst:-}" = "no" ]; then
        printf '  ✓ vendor 를 안 담았다 (🔴 **이 집은 없는 것이 정상**이다 — Dockerfile 에 그 COPY 가 없다)\n'
      else
        printf '  ⚠️ vendor 가 담겼다 — 이 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요\n'
      fi
    fi
    # ── 🔴 **scripts/ — 개선요청만 안 담는다**
    SW=$(tool_wants_scripts "$KEY")
    v=$(dock "$TAG" -c 'if [ -d /app/scripts ]; then printf "yes %s\n" "$(ls -1 /app/scripts 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    sst=$(printf '%s' "$v" | awk '{print $1}'); sn=$(printf '%s' "$v" | awk '{print $2}')
    printf '      /app/scripts: %s (파일 %s개 · 기대 %s)\n' "${sst:-못 읽음}" "${sn:-?}" "$SW"
    if [ "$SW" = "yes" ]; then
      if [ "${sst:-}" = "yes" ] && [ "${sn:-0}" -ge 1 ] 2>/dev/null; then
        printf '  ✓ scripts/ 가 담겼다 (%s개)\n' "$sn"
      else
        printf '  ✗ scripts/ 가 **없다** — 그 안에서 도는 도구 명령이 Missing script 로 죽는다\n'; IMGFAIL=1
      fi
    else
      if [ "${sst:-}" = "no" ]; then
        printf '  ✓ scripts/ 를 안 담았다 (🔴 **개선요청만 그렇다** — Dockerfile 에 그 COPY 가 없다)\n'
      else
        printf '  ⚠️ scripts/ 가 담겼다 — 이 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요\n'
      fi
    fi
    # ── 🔴 drizzle-kit 이 있는가 — 일곱 집 다 npm ci 를 NODE_ENV 없이 돌려 devDep 가 들어온다
    v=$(dock "$TAG" -c "test -d /app/node_modules/drizzle-kit && echo yes || echo no")
    printf '      /app/node_modules/drizzle-kit: %s (기대 yes)\n' "${v:-못 읽음}"
    if [ "${v:-}" = "yes" ]; then printf '  ✓ drizzle-kit 이 있다\n'
    else printf '  ✗ drizzle-kit 이 없다 — **db:migrate 가 그 자리에서 죽는다.** 올리지 마세요\n'; IMGFAIL=1; fi
    # ── 🔴🔴 여기부터 **집마다 갈린다 — A/S 만 더 보는 자리가 넷이다:**
    #       ㄷ 잣대의 scripts/ 둘 · 공용 스키마(vendor/dss-core) · 지운 파일(뒷걸음) ·
    #       /templates(양식 볼륨). 🔵 나머지 여섯 집에는 그 넷이 **없는 것이 정상**이다.
    case "$KEY" in
      astools)
        # 🔵 **ㄷ 잣대가 살아 있는 자리** — import 하는 scripts/ 둘이 이미지 안에도 있는가.
        v=$(dockr run --rm --entrypoint sh "$TAG" -c \
          'set -f; n=0; for f in scripts/lib/delivered-date-sync-survey.ts scripts/lib/requested-due-date-sync-survey.ts; do [ -f "/app/$f" ] && n=$((n+1)); done; echo "n=$n"' 2>/dev/null | tr -d '\r')
        g=$(printf '%s' "$v" | sed -n 's/^n=//p')
        printf '      ㄷ 잣대의 scripts/ 둘: %s개 (기대 2)\n' "${g:-?}"
        if [ "${g:-x}" = "2" ]; then printf '  ✓ 그 둘이 이미지에 담겼다 (scripts/ 가 온전히 담겼다)\n'
        else printf '  ✗ 그 둘이 %s/2 개다 — scripts/ 가 온전히 안 담겼다\n' "${g:-?}"; IMGFAIL=1; fi
        # 🔵 A/S 의 /app/drizzle 는 **위 공통 자리**가 이미 0장으로 쟀다(img_sql_want).
        #    🔴 여기서 또 세지 않는다 — 두 벌로 적으면 한쪽만 고쳐져 어긋난다.
        # 🔴 **공용 스키마가 담겼는가** — 핀이 맞아도 **빈 서브모듈이 담길 수 있다**.
        v=$(dock "$TAG" -c 'd=/app/vendor/dss-core/src/schema; if [ -d "$d" ]; then echo "miss=0"; echo "n=$(ls -1 "$d" | wc -l)"; else echo "miss=1"; fi')
        v=$(printf '%s\n' "$v" | tr -d ' ')
        printf '%s\n' "$v" | sed 's/^/        /'
        c=$(printf '%s\n' "$v" | sed -n 's/^miss=//p'); g=$(printf '%s\n' "$v" | sed -n 's/^n=//p')
        if [ "${c:-1}" != "0" ]; then printf '  ✗ 이미지에 vendor/dss-core 의 스키마 폴더가 **없다** — Cannot find module 이 난다\n'; IMGFAIL=1
        elif [ "${g:-0}" -ge 1 ] 2>/dev/null; then printf '  ✓ 공용 스키마가 담겼다 (파일 %s개)\n' "$g"
        else printf '  ✗ 공용 스키마 폴더가 비었다 — **빈 서브모듈이 담겼다.** 올리지 마세요\n'; IMGFAIL=1; fi
        # 🔴 **일곱 그대로 둔다** — 71번이 셋에서 일곱으로 늘린 자리다. 🔵 이 판에서도
        #    **일곱이 전부 뒷걸음**이다(이번 판이 더한 것은 바로 아래에서 따로 센다).
        #    🔴 **하나라도 빼지 마라** — 서브모듈이 되감긴 날 이 줄만이 그것을 잡는다.
        v=$(dock "$TAG" -c 'for pair in "portal_approval_delegations /app/vendor/dss-core/src/schema/portal-approval-delegations.ts" "portal-approval-delegations /app/vendor/dss-core/src/schema/index.ts" "fault_tags /app/vendor/dss-core/src/schema/repair-case-flowcharts.ts" "confirmed_at /app/vendor/dss-core/src/schema/domestic-order-due-dates.ts" "confirmed_by /app/vendor/dss-core/src/schema/domestic-order-due-dates.ts" "share_doc_relative_path /app/vendor/dss-core/src/schema/procedure-template-nodes.ts" "share_doc_relative_path /app/vendor/dss-core/src/schema/repair-case-flowchart-nodes.ts"; do set -- $pair; if grep -q "$1" "$2" 2>/dev/null; then echo "yes $1"; else echo "no  $1 $2"; fi; done')
        printf '%s\n' "$v" | sed 's/^/        /'
        g=$(printf '%s\n' "$v" | grep -c '^yes ' || true)
        if [ "${g:-0}" = "7" ]; then
          printf '  ✓ **공용 스키마가 일곱 다 담겼다** (🔵 이 판에서는 일곱이 전부 **뒷걸음**이다)\n'
        else
          printf '  ✗ 일곱 중 %s개만 있다 — **옛 공용 스키마가 담겼다.** 올리지 마세요\n' "${g:-0}"; IMGFAIL=1
          printf '%s\n' "      🔴 뒤의 넷(confirmed_* · share_doc_*)만 no 면 **서브모듈이 예순여섯째"
          printf '%s\n' "         핀으로 되감긴 것**입니다 — 그 기능이 통째로 사라집니다(3-ㄱ)."
        fi
        # 🔵 **일흔셋째가 공용 스키마에 더한 것 — 이미지 안에서 센다**(뒷걸음).
        #    🔴 **위 일곱 고리에 끼워 넣지 않았다** — 그 고리는 「공백 없는 낱말 쌍」을
        #       set -- 로 쪼개 읽어서 따옴표가 든 글자를 못 넘긴다. 그래서 TOOLMARKS 와
        #       **같은 길**(-e 로 넘기기)로 따로 묻는다.
        #    🔴 **81번은 여기가 「"DATA", in attachments.ts」였다** — 그 갈래는 일흔째
        #       것이고 이미 올라갔다. 🔵 이 판은 **더 나중 것**(일흔셋째의 표)으로 본다 —
        #       서브모듈이 **거기까지 되감기면** 그 표가 사라진다.
        v=$(dockr run --rm -e M="$AS_ENUM_VALUE" -e F=vendor/dss-core/src/schema/domestic-order-quotes.ts --entrypoint sh "$TAG" -c \
          'p="/app/$F"; if [ -f "$p" ]; then printf "hit %s\n" "$(grep -cF -- "$M" "$p")"; else printf "missing 0\n"; fi' 2>/dev/null | tr -d '\r')
        cst=$(printf '%s' "$v" | awk '{print $1}'); csn=$(printf '%s' "$v" | awk '{print $2}')
        printf '      공용 스키마의 표 [%s] in domestic-order-quotes.ts — 파일 %s · 그 글자 %s줄 (기대 hit · 1 이상)\n' \
          "$AS_ENUM_VALUE" "${cst:-못 읽음}" "${csn:-?}"
        if [ "${cst:-}" = "hit" ] && [ "${csn:-0}" -ge 1 ] 2>/dev/null; then
          printf '  ✓ **공용 스키마에 일흔셋째의 표가 그대로 담겼다** (%s줄 · 되감기지 않았다)\n' "$csn"
        elif [ "${cst:-}" = "hit" ]; then
          printf '  ✗ 그 글자가 **0줄**이다 — **옛 핀의 공용 스키마가 담겼다.** 올리지 마세요\n'; IMGFAIL=1
          printf '%s\n' "      🔴 3-ㄱ 과 3-ㅁ 을 다시 보세요 — 포인터는 맞는데 담긴 것이 옛 것일 수 있습니다."
        elif [ "${cst:-}" = "missing" ]; then
          printf '  ✗ domestic-order-quotes.ts 자체가 이미지에 없다 — **서브모듈이 되감겼거나** vendor 가 온전히 안 담겼다\n'; IMGFAIL=1
        else
          printf '  ✗ 못 읽었다 (받은 값 [%s])\n' "${v:-}"; IMGFAIL=1
          printf '%s\n' "      🔵 **경로 번역부터 의심하세요** — 1-ㄴ 절이 ✓ 였는지 보세요."
        fi
        # 🔵 **지운 파일 둘이 이미지에서도 사라졌는가** (81번에서 그대로 가져왔다 · 뒷걸음)
        #    🔴 작업본에서 없어진 것과 **이미지에 없는 것**은 다른 질문이다 — 옛 소스를
        #       구우면 작업본은 깨끗한데 이미지에만 남는다.
        #    🔵 **같은 줄에서 반대쪽도 센다** — 대신 선 파일은 **있어야** 한다.
        TGI_SEEN=0; TGI_OK=0
        while IFS='|' read -r TK GF RF; do
          [ -n "${TK:-}" ] || continue
          [ "$TK" = "$KEY" ] || continue
          TGI_SEEN=$((TGI_SEEN+1))
          v=$(dockr run --rm -e G="$GF" -e R="$RF" --entrypoint sh "$TAG" -c \
            'set -f; a=no; b=no; [ -f "/app/$G" ] && a=yes; [ -f "/app/$R" ] && b=yes; printf "%s %s\n" "$a" "$b"' 2>/dev/null | tr -d '\r')
          ga=$(printf '%s' "$v" | awk '{print $1}'); gb=$(printf '%s' "$v" | awk '{print $2}')
          printf '      지운 것 [%s] %s (기대 no) · 대신 선 것 [%s] %s (기대 yes)\n' \
            "$GF" "${ga:-못 읽음}" "$RF" "${gb:-못 읽음}"
          if [ "${ga:-}" = "no" ] && [ "${gb:-}" = "yes" ]; then TGI_OK=$((TGI_OK+1))
          elif [ "${ga:-}" = "yes" ]; then
            printf '  ✗ %s 이 **이미지에 아직 있다** — 옛 소스를 구웠다. 올리지 마세요\n' "$GF"; IMGFAIL=1
          else
            printf '  ✗ %s 이 **이미지에 없다** — 지운 자리를 대신할 파일이 안 담겼다\n' "$RF"; IMGFAIL=1
          fi
        done <<ENDTGI
$(rows_of "$TOOLMARK_GONE")
ENDTGI
        printf '      지운 파일 검사 %s개 (기대 %s)\n' "$TGI_SEEN" "$TOOLMARK_GONE_WANT"
        if [ "$TGI_SEEN" = "$TOOLMARK_GONE_WANT" ] && [ "$TGI_OK" = "$TOOLMARK_GONE_WANT" ]; then
          printf '  ✓ 지운 파일 %s장이 이미지에서도 사라졌고 대신 선 파일이 다 담겼다\n' "$TOOLMARK_GONE_WANT"
        else
          printf '  ✗ 본 것 %s · 맞는 것 %s 다 — %s 를 기대했다\n' "$TGI_SEEN" "$TGI_OK" "$TOOLMARK_GONE_WANT"; IMGFAIL=1
        fi
        # 🔵 양식이 이미지에 안 들어갔는가 — 들어갔으면 도장과 계좌번호가 구워진 것이다.
        v=$(dock "$TAG" -c "ls /templates 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
        printf '      /templates 안 파일: %s개 (기대 0 — 양식은 볼륨으로 붙는다)\n' "${v:-?}"
        if isnum "${v:-}" && [ "${v:-1}" = "0" ]; then printf '  ✓ 양식이 이미지에 안 들어갔다\n'
        else printf '  ✗ 이미지 안에 /templates 가 %s개 있다 — 도장·계좌번호가 구워졌다. 사람이 보세요\n' "${v:-?}"; IMGFAIL=1; fi
        # 🔴 **db:preflight 는 A/S 전용이다** — 다른 집에 부르면 Missing script 로 멈춘다.
        npm_probe "$TAG" db:preflight
        npm_probe "$TAG" db:migrate
        printf '%s\n' "      🔵 **이번 판은 db:migrate 가 올릴 것이 0건입니다**(여덟 집 전부)."
        printf '%s\n' "         🔴 **여기서는 어차피 안 올라갑니다** — 개발 PC 에서는 운영 DB 에"
        printf '%s\n' "            못 닿고, 여기서 재는 것은 「그 명령이 **import 까지 가는가**」뿐입니다."
        printf '%s\n' "            src/ 13장이 바뀐 판에서 그 길이 끊기면 **Cannot find module** 로"
        printf '%s\n' "            여기서 드러납니다."
        printf '%s\n' "         🔵 DATABASE_URL 쪽 답이 기대한 답입니다(바깥에 안 닿았다는 뜻입니다)."
        printf '%s\n' "         🔴 **db:migrate 는 오류를 삼키고 exit 1 만 남기는 성질이 있습니다** —"
        printf '%s\n' "            그래서 82-deploy.sh 는 --migrate 뒤에 **수를 다시 세어** ${AS_SQL_WANT} 인지 봅니다."
        ;;
      meterstools)
        # 🔴🔴 **계측기 도구는 drizzle/ 도 drizzle.config.ts 도 안 담는다**[실측 2026-12-07].
        #    🔴 그래서 **db:migrate 를 여기서 부르지 않는다** — 부르면 drizzle-kit 이
        #       설정 파일을 못 찾아 **검사 탓으로 ✗** 가 난다(이미지는 멀쩡한데).
        #    🔵 대신 「그 설정 파일이 **없다**」를 값으로 재어 Dockerfile 과 맞댄다.
        v=$(dock "$TAG" -c "test -f /app/drizzle.config.ts && echo yes || echo no")
        printf '      /app/drizzle.config.ts: %s (🔴 **기대 no** — 그 집 도구는 그것을 안 담는다)\n' "${v:-못 읽음}"
        if [ "${v:-}" = "no" ]; then
          printf '  ✓ drizzle.config.ts 가 없다 (🔵 **그래서 이 이미지로는 db:migrate 를 못 부른다** — 운영에서도 안 부른다)\n'
          printf '%s\n' "      🔵 이 도구가 운영에서 하는 일은 **매일 09:00 의 send-notify** 하나입니다"
          printf '%s\n' "         (nas/jobs/notify-daily.sh 가 compose 의 tools-meters 를 부릅니다)."
          printf '%s\n' "         🔵 **이미지 안에서 그 일을 하는 파일**(scripts/send-notify.ts)은 위"
          printf '%s\n' "            핵심 파일 표본이 물었습니다 — 🔴 nas/jobs/ 쪽은 이미지 밖입니다."
        else
          printf '  ⚠️ drizzle.config.ts 가 **담겼습니다** — 그 집 Dockerfile 이 바뀐 것일 수 있습니다. 사람이 보세요\n'
        fi
        ;;
      *)
        # 🔴 나머지 다섯(포털 · 휴가 · 게시판 · 개선요청 · 재고) — **db:migrate 가 돈다.**
        #    🔴 **db:preflight 는 부르지 않는다** — A/S 에만 있는 명령이고, 부르면
        #       **Missing script** 로 멈춘다(41번의 그 실패).
        npm_probe "$TAG" db:migrate
        printf '%s\n' "      🔵 **이번 판은 db:migrate 가 올릴 것이 0건입니다.** 🔴 여기서 재는 것은"
        printf '%s\n' "         「그 명령이 **import 까지 가는가**」뿐입니다 — 개발 PC 에서는 운영 DB 에"
        printf '%s\n' "         못 닿습니다. DATABASE_URL 쪽 답이 **기대한 답**입니다."
        printf '%s\n' "      🔵 [실측 2026-12-02 · 76번] 휴가·개선요청 도구는 「required params for"
        printf '%s\n' "         Postgres driver」 로, 포털 도구는 「DATABASE_URL is not set」 으로 멈춥니다 —"
        printf '%s\n' "         **같은 뜻의 다른 말**입니다(앞은 drizzle-kit 이, 뒤는 그 집 설정 파일이 던집니다)."
        ;;
    esac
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
# ══ 🔴 묶음 안을 세는 함수 — --go 와 --verify 가 **함께 쓴다** ═══════
# ══════════════════════════════════════════════════════════════════════
#   🔴 **71-build.sh:2430-2513 에서 되살렸다**(73번에는 이 함수가 통째로 없었다 —
#      거기는 마이그레이션이 0건이었다). 🔴 **MIGTAR 변수 · 이 함수 · 「다섯째
#      산출물」 절 · --verify 의 묶음 절이 한 벌이다** — 하나만 되살리면 묶음을
#      만들고도 **안을 한 번도 안 세게** 된다.
#   🔴 **두 벌로 적지 않는다.** 66번은 --go 쪽과 --verify 쪽에 따로 적어 두어
#      기대값이 어긋날 자리가 있었다 — 여기서는 한 함수로 모았다.
#   🔴 tar 를 **grep -q 에 물리지 않는다**(함정 ⑦). 전부 세어서 담는다.
#   🔴🔴 **옛 묶음(2026-11-26 · 135장)과 가르는 줄이 이 함수의 끝에 있다** —
#      크기와 md5 를 **그 값과 맞대어** 같으면 ✗ 를 낸다.
MIGCHK_FAIL=0
migtar_inside() { # 1 묶음 경로
  local a b s j n m sz m5
  MIGCHK_FAIL=0
  s=$(tar -tzf "$1" 2>/dev/null | grep -cE '^drizzle/[0-9]{4}_.*[.]sql$' || true)
  j=$(tar -xzOf "$1" drizzle/meta/_journal.json 2>/dev/null | grep -o '"idx"' | wc -l | tr -d ' ')
  printf '    묶음 안 — .sql %s장 · meta/_journal.json 의 idx %s개 (기대 %s · %s)\n' \
    "${s:-?}" "${j:-?}" "$AS_SQL_WANT" "$AS_SQL_WANT"
  if [ "${s:-x}" = "$AS_SQL_WANT" ] && [ "${j:-x}" = "$AS_SQL_WANT" ]; then
    printf '  ✓ 묶음 안이 %s장이고 목록도 %s개다 (목록에서 빠진 .sql 이 없다)\n' "$AS_SQL_WANT" "$AS_SQL_WANT"
  else
    printf '  ✗ 묶음 안이 .sql %s · idx %s 다 — %s·%s 를 기대했다\n' "${s:-?}" "${j:-?}" "$AS_SQL_WANT" "$AS_SQL_WANT"
    printf '%s\n' "      🔴 목록에 없는 .sql 은 drizzle 이 **아예 모르고**, 적용이 0건으로 조용히 끝납니다."
    printf '%s\n' "      🔴 **134 가 나오면 옛 묶음을 보고 있는 것**입니다(2026-11-25 의 것)."
    MIGCHK_FAIL=$((MIGCHK_FAIL+1))
  fi
  # 🔴 **이번 판이 올릴 장**이 .sql·스냅샷 **짝으로** 들어 있는가.
  n=0; m=0
  for t in $AS_NEW_MIGS; do
    n=$((n+1))
    a=$(tar -tzf "$1" 2>/dev/null | grep -cE "^drizzle/${t}_.*[.]sql" || true)
    b=$(tar -tzf "$1" 2>/dev/null | grep -cE "^drizzle/meta/${t}_snapshot[.]json" || true)
    printf '    묶음 안의 %s — .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-?}" "${b:-?}"
    [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && m=$((m+1))
  done
  if [ "$n" = "$AS_NEW_MIGS_WANT" ] && [ "$m" = "$AS_NEW_MIGS_WANT" ]; then
    printf '  ✓ **이번 판이 올릴 %s장이 묶음 안에 짝으로 있다**\n' "$AS_NEW_MIGS_WANT"
  else
    printf '  ✗ 본 장 %s · 짝으로 있는 장 %s 다 — %s 를 기대했다. **보내지 마세요**\n' "$n" "$m" "$AS_NEW_MIGS_WANT"
    MIGCHK_FAIL=$((MIGCHK_FAIL+1))
  fi
  a=$(tar -tzf "$1" 2>/dev/null | grep -cE "^drizzle/${AS_NEXT_MIG}_.*[.]sql" || true)
  printf '    묶음 안의 %s: %s개 (기대 0)\n' "$AS_NEXT_MIG" "${a:-?}"
  if [ "${a:-1}" = "0" ]; then
    printf '  ✓ 묶음에 %s 가 없다 (마지막이 %s — 적용 대기가 %s건이 된다)\n' "$AS_NEXT_MIG" "$AS_LAST_MIG" "$AS_NEW_MIGS_WANT"
  else
    printf '  ✗ 묶음에 %s 가 **있다** — 이 배포는 %s 까지를 전제로 쓰였다. 멈추고 알릴 것\n' "$AS_NEXT_MIG" "$AS_LAST_MIG"
    MIGCHK_FAIL=$((MIGCHK_FAIL+1))
  fi
  # 🔵 창 안 여덟 — 폴더를 통째로 갈아 끼우므로 .sql 과 스냅샷이 짝인지 본다.
  KEEPIN_MISS=""; KEEPIN_SEEN=0
  for t in $AS_KEEP_MIGS; do
    KEEPIN_SEEN=$((KEEPIN_SEEN+1))
    a=$(tar -tzf "$1" 2>/dev/null | grep -cE "^drizzle/${t}_.*[.]sql" || true)
    b=$(tar -tzf "$1" 2>/dev/null | grep -cE "^drizzle/meta/${t}_snapshot[.]json" || true)
    printf '      %-6s .sql %s · 스냅샷 %s\n' "$t" "${a:-0}" "${b:-0}"
    [ "${a:-0}" -ge 1 ] 2>/dev/null || KEEPIN_MISS="$KEEPIN_MISS $t(sql)"
    [ "${b:-0}" -ge 1 ] 2>/dev/null || KEEPIN_MISS="$KEEPIN_MISS $t(snapshot)"
  done
  if [ "$KEEPIN_SEEN" = "$AS_KEEP_MIGS_WANT" ] && [ -z "${KEEPIN_MISS:-}" ]; then
    printf '  ✓ 묶음에 창 안 %s장의 .sql 과 스냅샷이 다 있다 (폴더를 통째로 갈아 끼워도 안전하다)\n' "$AS_KEEP_MIGS_WANT"
  else
    printf '  ✗ 본 것 %s장 · 묶음에서 빠진 것:%s\n' "$KEEPIN_SEEN" "${KEEPIN_MISS:- 없음}"
    MIGCHK_FAIL=$((MIGCHK_FAIL+1))
  fi
  # 🔴 묶음 안의 장이 기대한 생김새인가 — **보내는 것은 저장소가 아니라 이 묶음이다.**
  #    🔴🔴 과녁이 **ADD VALUE** 다(71번은 ADD COLUMN 이었다) — 그대로 베끼면 멀쩡한
  #       판이 ✗ 가 된다. 🔵 **ADD COLUMN 은 0 을 같은 줄에서 함께** 센다.
  n=0; m=0
  for t in $AS_NEW_MIGS; do
    n=$((n+1))
    NM=$(tar -tzf "$1" 2>/dev/null | grep -E "^drizzle/${t}_.*[.]sql" | head -1)
    if [ -z "${NM:-}" ]; then
      printf '  ✗ 묶음 안의 %s 을 못 읽었다\n' "$t"; MIGCHK_FAIL=$((MIGCHK_FAIL+1)); continue
    fi
    TB=$(tar -xzOf "$1" "$NM" 2>/dev/null)
    traw=$(printf '%s\n' "$TB" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tnet=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tins=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'INSERT INTO' || true)
    tupd=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -v 'ON UPDATE' | grep -c 'UPDATE ' || true)
    tct=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'CREATE TABLE' || true)
    tac=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'ADD COLUMN' || true)
    tav=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'ADD VALUE' || true)
    trn=$(printf '%s\n' "$TB" | grep -ciE 'RENAME' || true)
    ten=$(printf '%s\n' "$TB" | grep -cF "$AS_ENUM_NAME" || true)
    tev=$(printf '%s\n' "$TB" | grep -cF "$AS_ENUM_VALUE" || true)
    printf '    묶음 안 %s — 지우는 문장 날것 %s/걷은뒤 %s(기대 0) · ADD VALUE %s(기대 0) · ADD COLUMN %s(기대 0)\n' \
      "$t" "${traw:-?}" "${tnet:-?}" "${tav:-?}" "${tac:-?}"
    printf '      INSERT %s(기대 0) · UPDATE %s(기대 0) · CREATE TABLE %s(기대 1 이상) · RENAME %s(기대 0) · 표 이름 %s · %s\n' \
      "${tins:-?}" "${tupd:-?}" "${tct:-?}" "${trn:-?}" "${ten:-?}" "${tev:-?}"
    if [ "${tnet:-x}" = "0" ] && [ "${tins:-1}" = "0" ] && [ "${tupd:-1}" = "0" ] \
       && [ "${tct:-0}" -ge 1 ] 2>/dev/null && [ "${trn:-1}" = "0" ] \
       && [ "${tav:-1}" = "$AS_ADDVALUE_WANT" ] && [ "${tac:-1}" = "$AS_ADDCOL_WANT" ] \
       && [ "${ten:-0}" -ge 1 ] 2>/dev/null && [ "${tev:-0}" -ge 1 ] 2>/dev/null; then
      m=$((m+1))
    else
      printf '  ✗ 묶음 안의 %s 이 기대와 다르다 — 보내지 마세요\n' "$t"; MIGCHK_FAIL=$((MIGCHK_FAIL+1))
    fi
  done
  if [ "$n" = "$AS_NEW_MIGS_WANT" ] && [ "$m" = "$AS_NEW_MIGS_WANT" ]; then
    printf '  ✓ 묶음 안의 %s장이 **enum 값을 더하기만 한다** (자료를 안 건드린다)\n' "$AS_NEW_MIGS_WANT"
    printf '%s\n' "      🔵 **같은 판에서 그 값을 안 씁니다**(INSERT·UPDATE 가 0) — 그래서"
    printf '%s\n' "         「새 enum 값을 같은 트랜잭션에서 쓰면 멈춘다」에 안 걸립니다."
  fi
  # 🔴🔴 **옛 묶음(2026-11-26 · 135장)과 가른다** — 지문으로만 갈린다.
  sz=$(stat -c %s "$1" 2>/dev/null || wc -c < "$1")
  m5=$(md5sum "$1" | awk '{print $1}')
  printf '    지문 — %s바이트 · md5 %s\n' "${sz:-?}" "${m5:-?}"
  printf '    옛 묶음(2026-11-26 · 135장) — %s바이트 · md5 %s\n' "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
  if [ "${m5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    printf '  ✗ 🔴🔴 **이것은 2026-11-25 의 묶음입니다**(134장) — 이번 것이 아닙니다. 보내지 마세요\n'
    MIGCHK_FAIL=$((MIGCHK_FAIL+1))
  elif isnum "${sz:-}" && [ "${sz:-0}" -gt "$OLD_MIGTAR_SIZE" ] 2>/dev/null; then
    printf '  ✓ 옛 묶음과 md5 가 다르고 **크기도 더 크다** (0134 와 그 스냅샷이 늘었다)\n'
  else
    printf '  ⚠️ md5 는 다른데 크기가 %s 로 옛 것(%s)보다 안 큽니다 — **사람이 보세요**\n' "${sz:-?}" "$OLD_MIGTAR_SIZE"
    printf '%s\n' "      🔵 gzip 의 압축률 때문에 드물게 그럴 수 있습니다. 🔴 다만 위의 「.sql 135장」이"
    printf '%s\n' "         ✓ 였는지 **꼭 다시 보세요** — 그 줄이 진짜 판정입니다."
  fi
}

# ══════════════════════════════════════════════════════════════════════
# ── 🔴 --verify : **이미 구운 열다섯을 다시 재기만 한다** ────────────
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
  # 🔴 **묶음 함수도 같은 까닭으로 묻는다** — 71번에서 되살린 것이라 자리가 어긋나기 쉽다.
  if ! command -v migtar_inside >/dev/null 2>&1; then
    printf '  ✗ migtar_inside 함수가 **없다** — 묶음을 한 번도 안 세게 된다. 아무것도 안 쟀다\n'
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
    printf '\n%s\n' "════════ 82-deploy.sh 의 TARS 에 넣을 줄 (tar 에서 다시 쟀습니다) ════════"
    printf '%s' "$TARTABLE"
  fi
  # 🔴 **묶음도 다시 만들지 않는다** — 만들면 md5 가 바뀐다. 있으면 **열어서 재고**
  #    지문 줄만 찍는다. 🔵 71-build.sh:2574-2588 에서 되살린 절이다.
  printf '\n%s\n' "════════ 묶음 — **다시 만들지 않고 열어서만 잽니다** ════════"
  if [ -f "$MIGTAR" ]; then
    msz=$(stat -c %s "$MIGTAR" 2>/dev/null || wc -c < "$MIGTAR")
    mm5=$(md5sum "$MIGTAR" | awk '{print $1}')
    printf '    as-migrations.tar.gz %s바이트 · md5 %s\n' "${msz:-?}" "${mm5:-?}"
    migtar_inside "$MIGTAR"
    if [ "$MIGCHK_FAIL" != "0" ]; then VFAIL=$((VFAIL + MIGCHK_FAIL)); fi
    printf '\n%s\n' "════════ 82-deploy.sh 의 묶음 값 둘 (묶음에서 다시 쟀습니다) ════════"
    printf '%s\n' "MIGTAR_SIZE=${msz}"
    printf '%s\n' "MIGTAR_MD5=${mm5}"
  else
    printf '  ⚠️ 묶음이 아직 없습니다 (--go 전이면 정상입니다) — %s\n' "$MIGTAR"
  fi
  printf '\n'
  if [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && [ "$VFAIL" = "0" ]; then
    printf '%s\n' "✅ --verify 전부 통과입니다. **아무것도 안 굽고 안 바꿨습니다.**"
    exit 0
  fi
  printf '%s\n' "🔴 ✗ 가 남아 있습니다 (앞 절 ✗ $FAIL · ? $UNK · 이미지·묶음 $VFAIL)"
  printf '%s\n' "   🔵 **검사 자신을 먼저 의심하세요** — 1-ㄴ 절(경로 번역)이 ✓ 였는지 보세요."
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
printf '%s\n' "🔵 **열다섯입니다 — 역대 최대.** 60~120분쯤 걸릴 수 있습니다 — 중간에 끊지 마세요."
printf '%s\n' "🔵 **묶음은 안 만듭니다** — 여덟 집 다 올릴 .sql 이 0건입니다."
printf '%s\n' "🔵 dev 서버 여덟과 DB 둘(5442·5444)은 **켜 둔 채로 둬도 됩니다** — .dockerignore 가"
printf '%s\n' "   .next 를 막고(5-ㄴ), 이 파일은 호스트의 npm run build 를 한 번도 안 부릅니다."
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
  if [ "$TGT" = "-" ]; then
    printf '    스테이지: 기본(runner)\n'
    ( cd "$DIR" && docker build -t "$TAG" . ) </dev/null 2>&1 | tee "$LOG" | tail -3
    RC=${PIPESTATUS[0]}
  else
    printf '    스테이지: --target %s\n' "$TGT"
    ( cd "$DIR" && docker build --target "$TGT" -t "$TAG" . ) </dev/null 2>&1 | tee "$LOG" | tail -3
    RC=${PIPESTATUS[0]}
  fi
  if [ "${RC:-1}" = "0" ]; then
    printf '  ✓ 구웠다\n'
  else
    printf '  ✗ 굽기 실패 — %s 를 보세요\n' "$LOG"; BFAIL=$((BFAIL+1))
    printf '%s\n' "      🔵 **vendor 를 먼저 의심하세요** — vendor/dss-core 나 vendor/dss-ui 가"
    printf '%s\n' "         비어 있으면 Module not found 로 죽습니다(3-ㄷ)."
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
        printf '%s\n' "         바뀌면 정상적으로도 이만큼 뜁니다. 🔴 다만 이번 판은 package.json ·"
        printf '%s\n' "         package-lock.json 이 **0줄** 바뀌었습니다(5-ㄷ) — 그래서 strict 입니다."
        printf '%s\n' "         🔵 **지난 판 바이트는 71번(2026-11-25) 것**이라 하루 차이입니다 —"
        printf '%s\n' "            그 사이 베이스 이미지가 바뀌었을 확률이 낮습니다. 까닭을 모르면"
        printf '%s\n' "            **멈추고 알리세요.**"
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

# ══════════════════════════════════════════════════════════════════════
# ── 🔵 **열여섯째 산출물 자리 — A/S 마이그레이션 묶음**(이번 판은 안 만든다) ──
# ══════════════════════════════════════════════════════════════════════
#   🔴 **A/S 만 그렇다.** A/S 도구의 /app/drizzle 은 **비어 있고**(inside_check 가 값으로
#      쟀다) 운영에서는 거기에 /volume1/dss/as-migrations 가 붙는다 — 새 .sql 은
#      **이 묶음으로만** 간다. 🔴 안 보내면 적용이 0건으로 **조용히** 끝나고 겉으로는
#      성공으로 보인다(31·39번이 겪었다).
#   🔵 **이번 판은 올릴 .sql 이 0건이라 안 만든다.** 🔴 **절을 지우지 않았다** —
#      73·72·70·69·68·67 번에는 이 절이 통째로 없었고, 1건이 생긴 74·77번이 그것을
#      71번에서 **다시 꺼내 와야** 했다. **베껴 쓰면서 이 절을 빠뜨리는 것이**
#      **다음 1건짜리 판의 가장 큰 위험**이다.
#   🔵 71번은 「다섯째 산출물」이었고 81번은 「셋째」였다 — 이번엔 이미지가 열다섯이라
#      **열여섯째**다. 하는 일은 같다.
#   🔵 **나머지 집들은 묶음을 아예 안 쓴다** — .sql 이 **도구 이미지 안에** 구워져 간다.
printf '\n%s\n' "════════ 열여섯째 산출물 자리 — A/S 마이그레이션 묶음 ($AS_SQL_WANT 장) ════════"
printf '%s\n' "🔴 **A/S 는 .sql 이 볼륨에서 돕니다** — 이미지로 안 가므로 이 묶음이 **유일한 길**입니다."
MIGOK=1; msz=""; mm5=""
# 🔴 옛 판의 묶음이 남아 있을 수 있다 — **지우고 다시 만든다.**
rm -f "$MIGTAR" 2>/dev/null
# ── 🔵🔵 **이번 판의 관문** — 올릴 .sql 이 0건이면 **안 만들고 돌아선다**
#    🔴 **절을 지우지 않았다.** 1건이 생기는 날 AS_NEW_MIGS_WANT 만 올리면 다시 돈다.
#    🔴 **BFAIL 을 안 올린다** — 아래 else 가지(못 만든 것)와 뜻이 정반대다.
if [ "${AS_NEW_MIGS_WANT:-0}" = "0" ]; then
  printf '%s\n' "  🔵 **이번 판은 묶음을 안 만듭니다** — 올릴 .sql 이 **0건**입니다."
  printf '%s\n' "     🔵 운영의 볼륨은 이미 ${AS_SQL_WANT}장이고, 82-deploy.sh 의 place_migs 가"
  printf '%s\n' "        맨 앞 관문에서 **읽기만 하고 돌아섭니다.**"
  printf '%s\n' "     🔴 **incoming 의 일흔셋째 묶음은 그대로 둡니다** — 지우지도 덮지도 마세요."
  printf '%s\n' "     🔵 꼬리말의 MIGTAR_SIZE·MIGTAR_MD5 두 줄도 **빈 값 그대로** 둡니다."
  MIGOK=0
# 🔴 **tar 는 상대경로로 묶는다** — 작업 폴더로 들어가 drizzle 만 넘긴다.
#    드라이브 문자가 섞이면 tar 가 그것을 **원격 호스트 이름**으로 읽어 깨진다.
elif ( cd "$ASD" && tar -czf "$MIGTAR" drizzle ) </dev/null; then
  msz=$(stat -c %s "$MIGTAR" 2>/dev/null || wc -c < "$MIGTAR")
  mm5=$(md5sum "$MIGTAR" | awk '{print $1}')
  printf '  ✓ as-migrations.tar.gz (%s바이트)\n' "$msz"
  printf '    md5  %s\n' "$mm5"
  printf '%s\n' "    🔵 71번(134장)의 묶음은 ${OLD_MIGTAR_SIZE}바이트였습니다 — 0134 와 그 스냅샷이"
  printf '%s\n' "       늘어 **그보다 큰 것이 정상**입니다(아래가 값으로 가릅니다)."
else
  printf '  ✗ 묶음을 못 만들었다 — 🔴 **A/S 는 묶음이 필수다**\n'
  BFAIL=$((BFAIL+1)); MIGOK=0
fi
if [ "$MIGOK" = "1" ]; then
  migtar_inside "$MIGTAR"
  if [ "$MIGCHK_FAIL" != "0" ]; then BFAIL=$((BFAIL + MIGCHK_FAIL)); fi
  MIGLINE="as-migrations.tar.gz|${msz}|${mm5}|-"
fi

printf '\n%s\n' "────────────────────────────────────────────────────────────"
printf '  본 줄 %s / %s · 구운 것 %s / %s · **안을 실제로 센 횟수 %s** · 묶음 %s · 실패 %s\n' \
  "$BUILD_SEEN" "$HOWMANY" "$BUILT" "$HOWMANY" "$INSIDE_RAN" "$MIGOK" "$BFAIL"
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
  printf '%s\n' "       (이름|바이트|md5|Config 지문 — 82-deploy.sh 의 TARS 에 넣을 꼴입니다)"
  if [ -n "${TARTABLE:-}" ]; then printf '%s' "$TARTABLE"
  else printf '%s\n' "       (tar 가 한 줄도 없습니다 — 하나도 안 구워졌다는 뜻입니다.)"; fi
  if [ -n "${MIGLINE:-}" ]; then
    printf '%s\n' "       MIGTAR_SIZE=${msz}"
    printf '%s\n' "       MIGTAR_MD5=${mm5}"
  else
    printf '%s\n' "       (묶음 줄이 없습니다 — 묶음이 안 만들어졌다는 뜻입니다.)"
  fi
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
# 🔴 **서브모듈 아홉도 본다** — dss-ui 가 더러워지면 다음에 안 구워진다.
#    🔵 여덟 집의 dss-ui + A/S 의 dss-core 다(81번은 둘이었다).
for p in "$COREDIR:vendor/dss-core(A/S)" "$UIDIR:vendor/dss-ui(A/S)" \
         "$(repo_dir inventory)/vendor/dss-ui:dss-ui(재고)" \
         "$(repo_dir leave)/vendor/dss-ui:dss-ui(휴가)" \
         "$(repo_dir board)/vendor/dss-ui:dss-ui(게시판)" \
         "$(repo_dir improvements)/vendor/dss-ui:dss-ui(개선요청)" \
         "$(repo_dir meters)/vendor/dss-ui:dss-ui(계측기)" \
         "$(repo_dir approvals)/vendor/dss-ui:dss-ui(승인함)" \
         "$(repo_dir auth)/vendor/dss-ui:dss-ui(포털)"; do
  pd=${p%%:*}; pn=${p#*:}
  d=$(git -C "$pd" status --porcelain=v1 2>/dev/null | wc -l | tr -d ' ')
  if [ "${d:-1}" = "0" ]; then printf '  ✓ %s 미커밋 0줄\n' "$pn"
  else printf '  ⚠️ %s 에 미커밋이 %s줄 생겼다 — 사람에게 알리세요\n' "$pn" "$d"; fi
done
printf '%s\n' "  🔵 **tar 는 이미 구워졌습니다** — 되돌릴지 그대로 둘지는 사람이 정하세요."

# ══ 🔴 82-deploy.sh 에 붙여 넣을 표 ═══════════════════════════════════
printf '\n%s\n' "════════ 82-deploy.sh 에 붙여 넣을 것 (TARS **열다섯 줄**) ════════"
printf '%s' "$TARTABLE"
printf '%s\n' "  🔴 위 **열다섯 줄**로 TARS 를 통째로 갈아 끼웁니다 — 지금은 **비어 있습니다.**"
printf '%s\n' "  🔵 **묶음 값 둘(MIGTAR_SIZE·MIGTAR_MD5)은 빈 값 그대로 둡니다** — 이번 판은"
printf '%s\n' "     묶음을 안 만듭니다(0건). 🔴 **채우지 마세요** — 채우면 incoming 에 남아 있는"
printf '%s\n' "     일흔셋째의 묶음을 다시 푸는 꼴이 되고, 「이번 판이 묶음을 보냈다」는 거짓이 남습니다."
printf '%s\n' "  🔴 **NAS 에서 재서 채우지 마세요** — 자기가 잰 값으로 자기를 재면 영영 통과합니다."
printf '%s\n' "  🔵 그리고 위 **열다섯 줄의 바이트를 README 에 적어 두세요** — 다음 판이 ①번"
printf '%s\n' "     크기 견주기에 그 값을 씁니다. 🔴 **게시판 도구는 이번이 처음 적히는 값입니다.**"
printf '\n%s\n' "✅ 열다섯을 다 구웠습니다(묶음은 안 만듭니다). 산출물이 여기 있습니다:"
printf '%s\n' "    $OUT"
ls -1 "$OUT" 2>/dev/null | sed 's/^/      /'
printf '\n%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' "🔴 **올리는 차례 — tar 열다섯**(🔵 묶음 없음 · 양식 없음)"
printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' "  🔴 PowerShell 경로는 **슬래시**로 적습니다. 역슬래시는 bash·scp 가 먹습니다."
printf '%s\n' "  🔴 **Tee-Object 로 로그를 받지 마세요** — PowerShell 이 UTF-16 으로 써서"
printf '%s\n' "     나중에 grep 이 한 줄도 못 찾습니다. NAS 쪽 로그 파일을 보세요."
printf '%s\n' "  🔴 **-O 를 빼지 마세요** — DSM 에 sftp 서버가 없어 -O 없이는 실패합니다."
printf '%s\n' ""
printf '%s\n' "  ① (개발 PC · PowerShell) **스크립트부터 올린다**"
printf '%s\n' "       cd \"C:/Users/희만/Desktop/Development/dss-deploy/nas/setup\""
printf '%s\n' "       scp -O 82-deploy.sh dss-nas:/volume1/dss/setup/"
printf '%s\n' "       Get-FileHash -Algorithm MD5 82-deploy.sh"
printf '%s\n' "     🔴 **TARS 열다섯 줄을 먼저 채운 뒤에 올리세요.**(묶음 값 둘은 빈 값 그대로)"
printf '%s\n' "     🔴 **DSM 터미널은 긴 명령을 잘라 먹습니다** — 그래서 NAS 것은 스크립트"
printf '%s\n' "        파일로 올리고 **md5 를 맞댑니다.** 82-deploy.sh 가 돌 때 제 md5 를"
printf '%s\n' "        스스로 찍으니 위 Get-FileHash 값과 **눈으로 맞대세요.**"
printf '%s\n' ""
printf '%s\n' "  ② (NAS 터미널(SSH)) 지금 상태를 잰다 — 아직 아무것도 안 바뀐다"
printf '%s\n' "       sudo -i"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh            ← --check"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh --count    ← 올리기 전 수"
printf '%s\n' ""
printf '%s\n' "  ③ (개발 PC · PowerShell) **tar 열다섯을 보낸다 — 한 줄에 하나씩**"
printf '%s\n' "       cd \"$(printf '%s' "$OUT" | sed 's|^/c/|C:/|')\""
SCP_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  SCP_SEEN=$((SCP_SEEN+1))
  printf '%s\n' "       scp -O $(tar_name "$(field "$r" 3)") dss-nas:/volume1/dss/images/"
done <<ENDSCP
$(rows_of "$IMAGES")
ENDSCP
printf '%s\n' "     (보낼 tar $SCP_SEEN / $HOWMANY · 🔵 **묶음 없음**)"
printf '%s\n' "     🔵🔵 **이번 판은 묶음을 안 보냅니다** — 올릴 .sql 이 **0건**입니다."
printf '%s\n' "        🔴 **setup/incoming/ 에 손대지 마세요.** 거기 일흔셋째가 어제 보낸"
printf '%s\n' "           ${AS_SQL_WANT}장짜리가 있고, **그대로 두는 것이 맞습니다**(이미 적용됐습니다)."
printf '%s\n' "        🔵 82-deploy.sh 의 place_migs 가 맨 앞 관문에서 **읽기만 하고 돌아섭니다.**"
printf '%s\n' "     🔴 **옛 폴더(_images-58 … _images-81)의 as-migrations.tar.gz 를 보내지 마세요** —"
printf '%s\n' "        보낼 묶음이 **아예 없는 판**입니다."
printf '%s\n' ""
printf '%s\n' "  ④ (NAS 터미널(SSH)) **들여놓고 → 다시 재고 → DB 를 올리고 → 앱을 갈아 끼운다**"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh --preload"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh            ← 다시 --check"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh --migrate  🔵 **DB 는 안 바뀐다**(도구 태그만 간다)"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh --go       ⏱ 정지 창 (앱 **여덟**)"
printf '%s\n' "       bash /volume1/dss/setup/82-deploy.sh --count    ← 올린 뒤 수"
printf '%s\n' "     🔵 **--migrate 가 하는 일**: 덤프 **일곱** → compose 사본 → **A/S 볼륨을 읽기만"
printf '%s\n' "        하고**(${AS_SQL_WANT}장 그대로) → **도구 태그 일곱을 갈고** → A/S 는 db:preflight 로"
printf '%s\n' "        **대기 0건**을 값으로 받고 → db:migrate **여섯** → **수가 전부 그대로인지**"
printf '%s\n' "        확인하고 → **표 ${AS_ENUM_VALUE} 가 아직 있는지**를 값으로 봅니다(뒷걸음)."
printf '%s\n' "     🔴🔴 **0건인데도 --migrate 를 건너뛰지 마세요** — 거기서 **도구 태그 일곱을 갑니다.**"
printf '%s\n' "        🔴 안 갈면 운영의 도구가 **옛 몸통**으로 돕니다 — 포털의 check:notify ·"
printf '%s\n' "           계측기의 send-notify · 게시판의 cleanup:orphans 가 그 안의 소스로 돕니다."
printf '%s\n' ""
printf '%s\n' "🔴 **되돌리기**: --rollback 은 앱 **여덟**을 옛 태그로 되돌립니다."
printf '%s\n' "   🔵 도구는 새 판 그대로 둡니다(39·41~81번과 같은 판단)."
printf '%s\n' "   🔵🔵 **이번 판은 되돌리기가 깨끗합니다** — DB 를 한 글자도 안 바꿨으므로"
printf '%s\n' "      **앱만 옛 태그로 되돌리면 지금 상태와 똑같아집니다.**"
printf '%s\n' "      🔵 78·79·80·81번도 그랬습니다 — **다섯 판 연속**으로 DB 를 안 건드립니다."
printf '%s\n' "────────────────────────────────────────────────────────────"
printf '\n%s\n' "🔴🔴🔴 **82-deploy.sh 에 넣을 값 (다시 찍습니다 — 여기만 복사해도 됩니다)**"
printf '%s\n' "── TARS 열다섯 줄"
printf '%s' "$TARTABLE"
printf '%s\n' "── 묶음 값 둘 (TARS 가 아니라 **따로 있는 변수**다)"
printf '%s\n' "MIGTAR_SIZE=${msz}"
printf '%s\n' "MIGTAR_MD5=${mm5}"
printf '%s\n' "🔴🔴🔴 위를 82-deploy.sh 에 **그대로** 적은 뒤 scp 하세요."
