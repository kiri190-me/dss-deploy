#!/bin/bash
# dss-deploy/nas/setup/84-deploy.sh — 여든째 배포 (2026-12-10)
#
# 🔴 **NAS 에서 돈다.** DSM 터미널에서 sudo -i 뒤에 부른다.
#     bash /volume1/dss/setup/84-deploy.sh            ← --check (기본 · 아무것도 안 바꾼다)
#     bash /volume1/dss/setup/84-deploy.sh --count
#     bash /volume1/dss/setup/84-deploy.sh --preload
#     bash /volume1/dss/setup/84-deploy.sh --migrate  🔴🔴 **DB 가 바뀐다**(.sql **1건** ·
#                                                     🔴 **운영 자료를 덮어쓰는 UPDATE 가 둘**)
#     bash /volume1/dss/setup/84-deploy.sh --go
#     bash /volume1/dss/setup/84-deploy.sh --rollback
#
#   🔴 **DSM 터미널은 긴 명령을 잘라 먹는다.** 그래서 NAS 것은 **스크립트 파일로
#      올리고 md5 를 맞댄다** — 이 파일은 돌 때 **제 md5 를 스스로 찍는다.**
#      개발 PC 에서 「Get-FileHash -Algorithm MD5 84-deploy.sh」 로 찍은 값과
#      **눈으로 맞대고** 나서 모드를 쓰기 시작하라. 다르면 **올리다 잘린 것**이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **맨 먼저 — 어느 판을 왜 베꼈는가**
# ══════════════════════════════════════════════════════════════════════
#   이 파일은 **83-deploy.sh(일흔아홉째 · 2026-12-09)를 복사해 값을 고친 것**이다
#   (2026-11-19 결정 — 「배포본은 복사하고 값만 고친다. 검사는 하나도 안 뺀다.
#   diff 가 곧 검수다」).
#   🔴 **검수하는 길은 「diff 83-deploy.sh 84-deploy.sh」 하나다.**
#
#   ── 🔴🔴 **81번이 아니라 83번을 베낀 까닭** ──────────────────────────
#   81번은 **이번과 같은 집**(A/S 하나)이라 값의 꼴이 거기 다 있다. 그런데도
#   **구조는 83번**에서 가져왔다:
#     ㄱ) 🔴🔴 **83번에만 들어 있는 고침이 있고, 이번 판이 그 가지를 탄다.**
#        커밋 6682cd5(2026-12-08)의 img_sql_want() 고침이 83번에 업혀 있다 —
#        그 함수가 MIGS 표의 「도는 자리」를 **일곱째 칸이 아니라 다섯째 칸**에서
#        읽어 **도구 이미지 안 .sql 기대값이 집마다 0 으로** 떨어졌고 운영
#        --preload 에서 **가짜 ✗ 다섯**이 났다.
#        🔴 **A/S 는 그 기대값이 「0장」인 쪽**이다(볼륨이 정본) — 틀리면
#        **가짜 ✗ 가 아니라 진짜 결함을 놓치는 쪽**으로 샌다.
#     ㄴ) 🔵 83번도 **집이 하나**라 겉꼴이 이번과 같다. 81번을 베끼면 「값만 고친다」가
#        아니라 **두 판 묵은 몸통으로 되돌아가는 일**이 된다.
#   🔵 **A/S 쪽 값의 꼴은 81·82번에서 가져왔다** — SITES·TOOLS·MIGS 의 생김새 ·
#      묶음 한 벌(MIGDIR · MIGTAR · place_migs · 3-ㄴ · 6-ㄷ) · db:preflight ·
#      --count 의 자리들이 거기 있다. **값만** 가져왔고 **구조는 83번**이다.
#   🔴 **대신 치른 값** — 83번이 「휴가 전용」으로 걷어냈던 **A/S 전용 절을 되살렸다**:
#      MIGDIR·MIGTAR 변수 · place_migs() · 3-ㄴ 의 묶음 절 · 6-ㄷ · db:preflight ·
#      2-ㄷ 의 **볼륨** 절(83번은 그 자리가 **이미지** 절이었다).
#
#   ── 🔴 83번과 **다른 것 아홉** ───────────────────────────────────────
#        | 83번(일흔아홉째)        | 84번(이번)
#     집  | 하나(휴가 · dss-leave)  | 🔴 **하나**(A/S 관리 · dss-as)
#     도구 | 하나(휴가 도구)         | 🔵 **하나**(A/S 도구)
#     tar  | 둘                      | 🔵 **둘** + 🔴 **묶음 하나**
#     DB   | 2건(.sql 5 → 7)         | 🔴 **1건**(.sql 136 → 137)
#     .sql 도는 자리 | **이미지 안**  | 🔴🔴 **볼륨**(/volume1/dss/as-migrations)
#     묶음 | 개념 자체가 없었다      | 🔴🔴 **보내고 푼다**(as-migrations.tar.gz)
#     db:preflight | 안 부른다       | 🔴 **부른다**(A/S 에만 있는 명령)
#     안 건드리는 집 | 아홉          | 🔵 **아홉**(목록의 내용이 다르다)
#     DB 를 바꾸는 꼴 | 더하기만 한다 | 🔴🔴 **운영 자료를 덮어쓴다**(UPDATE 둘)
#
#   ── 🔴🔴 **이 판이 83번과 가장 크게 다른 자리 — 자료를 덮어쓴다** ─────
#   83번도 DB 를 바꿨지만 **더하기만** 했다(표 하나 · 칸 둘 · 기존 줄은 한 줄도 안
#   건드림). 🔴 **이 판은 다르다**:
#     · **repair_labor_settings** 의 공수시간을 **조건 없이** 덮어쓴다 —
#       investigation_hours = 10 · outgoing_inspection_hours = 3.
#       🔴 **T/C 는 22h → 13h 라 기본 작업비가 ₩900,000 줄어든다**(2026-12-10 결정 ·
#       **의도한 변화**다).
#     · **quotes** 에서 investigation_excluded 가 켜진 **옛 견적서**에
#       outgoing_inspection_excluded 를 켠다(`is_deleted` 를 **안 본다**).
#   🔴🔴 **그래서 --check 에 8절이 생겼다** — SELECT 만 던져 **운영에서 달라질 것**을
#      숫자로 보여 준다. 🔵 사람이 --migrate 로 갈지를 **그 숫자를 보고** 정한다.
#   🔴 **DBPHASE(TODO/DONE)는 이 판에서도 실제로 갈린다**(136 → 137).
#   🔴🔴 **되돌리기가 83번보다 더 나쁘다** — --rollback 은 앱만 되돌리고
#      **칸과 enum 값은 남으며**, 🔴 **공수시간과 옛 견적서의 체크는 되돌아가지 않는다.**
#      🔵 남아도 옛 앱이 깨지지는 않는다(옛 코드는 새 칸을 안 읽는다). 🔴 다만
#      **공수시간은 옛 앱도 읽는다** — T/C 의 기본 작업비가 줄어든 채로 남는다.
#      🔴 **--migrate 가 덤프를 먼저 뜬다** — 되돌릴 길은 그 덤프뿐이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **「왜 없는가」를 적어 두는 절 다섯**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **휴가 · 포털 · 개선요청 · 게시판 · 재고 · 계측기 · 승인함이 올라가지 않는다.**
#      일곱 집은 **이번 범위에 한 줄도 없다**[실측 2026-12-10].
#      🔵 **그 집들은 「안 건드리는 집」으로 내려갔다** — KEEP_BOXES 가 아홉이고
#         MIGS_KEEP 이 여섯이다. 🔴 **안 재는 것이 아니라 「안 달라졌는가」를 잰다.**
#      🔴 다시 올리는 판에서는 **82-deploy.sh 에서 통째로 되살려라** — SITES·TOOLS·
#         TARS·tar2tag 네 자리와 집마다 다른 자리 다섯(drizzle 도는 자리 · vendor ·
#         scripts · public · 도구 스테이지 유무)을 함께 옮겨야 한다.
#   ② 🔴🔴 **마이그레이션 묶음 절이 83번에는 없었고 — 이 판에서 되살렸다.**
#      82·81·77·71번에는 **MIGTAR 변수 · place_migs() · 3-ㄴ 의 묶음 절 · --migrate 의
#      6-ㄷ** 가 **한 벌**로 있었다. 🔵 83번은 그 한 벌을 통째로 뺐다(휴가에는 그
#      개념이 없다). 🔴 **이 판은 그 한 벌을 82-deploy.sh 에서 되살렸다.**
#      🔴 **하나만 되살리면 묶음을 풀고도 볼륨을 한 번도 안 세게 된다.**
#   ③ 🔴 **db:preflight 를 부른다.** 그 명령은 **A/S 에만 있다**(npm 명령 39개 중 하나 ·
#      package.json:12). 🔵 83번은 그것을 **안 불렀다**(휴가에 없는 명령이라 부르면
#      **Missing script** 로 멈춘다 — 41번의 그 실패).
#      🔴 **다른 집 도구에 이 줄을 베끼지 마라.**
#      🔴🔴 **그 명령은 이 판의 위험을 못 잡는다** [실측 2026-12-10] — 그 잣대가 보는
#         것은 DROP_TABLE · TRUNCATE · DELETE · DROP_COLUMN · DROP_SCHEMA **다섯뿐**이고
#         (src/lib/db/migration-safety.ts:28~32) **UPDATE 는 그 목록에 없다.**
#         그래서 0136 에 대해 **「사라지는 자료 없이 적용할 수 있습니다」로 종료 코드 0**
#         을 낸다. 🔴 **그 글을 안전 신호로 읽지 마라** — 덮어쓰는 쪽을 재는 자리는
#         **--check 의 8절**이다. 그래서 6-ㅁ-2 는 이 명령으로 **막지 않는다.**
#   ④ 🔵 **--count 가 세는 것이 통째로 바뀌었다.** 83번의 ①~⑧ 은 **휴가**의 자리였다
#      (신청 줄 · 상태별 · 경조사 · 직원 · 결재 단계 · 위임 · 공휴일). 🔴 그 집은
#      이번에 **한 줄도 안 올라가고**, 그대로 두면 **이 배포와 무관한 수**를 쏟아 낸다.
#      🔵 그래서 **A/S 의 자리로 바꿔 적었다**(①~⑨ — 이번 갈래 일곱이 닿는 자리).
#      🔴 **잣대 검사(없는 값으로 물어 0 이 나오는가)는 하나도 안 뺐다.**
#      🔴 휴가가 다시 올라가는 판에서는 83-deploy.sh 의 effect_counts 를 가져와라.
#   ⑤ 🔵 **4절(빼지 않는 검사)은 그대로 뒀다.** 연락서 폴더 · 양식 폴더 · PO 의 쓰기
#      권한 · 발주서 폴더 — 🔴 **전부 A/S 쪽 자리**이고 🔴🔴 **이번 판은 바로 그 집이다.**
#      🔵 83번에서는 「무관한데 안 뺐다」였고, 이 판에서는 **제 뜻으로 돈다** —
#      이번 갈래 일곱 가운데 넷이 **연락서 폴더**를 건드린다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 배포가 올리는 것 — 집 하나 · 갈래 일곱**
# ══════════════════════════════════════════════════════════════════════
#   ㄱ) 🔴🔴 **작업 비용을 인수 검사 · 출하 검사로 가른다**(0136) + 견적서에서 각각 뺀다.
#      · enum repair_labor_scope 에 **OUTGOING_INSPECTION** 이 는다.
#      · repair_labor_settings.outgoing_inspection_hours ·
#        quotes.outgoing_inspection_excluded **칸 둘**이 늘고 CHECK 하나가 붙는다.
#      · 🔴 **UPDATE ①** — 세 장비 모두 인수 10 · 출하 3 으로 **조건 없이 덮어쓴다.**
#        🔴 **T/C 는 22h → 13h 라 기본 작업비가 ₩900,000 줄어든다 — 의도한 변화다.**
#      · 🔴 **UPDATE ②** — 「조사작업 제외」를 켠 옛 견적서에 출하 검사 제외도 켠다.
#      🔴 **그 둘이 운영에서 몇 줄을 바꾸는지는 8절이 SELECT 로 재어 보여 준다.**
#   ㄴ) 🔵 **수리 건 파일관리에서 분류 다섯을 거둔다**(견적서·오실로스코프·로그·
#      펌웨어·회로도). 값은 안 지운다 — 새로 들어오는 길만 막는다.
#   ㄷ) 🔵 **줄여받기에 「원본 용량으로」** + 목표 용량 기본값 한 장당 40KB.
#   ㄹ) 🔵 **올린 파일이 공유폴더로 바로 안 간다** — 올리기 통로가 사본을 꽂던 자리를 걷었다.
#   ㅁ) 🔵 **[DATA에 저장] → [연락서에 저장]** · 줄여받기를 거쳐 폴더를 고른다.
#   ㅂ) 🔵 **연락서 폴더를 탐색기처럼 고른다** — 폴더를 만들고 여러 장을 한 번에.
#   ㅅ) 🔵 **견적서에서 수리 작업을 하나도 안 고르면 2) 수리작업 구역을 통째로 뺀다.**
#
# ── 🔴 알고도 안 고친 것 — PO 가 모르는 것이 **여덟로 늘었다** ────────
#   ① PO 는 납기요청일 회차(domestic_order_due_dates)를 모른다.
#   ② PO 는 납품일 칸(delivered_date·delivered_by)을 모른다.
#   ③ PO 는 회차 승인(due_date_row_order)을 모른 채 같은 표를 고친다.
#   ④ PO 의 vendor/dss-core 핀이 8730c94 라 portal_approval_delegations 를 모른다.
#   ⑤ PO 는 domestic_order_due_dates 의 confirmed_at·confirmed_by 를 모른다.
#   ⑥ PO 에서 PO발행일을 적으면 작업 상태가 안 옮겨진다(예순여덟째 · 2026-11-26 결정).
#   ⑦ PO 의 vendor/dss-core 는 attachment_category 의 DATA 와 표
#      domestic_order_quotes 를 모른다.
#   ⑧ 🔴🔴 **이번 판이 하나를 더한다** — PO 의 vendor/dss-core 는
#      **repair_labor_scope 의 OUTGOING_INSPECTION 과 칸 둘**을 모른다.
#      🔵 **PO 는 dss_as 를 함께 쓴다** — 그래서 DB 쪽은 그 집에도 바뀐 채로 보인다.
#   🔵 **지금은 안전하다** — 운영에서 직원의 PO 접근 권한을 모두 빼 두었다
#      (2026-11-08). 🔴 **PO 를 다시 여는 날 여덟을 한 묶음으로 이식해야 한다.**
# ══════════════════════════════════════════════════════════════════════
set -uo pipefail
export PATH=/usr/syno/sbin:/usr/syno/bin:/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin

D=/volume1/dss
DOCKER=/usr/local/bin/docker
STAMP=$(date +%Y%m%d-%H%M%S)
CF=$D/deploy/docker-compose.nas.yml
IMGD=$D/images
BK=$D/backups/docker-compose.nas.yml.v80-$STAMP
BKDB=$D/backups/db
# 🔴 **BK 와 같은 v 번호여야 한다** — 59번(쉰다섯째)이 여기를 안 고쳐 v54 로 남긴
#    적이 있다. 아래 1-ㄱ-0 절이 값으로 확인한다.
# 🔵 **83번이 v79 였다.** 이 판은 **v80** 이다(여든째).
#    🔴 **판정에는 안 쓰이는 값이다**(백업 파일 이름뿐) — 다만 둘이 어긋나면 1-ㄱ-0 이 ✗ 다.
DUMP_VER=v80
INCOMING=$D/setup/incoming
IMG_MIGDIR=/app/drizzle
TPLDIR=$D/as-templates
# 🔴🔴 **MIGDIR · MIGTAR 를 되살렸다 — 묶음은 A/S 전용이고 이번 판이 그 집이다.**
#    🔵 83번에는 이 둘이 없었다(휴가에는 그 개념이 없다).
#    🔴 **하나만 되살리면 묶음을 풀고도 볼륨을 한 번도 안 세게 된다** — place_migs() ·
#       3-ㄴ 의 묶음 절 · 6-ㄷ 가 **한 벌**로 함께 있어야 한다(82-deploy.sh 에서 가져왔다).
MIGDIR=$D/as-migrations
MIGTAR=$INCOMING/as-migrations.tar.gz
# 🔵 TPLDIR — 4절의 「양식 폴더가 그대로 있는가」가 쓴다.

# ══ 🔵 앱 **하나** ════════════════════════════════════════════════════
#   열쇠|서비스|컨테이너|새 태그|옛 태그|tar|호스트포트|사람이 부르는 이름
#   🔵 **82번은 여덟 줄이었다.** 🔴 **고리 꼴을 안 건드렸다** — 줄만 줄였다.
#   🔴🔴 **집이 하나라 「차례」가 뜻을 안 갖는다** — 82번은 **포털을 맨 마지막**에 두어야
#      했다(내려가 있는 동안 일곱 사이트의 로그인이 멈춘다). 🔵 이 판에는 포털이 없다.
#   🔴 끝의 관문이 「몇 집을 봤는가」를 값으로 센다 — 🔴 **집이 하나라 그 관문이**
#      **다시 약해진다**(한 바퀴와 끊긴 것이 같은 수다). 🔵 그 자리는 TARS 둘 ·
#      MIGS_KEEP 여섯 · KEEP_BOXES 아홉이 대신 받친다.
SITES='
as|app-as|dss-as|dss-as:7.3|dss-as:7.2|dss-as-7.3.tar|13000|A/S관리
'
SITES_WANT=1

# ══ 🔴 도구 **하나** — **--migrate 가 이 줄을 간다** ═══════════════════
#   열쇠|서비스|새 태그|옛 태그|tar|이름|무엇 때문에 가는가
#   🔴🔴 **이 판에서는 「도구를 가는 것」과 「묶음을 푸는 것」이 둘 다 전제다** —
#      A/S 는 .sql 이 **볼륨**에서 돈다(도구 이미지 안은 **0장**).
#      🔴 묶음을 안 풀면 db:migrate 가 **0건으로 조용히 끝나고** 겉으로는 성공으로
#      보인다(31·39번이 겪었다). 🔴 도구를 안 갈면 **옛 공용 스키마**로 돈다.
#      🔵 83번에서는 그 둘이 하나였다(새 .sql 이 도구 이미지 안에 있었다).
TOOLS='
astools|tools-as|dss-as-tools:40|dss-as-tools:39|dss-as-tools-40.tar|A/S도구|🔴 **vendor/dss-core 가 움직였다**(새 칸 둘 · enum 값 하나) · src 92장 · 🔵 npm 명령 39→39 · 🔴 .sql 은 **볼륨**에 있다
'
TOOLS_WANT=1

# ══ 🔴 안 건드리는 **아홉** — 「옆으로 안 샜다」는 증거로 센다 ═════════
#   🔴 상자 이름이다(서비스 이름이 아니다) — 저장소의 compose 사본이 운영보다
#      뒤처져 있어 서비스 이름을 믿을 수 없다(PO 머리말 ⑦).
#   🔵 **아홉 그대로다**(83번도 아홉) — 🔴 **다만 목록의 내용이 다르다.**
#      83번은 **dss-as** 가 들어 있었고 **dss-leave** 가 빠져 있었다. 이 판은 반대다.
#   🔴 **올라가는 집(dss-as)이 이 목록에 있으면** final_checks 의 맞대기가
#      **가짜 ✗** 를 낸다 — 이미지와 켜진 때가 당연히 달라지므로.
#   🔵 **dss-po 는 그대로 둔다** — 그 집은 dss_as 를 함께 쓰지만 **제 상자**이고
#      이 배포가 그 이미지를 한 글자도 안 건드린다.
KEEP_BOXES="dss-leave dss-inventory dss-board dss-improvements dss-meters dss-approvals dss-auth dss-po dss-rf-trouble"
KEEP_BOXES_WANT=9
KEEP_DB="dss-pg-app dss-pg-auth"
KEEP_DB_WANT=2

# ══ 🔴🔴 DB ① — **움직이는 집 하나** (🔴 전 5 → 후 7 · **바뀐다**) ════
#   열쇠|DB상자|DB이름|전(적용 전)|후(적용 뒤)|migrate 명령|도는 자리|이름|도구 이미지 안 .sql
#   🔴🔴 **82번과 가장 크게 다른 표다** — 거기는 여섯 집이 전부 **전 = 후** 였다.
#      이 판은 **5 → 7** 이라 DBPHASE(TODO/DONE)가 **실제로 갈린다.**
#   🔴🔴 **아홉째 칸은 「새 도구 이미지 안 .sql 수」다** — 🔴 **A/S 는 0 이다.**
#      그 집만 **볼륨**이 정본이라 이미지 안이 비어 있다. 🔵 83번은 그 칸이 **7**
#      이었다(그 집은 이미지가 정본). 🔴 **그대로 베끼면 멀쩡한 이미지가 ✗** 다.
#      🔵 그래서 A/S 의 db:migrate 는 **그 짝 맞추기를 건너뛰고 볼륨 수로 판정한다**
#         (82-deploy.sh 의 그 가지를 그대로 가져왔다).
#   🔴 **일곱째 칸(도는 자리)이 volume 이다** — img_sql_want() 가 그 칸 하나만 본다.
#   🔴 **운영 A/S DB 는 dss-pg-app 상자 안의 dss_as 다**(개발 PC 도 같은 이름이다 —
#      그래서 8절의 수를 개발과 운영에서 **같은 모양으로** 맞댈 수 있다).
MIGS='
as|dss-pg-app|dss_as|136|137|db:migrate|volume|A/S관리|0
'
MIGS_WANT=1

# ══ 🔴 DB ② — **안 바뀌어야 하는 집 여섯** ════════════════════════════
#   열쇠|DB상자|DB이름|지금도 뒤에도 이 수여야 한다|사람이 부르는 이름
#   🔴 **어긋나면 이 배포와 무관한 다른 사고다.** 그 자리에서 멈춘다.
#   🔵 **여섯 그대로다**(83번도 여섯) — 🔴 **다만 목록의 내용이 다르다.**
#      83번은 **A/S 136** 이 여기 있었고 **휴가**가 빠져 있었다. 이 판은 반대다.
#   🔴🔴 **휴가는 7 이다 — 5 가 아니다.** 83번이 2026-12-09 에 0005·0006 을 올렸다.
#      🔴 5 를 적으면 **멀쩡한 운영이 ✗** 가 난다.
#   🔵 나머지 수의 출처는 **83-deploy.sh 의 MIGS_KEEP 표**다(2026-12-09 운영 실측).
#   🔵 **승인함은 이 표에 없다** — **DB 가 아예 없는 집**이라 「0건」이 아니라 해당 없음이다.
#   🔵 **PO 도 없다** — 그 집은 dss_as 를 함께 쓴다(그 수는 MIGS 가 든다).
MIGS_KEEP='
leave|dss-pg-app|dss_leave|7|휴가외근관리
inventory|dss-pg-app|dss_inventory|28|재고관리
board|dss-pg-app|dss_board|1|게시판
improvements|dss-pg-app|dss_improvements|4|개선요청
meters|dss-pg-app|dss_meters|3|계측기관리
auth|dss-pg-auth|dss_auth|11|통합로그인포털
'
MIGS_KEEP_WANT=6

# ══ 🔴 **지난 판들이 만든 표 넷** — 뒷걸음 방지 ════════════════════════
#   DB상자|DB이름|표 이름|사람이 부르는 이름
#   🔵 82번은 네 집에 걸쳐 있었고 83번은 휴가 안에서 넷을 보았다. 🔴 이 판은
#      **dss_as 안에서** 넷을 본다 — 이 배포가 그 DB 를 실제로 고치므로
#      **같은 DB 의 뒷걸음**을 본다.
KEEP_TABLES='
dss-pg-app|dss_as|repair_labor_settings|A/S — 이번 판이 공수시간을 덮어쓰는 표
dss-pg-app|dss_as|repair_task_catalog|A/S — 수리 작업 목록
dss-pg-app|dss_as|quotes|A/S — 견적서(이번 판이 칸 하나를 더한다)
dss-pg-app|dss_as|domestic_order_quotes|A/S — 일흔셋째가 만든 표
'
KEEP_TABLES_WANT=4

# ══ 🔴🔴 **이번 판이 만드는 칸 둘** — 단계로 갈린다 ═══════════════════
#   DB상자|DB이름|표|칸|자료형|NULL 허용|사람이 읽을 말
#   🔴🔴 **82번과 뜻이 뒤집힌 표다.** 거기서는 「**늘 있어야**」 ✓ 였다(예순일곱째가
#      만든 A/S 의 칸 넷). 🔴 이 판에서는 **적용 전 0 · 뒤 2** 다.
#   🔴 **「있는가」만 보지 않는다** — 자료형과 NULL 허용까지 본다. 같은 이름으로 다른
#      꼴을 만든 것은 「있는가」로 안 갈린다(2026-11-07 에 배운 것).
#   🔴🔴 **둘의 NULL 허용이 다르다** — 섞어 적으면 「있는가」로는 안 갈린다:
#      · repair_labor_settings.outgoing_inspection_hours — integer · **YES**(정하지 않음)
#      · quotes.outgoing_inspection_excluded — boolean · **NO**(DEFAULT false NOT NULL)
#      🔵 뒤엣것은 기본값이 있어 **기존 줄이 전부 false 로 채워진다** — 그 자체는
#         자료를 안 바꾼다. 🔴 **자료를 바꾸는 것은 그 뒤의 UPDATE 둘**이다(8절).
NEWCOLS='
dss-pg-app|dss_as|repair_labor_settings|outgoing_inspection_hours|integer|YES|출하 검사 공수시간 (0136)
dss-pg-app|dss_as|quotes|outgoing_inspection_excluded|boolean|NO|출하 검사 제외 (0136 · DEFAULT false)
'
NEWCOLS_WANT=2
# ══ 🔴 **전부터 있던 칸 둘** — 뒷걸음 방지 (「없다」만 재지 않는다) ════
#   🔴🔴 **위 표는 「적용 전에는 없어야 한다」를 잰다** — 그것만 재면 **엉뚱한 표를**
#      **보고 있어도 통과한다**(없는 표의 없는 칸은 늘 0 이다). 🔵 그래서 **같은 표의**
#      **원래 칸 둘**을 **늘 있어야** 하는 쪽으로 함께 센다.
#   🔵 [실측 2026-12-10 · 개발 DB] repair_labor_settings 는 적용 전 **칸 9개**였고
#      0136 뒤에는 **10개**다 — 2-ㄱ-4 가 그 수도 함께 센다.
#   🔵 **둘을 서로 다른 표에서 고른다** — 한 표만 보면 「엉뚱한 표를 보고 있다」를 못 가른다.
KEEPCOLS='
dss-pg-app|dss_as|repair_labor_settings|investigation_hours|integer|YES|인수 검사 공수시간(🔴 이 판이 값을 덮어쓴다)
dss-pg-app|dss_as|quotes|investigation_excluded|boolean|NO|조사작업 제외(🔴 이 판이 이 값을 보고 출하 쪽을 켠다)
'
KEEPCOLS_WANT=2

# ══ 🔴🔴 **이번 판이 만드는 enum 값** — 단계로 갈린다 ════════════════
#   🔴🔴 **변수 이름(ENUM_*)은 그대로 둔다** — 이 이름을 쓰는 자리가 열 곳 넘게
#      있고(단계로 갈리는 검사 · --go 관문 · 머리말), 이름을 바꾸면 그 전부를
#      손대야 한다.
#   🔴🔴 **83번에서는 이 표가 「표(pg_class)」를 보았다** — 그 판의 과녁이 표였기
#      때문이다. 🔴 **이 판의 과녁은 진짜 enum 값**이라 **pg_enum 으로 되돌렸다**
#      (81·82번이 쓰던 꼴이다). 🔴 그대로 두면 **없는 표를 영영 0 으로 재고 통과한다.**
#   🔴 **적용 전 0 · 뒤 1** 이다.
#   🔵 **같은 줄에서 반대쪽도 센다** — 전부터 있던 값(POWER_TEST)은 **늘 1**.
#   🔴 **라벨 수도 센다** — 적용 전 **3** · 뒤 **4**. 「있는가」만 재면 **같은 이름으로**
#      **다시 만든 enum** 을 못 가른다(2026-11-28 에 배운 것).
#   🔵 **check 제약까지 본다** — 0136 이 넣은 울타리(출하 검사 공수시간 > 0)다.
ENUM_BOX=dss-pg-app
ENUM_DB=dss_as
ENUM_NAME=repair_labor_scope
ENUM_VALUE=OUTGOING_INSPECTION
ENUM_BEFORE=POWER_TEST
ENUM_LABELS_WAS=3
ENUM_LABELS_WANT=4
# 🔴 **그 값이 있는가** — pg_enum 을 본다(83번은 pg_class 였다 — 과녁이 달랐다).
ENUM_HAS_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '$ENUM_VALUE'"
# 🔵 전부터 있던 값은 **늘 1** — 반대쪽을 같은 줄에서 센다.
ENUM_BEFORE_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '$ENUM_BEFORE'"
# 🔴 **라벨 수** — 적용 전 3 · 뒤 4. 모양으로 갈라야 한다.
ENUM_COUNT_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME'"
# 🔵 **check 제약이 있는가** — 0136 이 넣는 울타리(출하 검사 공수시간 > 0). 있으면 1.
ENUM_ORDER_SQL="select count(*) from pg_constraint where conrelid = to_regclass('public.repair_labor_settings') and contype = 'c' and conname = 'repair_labor_settings_outgoing_inspection_hours_positive'"
# 🔴 **잣대가 살아 있는가** — 없는 라벨을 물어 0 이 나오는지 본다.
ENUM_PROBE_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '__dss_probe_no_such_label__'"
# 🔴🔴 **이 판에는 「씨앗 줄」이 없다** — 0136 은 INSERT 를 **0건** 한다.
#    🔵 83번은 그 자리에서 0005 의 규정 열 줄을 셌다.
#    🔴 **대신 이 판에는 「덮어쓰는 UPDATE 둘」이 있다** — 그 영향은 **8절**이 잰다.
#    🔴 **그래서 ENUM_SEED_* 를 「공수시간이 못 박혔는가」로 바꿔 쓴다** — 표만 바뀌고
#       값이 안 바뀐 판을 **값으로** 가린다(「표가 있는가」만 재면 못 가른다).
ENUM_SEED_ROWS=3
ENUM_SEED_SQL="select count(*) from repair_labor_settings"
ENUM_SEED_ALIVE_SQL="select count(*) from repair_labor_settings where investigation_hours = 10 and outgoing_inspection_hours = 3"

# ══ 🔴 마이그레이션 안전 잣대 — 62·66·71·81·82번에서 글자 그대로 가져왔다 ══
#   🔴 **잣대가 죽어 있으면 「지우는 문장 0줄」이 아무것도 안 재는 ✓ 가 된다.**
#      🔴🔴 **이번 판은 잴 .sql 이 한 장이고 그 한 장이 운영 자료를 덮어쓴다** —
#      🔵 그래도 **지우는 문장(DROP/TRUNCATE/DELETE FROM)은 0** 이다[실측 2026-12-10].
#      🔴 **UPDATE 는 이 잣대가 안 센다** — 덮어쓰는 것과 지우는 것은 다른 일이다.
#         그 수(둘)는 84-build.sh 의 4-ㄷ 이 **주석을 걷고** 못 박았고, 여기서는
#         **8절이 그 영향을 숫자로** 보여 준다.
DESTRUCTIVE_RE='DROP[[:space:]]+(TABLE|COLUMN|SCHEMA)|TRUNCATE|DELETE[[:space:]]+FROM'
SQL_COMMENT_RE='^[[:space:]]*--'

# ══ 🔴🔴 A/S 마이그레이션 — **볼륨에서 돈다** (휴가와 정반대) ═════════
#   🔴 **83번과 정반대다.** 휴가 도구 이미지는 제 장 수가 들어 있어야 했지만
#      **A/S 도구 이미지는 0장**이어야 한다 — 볼륨이 정본이다.
#   🔴🔴 **그래서 2-ㄷ 의 뜻이 바뀐다** — 83번은 「도구 이미지 안이 몇 장인가」를
#      쟀고, 이 판은 **볼륨이 몇 장인가**를 잰다(82·81-deploy.sh 의 그 절이다).
#   🔵 DB 쪽 수(전 136 · 후 137)는 MIGS 표의 넷째·다섯째 칸이 들고, 아래 둘은
#      그 **스칼라 사본**이다 — 2-ㄱ 이 두 자리를 맞대어 어긋남을 잡는다.
AS_DB_MIGS_WAS=136
AS_DB_MIGS_WANT=137
# ══ 🔴🔴 **볼륨** — 136 → 137 (이번 판이 한 장을 푼다) ════════════════
#   🔵 82·81번은 0건이라 **전에도 뒤에도 136** 이었다. 🔴 **이 판은 실제로 는다.**
AS_VOL_SQL_WAS=136
AS_VOL_SQL_WANT=137
# 🔴 **이번 판이 올리는 번호** — place_migs 가 풀고 나서 **짝으로 들어왔는지** 센다.
AS_VOL_NEW='0136'
AS_VOL_NEW_WANT=1
# 🔴 **「생기면 안 되는 것」은 다음 번호 0137 이다** — 누가 .sql 을 한 장 더 넣었으면
#    여기서 걸린다. 🔴 **「없는가」만 재면 번호가 빗나가도 통과한다** — 반대쪽
#    「있는가」(0136)를 같은 줄에서 함께 센다(70번의 그 규율).
AS_VOL_NEXT=0137
AS_VOL_LAST=0136
# 🔴🔴 **도구 이미지 안은 0장이다** — A/S 만 그렇다(볼륨이 정본).
#    🔵 83번에는 이 값이 없고 AS_DB_MIGS_* 가 그 자리를 겸했다 — 🔴 이 판은
#       **DB 수와 이미지 수가 다르므로** 따로 둔다.
AS_IMG_SQL_WANT=0
# ══ 🔴🔴 **옛 묶음의 지문** — incoming 에 아직 남아 있는 것 ═══════════
#   🔴 [실측] 일흔셋째가 2026-11-26 에 보낸 **136장**짜리가 그대로 있다
#      (82-deploy.sh:561-562 의 값). 82·83번은 묶음을 안 보냈다.
#   🔴 **place_migs 가 그것을 풀지 않도록 md5 로 먼저 가른다** — 이름이 같다.
OLD_MIGTAR_SIZE=2740442
OLD_MIGTAR_MD5=8dcfdd033a64129716b0f783cb5bad59
# 🔴🔴 **이번 묶음의 지문** — [배포본] 84-build.sh --go 의 꼬리말에서 그대로 옮긴다.
#    🔴 **비어 있으면 3-ㄴ 이 --preload·--migrate·--go 에서 ✗ 를 낸다.**
#    🔴 **NAS 에서 재서 채우지 마라** — 자기가 잰 값으로 자기를 재면 영영 통과한다.
MIGTAR_SIZE=2772429
MIGTAR_MD5=d82e001d60222bf98895d3bbb295fdb6

# ══ 🔴 tar **둘**의 지문 — [배포본] 84-build.sh 가 굽고 **바로 잰 값** ══
#   tar 이름|바이트|md5|Config 지문
#   🔴 **아직 비어 있다 — 굽기 전에 쓴 파일이다.** 84-build.sh --go 가 꼬리말에
#      찍는 **두 줄**로 아래를 통째로 갈아 끼운 **뒤에** scp 하세요.
#   🔴 **이 값을 NAS 에서 재서 채우지 마라.** 그러면 「옮기다 깨졌는가」를 자기가
#      잰 값으로 자기를 재는 꼴이 되어 **영영 통과한다.** 반드시 **구운 쪽**에서 잰다.
#   🔴 비어 있으면 3절이 **--check·--count·--rollback 에서는 ? · --preload·
#      --migrate·--go 에서는 ✗** 로 센다. 🔵 막는 것은 **✗ 뿐이다.**
#      🔴 **쉰세째에는 빈 표가 그대로 NAS 로 올라갔고 --preload 가 ✗ 둘로 멈췄다.**
#   🔵 **지난 판 바이트**(84-build.sh 의 ①번 크기 견주기가 쓰는 값):
#      dss-as-7.2 137330688 · dss-as-tools-39 227436544  (82-deploy.sh:531-532 의 TARS)
#   🔵 **이름만 적고 값 칸은 비워 둔다** — 그래야 3절이 「표가 깨졌다」가 아니라
#      「지문이 비어 있다」로 센다.
#   🔴🔴 **묶음 지문 둘(MIGTAR_SIZE·MIGTAR_MD5)도 함께 채워야 한다**(위에 있다) —
#      83번에는 그 둘이 아예 없었다. **TARS 만 채우고 묶음을 빠뜨리면 3-ㄴ 이 ✗ 다.**
TARS='
dss-as-7.3.tar|137473024|47ddc955d71b2b8feb6405995c442e41|sha256:24245d36e4842a6c98deb9c91bf1827a71a16859f880691b9b864e8994850ff2
dss-as-tools-40.tar|227552768|e0fb4e3c84ec2340b9b04d8715019b3f|sha256:12d17999c9576f496f8863a8658f8f6c59a006152685aaef6e5dffe333327179
'
TARS_WANT=2

# ══ 🔴 tar 이름 → 태그 ════════════════════════════════════════════════
#   🔴🔴 **78번과 80번이 두 판 연속 이 함수를 빠뜨려 --preload 가 멈췄다.**
#      SITES·TOOLS·TARS 는 다 고치고 **여기만 옛 태그로 남아 있었다.**
#      🔴 **경고 주석으로는 안 막힌다**는 것이 두 번 증명됐다 — 3-ㄱ-0 이 **값으로** 잰다.
tar2tag() {
  case "$1" in
    dss-as-7.3.tar)          printf 'dss-as:7.3' ;;
    dss-as-tools-40.tar)     printf 'dss-as-tools:40' ;;
  esac
}

# ══ 🔴 이미지 안에서 쓸 표식 — **기능 여섯은 ASCII · 하나와 뒷걸음 둘은 한글** ══
#   열쇠|갈래(feature|keep|side)|글자|사람이 읽을 말
#   🔴 **공백이 든 표식이 있고 한글이 여럿이다.**
#      그래서 이 표는 tr -d ' ' 로 읽지 않고 **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴 **전부 리터럴이어야 한다** — 코드 줄에서 따오면 minify 가 지우고, 웹팩이
#      production 에서 **export 이름까지 줄인다**(mangleExports).
#      🔵 71번이 part.drawingNo 로, 82번이 모듈 경로 [kr-holidays] 로 데었다.
#   🔵 **이 판의 여섯은 전부 문자열 리터럴**이다 — 갈래 글자 · enum 값 · 단추 글자 ·
#      화면 안내. 🔴 **다섯이 한글**이다(83번은 여섯이 ASCII 였다).
#   🔴🔴 **84-build.sh 의 같은 표와 값이 같아야 한다** — 두 파일 다 **제 APPMARKS 로**
#      **세는 대조 절**을 갖고 있다(여기 3-ㄱ-1 · 거기 5-ㅂ 끝). 🔴 **한쪽 값을 다른**
#      **쪽에 베끼지 마라** — 그 절이 베끼기를 잡는다.
#      🔵 82번에서는 A/S 가 **일부러 달랐다**(build 30 · deploy 31). 이 판은 같은 35 다.
#   🔴🔴 **[폴더 이름 (선택)] 을 뒷걸음 목록에서 뺐다** — 82·83번은 그것을 썼지만
#      [실측 2026-12-10] 지금은 **소스 8파일에 전부 주석으로만** 남아 있다(그 칸이
#      이번 판에서 없어졌다). 번들에는 한 글자도 안 남으므로 **두면 멀쩡한 이미지가 ✗** 다.
#      🔵 그 자리를 같은 판의 [확장자는 원본과 같게 유지됩니다](코드 1줄)가 대신한다.
#   🔴 feature = 기준 0 → 지금 1 이상 · keep = 둘 다 1 이상 · side = 판정에 안 쓴다
APPMARKS='
as|feature|출하 검사|🔴 **한글** · 작업 비용 갈래의 사람이 보는 글자
as|feature|OUTGOING_INSPECTION|🔵 **ASCII** · 그 갈래의 enum 값 리터럴
as|feature|원본 용량으로|🔴 **한글** · 줄여받기의 갈래 이름 글자
as|feature|연락서에 저장|🔴 **한글** · [DATA에 저장]을 대신한 단추 글자
as|feature|이 위치에 저장|🔴 **한글** · 탐색기형 폴더 고르기 창의 단추 글자
as|feature|사내 공유폴더(연락서 폴더)에도|🔴 **한글** · 올리기 칸의 노란 안내
as|keep|x-rf-service-return-to|🔵 **ASCII** · 일흔여덟째의 기능 표식이 뒷걸음으로 내려왔다
as|keep|sec-fetch-mode|🔵 **ASCII** · 같은 판의 머리말 이름
as|keep|담을 것 없음|🔴 **한글** · 일흔일곱째의 덧말
as|keep|전부 담음|🔴 **한글** · 같은 판의 덧말
as|keep|이 장비의 과거 이력|🔴 **한글** · 같은 판의 과거 이력 상자 제목
as|keep|처음 들어오는 장비입니다|🔴 **한글** · 같은 판의 「이력이 없을 때」 말
as|keep|domestic_order_quotes|🔵 **ASCII** · 일흔셋째가 만든 표 이름
as|keep|quoteLinks|🔵 **ASCII** · 일흔셋째의 객체 칸 이름
as|keep|견적서 추가|🔴 **한글** · 일흔셋째의 단추 글자
as|keep|추가 견적 발행일|🔴 **한글** · 일흔셋째의 날짜 칸 이름
as|keep|상기 조치 후 통전검사를 실시하여|🔴 **한글** · 일흔다섯째의 멘트
as|keep|VPP보호기능이 정상적으로 기능하는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 멘트 마지막 줄
as|keep|OH로써 이하의 작업을 권장드립니다.|🔴 **한글** · 같은 판의 검사보고서 「조치」 가운데 줄
as|keep|1. 인수 시의 외관과 내부 확인 후 이상이 없는 것을 확인하였습니다.|🔴 **한글** · 같은 판의 「확인내용」 첫 항목
as|keep|이 절차는 끝났습니다|🔴 **한글** · 일흔여섯째의 글자
as|keep|가지 않은 가지라 그대로 둡니다|🔴 **한글** · 같은 판의 그 말 뒷부분
as|keep|이 건의 내자 견적서에 적은 부품|🔴 **한글** · 같은 판의 물려받기 구역 제목
as|keep|이 건의 내자 견적서 번호에 -1 을 붙인 번호입니다|🔴 **한글** · 같은 판의 발행번호 곁말
as|keep|확장자는 원본과 같게 유지됩니다|🔴 **한글** · 일흔한째가 올린 안내 (🔴 [폴더 이름 (선택)] 을 대신한 자리다)
as|keep|반환 요청|🔴 **한글** · 예순아홉째의 글자
as|keep|return-candidates|🔵 **ASCII** · 🔴 **한글이 0 일 때의 대조가 이것이다**
as|keep|NO_WAITING_REPAIR_STEP|🔵 **ASCII** · 예순여덟째가 올린 문자열 리터럴
as|keep|shareDocRelativePath|🔵 **ASCII** · 예순일곱째가 올린 칸 이름 (71번 실측 번들 23)
as|keep|도번 / 비고|🔴 **한글** · 예순여섯째가 올린 placeholder 꼬리
as|keep|hasLiveApproval|🔵 **ASCII** · 예순네째가 올린 프롭 이름
as|keep|domesticOrders.completedEdit|🔵 **ASCII** · 예순세째가 올린 권한 열쇠
as|keep|faultTags|🔵 **ASCII** · 예순두째가 올린 칸 이름
as|keep|portal_approval_delegations|🔵 **ASCII** · 쉰여덟째가 올린 글자
as|keep|domesticOrders.view|🔵 **ASCII** · 쉰여섯째가 올린 권한 열쇠
as|side|REPAIR_CASE_RETIRED_CATEGORIES|🔵 곁들이 — 🔴 **「분류 다섯 거두기」 갈래의 유일한 자취**(판정은 도구 표식이 한다)
as|side|repairSectionDropped|🔵 곁들이 — 🔴 **「2) 수리작업 빼기」 갈래의 자취**(옛 판에도 있어 아무것도 안 가린다)
as|side|isScreenRequest|🔵 곁들이 — 일흔여덟째의 함수 이름(minify 가 줄일 수 있어 판정에 안 쓴다)
as|side|UNAUTHENTICATED|🔵 곁들이 — 401 의 code 값(옛 판에도 38파일에 있다 — 아무것도 안 가린다)
'
# 🔴 **집마다 번들에서 판정에 쓰는 표식 수** (기능 + 뒷걸음. 곁들이는 안 센다)
#    열쇠|그 집에서 판정에 쓰는 표식 수 — 🔵 기능 6 + 뒷걸음 29 = **35**
MARKS_JUDGE='
as|35
'
MARKS_JUDGE_WANT=1

# ══ 🔴🔴 **한글 표식 — 이 판에는 셋이다** (70→71→72→73→81→82 에서 가져왔다) ══
#   🔴 **70-deploy.sh:803-856 이 원본이다.**
#      🔴🔴 **이번 판은 판정에 쓰는 한글이 스물둘이다** — 73번은 여섯, 81번은 여덟,
#         82번은 열다섯, 83번은 셋이었다.
#         🔴🔴 **기능 표식 여섯 가운데 다섯이 한글**이라 경계가 깨지면 **그 다섯이**
#            **한꺼번에 ✗** 가 난다(83번은 반대로 여섯이 ASCII 였다).
#         🔵 **대조는 ASCII 쪽이 맡는다** — OUTGOING_INSPECTION · return-candidates ·
#            shareDocRelativePath 가 ✓ 인데 한글만 0 이면 **검사가 깨진 것**이다.
#   🔵 길은 「보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다」다.
#      🔴 8진 이스케이프로 우회하지 않았다 — 백슬래시 한 겹이 조용히 삼켜지는
#         함정이 적혀 있어 **그 길이 더 위험**하다.
#   🔵 NAS 는 리눅스라 Git Bash 의 인자 번역 함정은 없다. 🔴 그래도 **로케일**은
#      다를 수 있고 DSM 터미널이 긴 명령을 잘라 먹은 적도 있다 — 그래서 잰다.
#   🔵 **표본을 열하나로 골랐다** — 기능 쪽 한글 **다섯을 전부** 넣고 뒷걸음 쪽에서
#      **바이트 길이의 양 끝**을 골랐다(13~91바이트). 🔴 잘려 나가는 고장은
#      **긴 쪽에서 먼저** 드러난다.
#   🔵 [실측 2026-12-10 · 개발 PC] 보낼 바이트: [출하 검사] 13 · [원본 용량으로] 19 ·
#      [연락서에 저장] 19 · [이 위치에 저장] 20 · [사내 공유폴더(연락서 폴더)에도] 43 ·
#      [담을 것 없음] 17 · [이 장비의 과거 이력] 27 · [도번 / 비고] 15 · [반환 요청] 13 ·
#      [확장자는 원본과 같게 유지됩니다] 45 · [1. 인수 시의 …] **91**.
KO_MARKS='
출하 검사
원본 용량으로
연락서에 저장
이 위치에 저장
사내 공유폴더(연락서 폴더)에도
담을 것 없음
이 장비의 과거 이력
도번 / 비고
반환 요청
확장자는 원본과 같게 유지됩니다
1. 인수 시의 외관과 내부 확인 후 이상이 없는 것을 확인하였습니다.
'
KO_MARKS_WANT=11

# ══ 🔴 도구 이미지에서 쓸 표식 — **넷 (번들이 못 가리는 갈래 둘을 맡는다)** ══
#   열쇠|표식|그 표식이 있어야 하는 파일|기준 줄 수|지금 줄 수
#   🔴 도구 이미지에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탄다.
#   🔴 **넷 다 기준판에도 있던 파일**이다 — 새로 생긴 파일을 과녁으로 삼으면
#      「기준 0줄」이 **파일이 없어서 0** 인 것이라 아무것도 안 가른다.
#   🔴🔴 **넷이 서로 다른 갈래를 가린다** — 그 중 **둘은 번들에 표식이 아예 없는 갈래**다:
#      · quote-labor-cost.ts            — 인수·출하 검사 가름
#      · attachment-category.ts         — 🔴 **분류 다섯 거두기**(번들에는 표식이 없다)
#      · matcher-quote-template.ts      — 🔴 **2) 수리작업 빼기**(번들에는 표식이 없다)
#      · ShareDocFolderPickerDialog.tsx — 탐색기형 폴더 고르기
#   🔵 **넷 다 ASCII 다** — 한글 경계가 깨져도 이 절은 안 죽는다(대조 자리다).
TOOLMARKS='
astools|outgoingInspectionHours|src/lib/domain/quote-labor-cost.ts|0|2
astools|REPAIR_CASE_RETIRED_CATEGORIES|src/lib/domain/attachment-category.ts|0|4
astools|repairSectionDropped|src/lib/xlsx/matcher-quote-template.ts|0|2
astools|newFolderName|src/components/repair-cases/files/ShareDocFolderPickerDialog.tsx|0|4
'
TOOLMARKS_WANT=4
# 🔴 도구 이미지 **하나가** 몇 개를 돌아야 하는가 — 고리가 한 바퀴만 돌면 잡힌다.
TOOLMARKS_PER='
astools|4
'
TOOLMARKS_PER_WANT=1
PROBE_MISS=src/__dss_probe_no_such_file__.ts
# 🔴 **그 표식이 가리키는 짝 파일** — 이번에 생긴 새 파일이다. 열쇠|파일
#    🔴🔴 **drizzle/ 두 장은 여기 안 넣는다** — A/S tools 는 그 폴더를 **안 담는다.**
#       🔵 83번은 정반대였다(그 판은 .sql 두 장과 스냅샷 두 장이 이 표에 있었다).
#       🔴 넣으면 **멀쩡한 이미지가 ✗** 다. 그 둘은 **묶음**이 맡고 3-ㄴ 이 센다.
TOOLMARK_PAIRS='
astools|src/lib/domain/contact-folder-place.ts
astools|src/lib/domain/contact-folder-place.test.ts
astools|src/lib/storage/contact-folder-place-copy.test.ts
astools|src/components/repair-cases/files/contact-folder-make-folder.ts
astools|src/components/repair-cases/files/contact-folder-make-folder.test.ts
astools|src/components/common/BusyPopup.tsx
astools|src/components/common/busy-popup.test.tsx
astools|src/app/api/repair-cases/[id]/contact-folder/folders/route.ts
astools|src/app/api/repair-cases/[id]/contact-folder/folders/route-source.test.ts
'
TOOLMARK_PAIRS_WANT=9
# ══ 🔴🔴 **지운 파일 — 이미지에 「없어야」 한다** ══════════════════════
#   열쇠|지운 파일|그 자리를 대신한 파일
#   🔴🔴 **이번 판은 지운 파일이 2장이다**(83번은 0장). 🔵 **절을 그대로 쓰고 줄만 넣었다.**
#   🔴 **「있는가」만 재는 검사는 지우는 판을 못 막는다** — 지운 파일이 이미지에
#      남아 있으면 **옛 소스를 구운 것**이다.
#   🔵 **「대신 선 것」이 일대일 교체는 아니다** — 그 기능(「폴더 이름 (선택)」 칸)이
#      없어졌고, 올린 파일이 어느 폴더로 가는지를 정하는 자리는 이제
#      contact-folder-place.ts 다. 🔴 그 새 파일을 반대쪽으로 두어 「둘 다 없는」
#      꼴이 통과하지 않게 했다.
TOOLMARK_GONE='
astools|src/lib/domain/contact-folder-upload-folder-name.ts|src/lib/domain/contact-folder-place.ts
astools|src/lib/domain/contact-folder-upload-folder-name.test.ts|src/lib/domain/contact-folder-place.test.ts
'
TOOLMARK_GONE_WANT=2

# ══ 🔴 **핵심 파일 표본** — 도구 이미지가 담고 있어야 한다 ════════════
#   🔴 **없는 경로 하나를 함께 묻는다** — 「무조건 yes」인 검사인지 가른다.
#   🔴 **끝 둘이 글롭 잣대**다(대괄호 하나 · 괄호+대괄호 하나) — 목록을 넘기는 길이
#      끊기면 그 둘이 **먼저** no 로 떨어진다.
#   🔴 **drizzle/ 의 .sql 을 여기 넣지 마라** — A/S tools 는 그 폴더를 안 담는다.
#   🔵 **84-build.sh 의 AS_KEY_FILES 와 같은 열두 장**이다.
AS_KEY_FILES='
src/lib/domain/contact-folder-place.ts
src/components/repair-cases/files/contact-folder-make-folder.ts
src/components/common/BusyPopup.tsx
src/lib/domain/attachment-category.ts
src/lib/domain/quote-labor-cost.ts
src/lib/domain/quote-work-scope-suppression.ts
src/lib/xlsx/matcher-quote-template.ts
src/components/repair-cases/files/ShareDocFolderPickerDialog.tsx
src/components/repair-cases/files/ShrinkDownloadDialog.tsx
vendor/dss-core/src/schema/repair-labor.ts
src/app/api/repair-cases/[id]/contact-folder/folders/route.ts
src/app/(app)/quotes/[id]/print/page.tsx
'
AS_KEY_FILES_WANT=12
# 🔵 **다른 집의 목록은 여기 없다** — 82-deploy.sh 에 포털 10 · 게시판 6 ·
#    개선요청 5 · 재고 5 · 계측기 4 가 있고 83-deploy.sh 에 휴가 12 가 있다.
#    🔴 집마다 **담기지 않는 폴더가 달라서** 한 목록을 베끼면 **멀쩡한 이미지가 ✗** 다.

# ══ 🔴 public/ 기대값 — **집마다 다르다** ═════════════════════════════
#   열쇠|폴더가 있나(yes|no)|이미지 안 파일 수(참고)|**판정에 쓰는 최솟값**
#   🔴🔴 **넷째 칸을 지우지 마라.** 🔵 **A/S 는 차 있는 집**이다(9개).
#      🔴 **83번의 값(yes|0|0)을 그대로 두면 빈 public 이 그냥 통과한다** — 그래서
#      **참고 9 · 판정 최솟값 1** 로 올렸다(81·82번의 값이다).
#      🔴 거꾸로 휴가·재고에 9 를 들이대면 **멀쩡한 이미지가 ✗** 다(62번의 가짜 ✗).
#   🔵 **「폴더가 아예 없어야」 하는 가지(no)도 지우지 않았다** — 승인함이 그런 집이다.
PUBLIC_WANT='
as|yes|9|1
'
PUBLIC_WANT_N=1

# ══ 🔵 --count 가 세는 자리 — **A/S 의 것으로 바꿔 적었다** ═══════════
#   🔴🔴 **83번의 ①~⑧ 은 휴가의 자리였다** — 신청 줄 · 상태별 · 경조사 · 직원 ·
#      결재 단계 · 위임 · 공휴일. 🔴 그 집은 이번에 **한 줄도 안 올라가고**,
#      그대로 두면 **이 배포와 무관한 수**를 쏟아 낸다.
#   🔴 **휴가가 다시 올라가는 판에서는 83-deploy.sh 의 effect_counts 를 통째로 가져와라.**
#   🔵 **참고값을 안 적는다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없다(개발 DB 는
#      데모 자료라 수가 아주 다르다 — 「개발 DB 엔 과거 건이 없다」).
#      🔴 **지어낸 수를 적는 것이 안 적는 것보다 나쁘다** — 다음 판이 그것을 실측으로
#         읽는다. 🔵 이 판이 찍는 수가 **다음 판의 참고값**이 된다.
#   🔴 **✗ 를 내는 자리는 잣대 검사뿐이다**(없는 값으로 물어 0 이 나오는가).
#      나머지는 전부 **찍기만** 한다 — 단계로 갈리는 판정은 2절과 6절과 8절이 한다.
#   🔵 **자리를 이번 갈래 일곱이 닿는 곳으로 골랐다** — 수리 건 · 첨부 분류 ·
#      견적서 · 공수시간 · 수리 작업 목록 · 내자 견적서.
ASC_BOX=dss-pg-app
ASC_DB=dss_as
# ① 수리 건 — 바탕이 되는 수
ASC_REQ_ALL_SQL="select count(*) from repair_cases"
ASC_REQ_LIVE_SQL="select count(*) from repair_cases where is_deleted = false"
# 🔴 **잣대** — 없는 분류로 물어 0 이 나오는가(「무조건 0」인 질의를 가른다)
ASC_REQ_PROBE_SQL="select count(*) from attachments where category::text = '__dss_probe_no_such_category__'"
# ② 수리 건에 붙은 첨부를 **분류별로** — 🔴 GROUP BY 1 을 쓰지 않는다(62번이 그것
#    때문에 질의 둘을 거절당했다)
ASC_REQ_BY_STATUS_SQL="select category::text || ' | ' || count(*) from attachments where repair_case_id is not null and is_deleted = false group by category order by category"
# ③ 🔴 **이번 판이 거둔 분류 다섯**이 수리 건에 몇 장 붙어 있나
#    🔵 **값을 안 지운다** — 이미 올라간 파일은 그대로 보이고 내려받을 수 있다.
#       🔴 이 수가 **줄어들면 누가 자료를 지운 것**이다(이 배포는 한 장도 안 지운다).
ASC_CONDOLENCE_SQL="select count(*) from attachments where repair_case_id is not null and is_deleted = false and category::text in ('QUOTE','OSCILLOSCOPE_DATA','LOG_FILE','FIRMWARE','CIRCUIT_DIAGRAM')"
# ④ 🔴🔴 **이번 판이 만드는 칸이 켜진 견적서** — 적용 전에는 **질의가 거절된다**
#    (42703 · 칸 없음). 🔵 그래서 **칸이 있는지 먼저 묻고** 그때만 던진다.
ASC_LIMITED_SQL="select count(*) from quotes where outgoing_inspection_excluded = true"
# ⑤ 견적서 — 전체와 살아 있는 것
ASC_EMP_SQL="select count(*) from quotes where is_deleted = false"
# ⑥ 🔴 **공수시간 줄** — 이 배포가 **덮어쓰는** 표다(장비 종류마다 한 줄 · 셋)
ASC_STEPS_SQL="select count(*) from repair_labor_settings"
# ⑦ 수리 작업 목록 — 🔵 「2) 수리작업 빼기」가 **고른 작업 수**로 판정하므로 모수다
ASC_DELEG_SQL="select count(*) from repair_task_catalog where is_deleted = false"
# ⑧ 내자 견적서 표 — 뒷걸음(일흔셋째가 올린 표)
ASC_HOLIDAY_SQL="select count(*) from domestic_order_quotes"

# ══ 🔴🔴 운영 자료 조회 — **8절이 쓴다. SELECT 만 한다** ══════════════
#   🔴 **이 절이 이 판에서 새로 생겼다**(83-deploy.sh 에는 없다). 까닭은 0136 이
#      **운영 자료를 덮어쓰는 UPDATE 를 둘** 들고 있기 때문이다 — 사람이
#      `--migrate` 로 갈지를 **그 숫자를 보고** 정해야 한다.
#   🔴 **84-build.sh 의 8절과 같은 질의다** — 개발 PC 의 수와 여기 수를 **맞댈 수**
#      **있게** 글자 그대로 맞췄다. 🔴 두 자리를 따로 쓰면 어긋난 까닭을 영영 못 가른다.
#   🔴🔴 **단계마다 읽을 칸이 다르다** — outgoing_inspection_hours 는 **0136 이 만드는
#      칸**이라 적용 전에는 **없다**. 🔵 그래서 칸이 있는지를 **먼저 묻고** 질의를 고른다.
AS_LABOR_COL_SQL="select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'repair_labor_settings' and column_name = 'outgoing_inspection_hours'"
#   🔵 **NULL 은 0 이 아니라 「없음」이다** — '-' 로 받아 셈에서 **빼 버린다**(앱이
#      하는 그대로다 · src/lib/domain/quote-labor-cost.ts).
AS_LABOR_SQL_BEFORE="select equipment_kind || '|' || hourly_rate || '|' || coalesce(investigation_hours::text, '-') || '|' || '-' || '|' || coalesce(power_test_hours::text, '-') || '|' || coalesce(document_hours::text, '-') from repair_labor_settings order by equipment_kind"
AS_LABOR_SQL_AFTER="select equipment_kind || '|' || hourly_rate || '|' || coalesce(investigation_hours::text, '-') || '|' || coalesce(outgoing_inspection_hours::text, '-') || '|' || coalesce(power_test_hours::text, '-') || '|' || coalesce(document_hours::text, '-') from repair_labor_settings order by equipment_kind"
AS_LABOR_ROWS_WANT=3
AS_INV_HOURS_WANT=10
AS_OUT_HOURS_WANT=3
AS_HOURLY_RATE_NOTE=100000
#   🔵 **옛 견적서 몇 장이 바뀌나** — 0136 의 둘째 UPDATE 가 닿는 줄이다.
#      🔴 **is_deleted 로 거르지 않는다**(마이그레이션도 안 거른다). 다만 살아 있는
#         장과 휴지통에 든 장을 **갈라서** 보여 준다.
AS_QUOTES_SQL="select count(*) from quotes where investigation_excluded = true"
AS_QUOTES_ALIVE_SQL="select count(*) from quotes where investigation_excluded = true and is_deleted = false"
AS_QUOTES_TRASH_SQL="select count(*) from quotes where investigation_excluded = true and is_deleted = true"
#   🔴 **반대쪽을 같은 줄에서 센다** — 전체 견적서 수.
AS_QUOTES_ALL_SQL="select count(*) from quotes"
#   🔴🔴 **적용 뒤에 쓰는 잣대** — 둘째 UPDATE 가 닿은 장 수. 적용이 끝나면
#      이 값이 AS_QUOTES_SQL 과 **같아야** 한다(그 UPDATE 가 바로 그 조건이다).
#      🔵 적용 전에는 칸이 없어 오류가 나므로 **6-ㅅ 안에서만** 부른다.
AS_QUOTES_OUT_SQL="select count(*) from quotes where outgoing_inspection_excluded = true"
#   🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
AS_DB_PROBE_SQL="select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and c.relname = '__dss_probe_no_such_table__'"

# ══ 🔴 설정 파일 — .env 쪽과 env/*.env 쪽을 **둘 다** 본다 ════════════
ENV_NAS=$D/deploy/.env.nas
ENV_FILES="$D/deploy/env/as.env $D/deploy/env/auth.env $D/deploy/env/po.env $D/deploy/env/inventory.env $D/deploy/env/leave.env $D/deploy/env/meters.env $D/deploy/env/approvals.env"

# ══ 🔵 공유폴더 — 🔴 **한 번 빼면 다시 넣는 사람이 없다**(4절) ════════
KYO_SRC=/kyosan-src;        KYO_SRC_MIN=600
KYO_CONV=/kyosan-converted; KYO_CONV_MIN=100
PO_ARCHIVE=/purchase-order-archive
PO_APP_CN=dss-po
PO_WRITE_TABLE=repair_cases

# ══════════════════════════════════════════════════════════════════════
MODE=${1:---check}
case "$MODE" in
  --check|--count|--preload|--migrate|--go|--rollback) ;;
  *) printf '쓰는 법: %s [--check|--count|--preload|--migrate|--go|--rollback]\n' "$0"
     printf '🔴 **--tools 는 없습니다** — 73·72·70·69 번에 있던 자리입니다.\n'
     printf '   🔴🔴 **이번 판은 마이그레이션이 1건이고 --migrate 가 DB 를 실제로 바꿉니다**\n'
     printf '   (덤프를 뜨고 · **묶음을 볼륨에 풀고**(새 .sql 한 장이 그 안에 있습니다) ·\n'
     printf '    **도구 태그를 갈고** · db:preflight · db:migrate 를 돌린 뒤\n'
     printf '    **수가 136 → 137 로 늘었는지** 다시 세고 ·\n'
     printf '    **enum 값 OUTGOING_INSPECTION 과 칸 둘이 생겼는지**를 값으로 봅니다).\n'
     printf '   🔴🔴 **그리고 운영 자료를 덮어쓰는 UPDATE 가 둘 있습니다** — 공수시간 세 줄과\n'
     printf '      「조사작업 제외」를 켠 옛 견적서. 🔵 **--check 의 8절이 그 수를 미리 보여 줍니다.**\n'
     printf '   🔴🔴 **묶음을 보내야 합니다** — A/S 는 .sql 이 **볼륨**에서 돕니다.\n'
     printf '      안 보내면 적용이 **0건으로 조용히 끝납니다**(31·39번).\n'
     printf '   🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다).\n'
     exit 2 ;;
esac

mkdir -p "$D/setup/logs" 2>/dev/null
LOG="$D/setup/logs/deploy84-$(printf '%s' "$MODE" | tr -d '-')-$STAMP.log"
exec > >(tee -a "$LOG") 2>&1

PASS=0; FAIL=0; UNK=0
ok()   { PASS=$((PASS+1)); printf '  ✓ %s\n' "$1"; }
bad()  { FAIL=$((FAIL+1)); printf '  ✗ %s\n' "$1"; }
unk()  { UNK=$((UNK+1));   printf '  ? %s — 못 쟀다 (%s)\n' "$1" "$2"; }
hm()   { printf '  ⚠️ %s\n' "$1"; }
say()  { printf '    %s\n' "$1"; }
step() { printf '\n%s\n' "══ $1"; }
doubt() { say "🔵 ✗ 가 났으면 **검사 자신을 먼저 의심하세요** — 처음 도는 코드라"
          say "   기대값이 틀릴 확률이 배포만큼 높습니다. ✓ 쪽 오판은 영영 안 드러납니다."; }
stop() { printf '\n%s\n' "🔴 멈춥니다 — $1"; printf '%s\n' "   로그: $LOG"; exit 1; }

isnum() { case "${1:-}" in (''|*[!0-9]*) return 1;; (*) return 0;; esac; }
rows_of() { printf '%s\n' "$1" | grep -v '^[[:space:]]*$'; }
field() { printf '%s' "$1" | cut -d'|' -f"$2"; }
row_by_key() { # 1 표 2 열쇠
  rows_of "$1" | while IFS= read -r r; do
    [ "$(field "$r" 1)" = "$2" ] && printf '%s' "$r"
  done
}
# 🔴 도구 열쇠(astools)에서 집 열쇠(as)를 뽑는다.
repo_key_of() { printf '%s' "${1%tools}"; }

# ── compose 를 읽고 고치는 길 ────────────────────────────────────────
#   🔴 **저장소 사본을 한 번도 안 본다** — 운영보다 아홉 판 뒤처진 적이 있다(⑦).
svc_block() { # 1 서비스 — 그 블록의 줄 번호 범위를 찍는다
  awk -v s="  $1:" '
    $0 == s { inb = 1; start = NR; next }
    inb && /^  [a-zA-Z]/ { print start "," NR - 1; inb = 0 }
    END { if (inb) print start "," NR }
  ' "$CF" | head -1
}
svc_image_line() { # 1 서비스 → "줄번호 태그"
  local rng a b
  rng=$(svc_block "$1"); [ -n "${rng:-}" ] || return 0
  a=${rng%,*}; b=${rng#*,}
  awk -v a="$a" -v b="$b" 'NR>=a && NR<=b && $1=="image:" {print NR, $2; exit}' "$CF"
}
svc_image() { svc_image_line "$1" | awk '{print $2}'; }
svc_image_lineno() { svc_image_line "$1" | awk '{print $1}'; }
nf_at() { awk -v n="$1" 'NR==n {print NF}' "$CF"; }

# 🔴 image: 줄을 **한 줄만** 바꾼다. 치환 전에 그 줄의 낱말 수가 2 인지 본다 —
#    줄 끝에 주석이 붙어 있으면 **주석의 마지막 낱말**이 태그로 바뀌고
#    image: 값은 그대로 남는다(48번이 데인 자리다).
swap_image() { # 1 서비스 2 새 태그 → 0 성공 / 1 실패
  local n f cur now
  n=$(svc_image_lineno "$1")
  if [ -z "${n:-}" ]; then bad "compose 에 $1 의 image: 줄이 없다"; return 1; fi
  f=$(nf_at "$n")
  if [ "${f:-0}" != "2" ]; then
    bad "$1 의 image: 줄(${n})에 낱말이 ${f}개다 — 2 를 기대했다(줄 끝 주석?)"
    say "      🔴 그대로 치환하면 **주석의 마지막 낱말**이 태그로 바뀝니다. 손으로 고치세요."
    return 1
  fi
  cur=$(svc_image "$1")
  sed -i "${n}s|^\( *image: \).*$|\1$2|" "$CF" || { bad "$1 의 image: 줄을 못 고쳤다"; return 1; }
  now=$(svc_image "$1")
  if [ "$now" = "$2" ]; then ok "$1 image: $cur → $2 (${n}줄)"; return 0; fi
  bad "$1 의 image: 가 $now 다 — $2 를 기대했다"; return 1
}

# ── DB 에 묻는 길 ────────────────────────────────────────────────────
#   🔴🔴 **고리 결함의 처방** — -i 를 떼고 함수 정의에 </dev/null 을 붙인다.
#      고리 안에서 stdin 을 빨아들이는 명령을 부르면 **고리가 한 바퀴만 돈다.**
#      🔴 **이번 판은 집이 둘이라 그 결함이 실제로 티가 난다.**
#   🔵 psql · pg_dump 는 stdin 을 **안 읽는다** — -i 가 애초에 필요 없었다.
pgq() { # 1 상자 2 DB 3 SQL
  "$DOCKER" exec "$1" sh -c "psql -U \"\$POSTGRES_USER\" -d $2 -tAc \"$3\"" </dev/null 2>/dev/null | tr -d ' \r'
}
pgrows() { "$DOCKER" exec "$1" sh -c "psql -U \"\$POSTGRES_USER\" -d $2 -tAc \"$3\"" </dev/null 2>/dev/null | tr -d '\r'; }
pgn() { local v; v=$(pgq "$1" "$2" "$3"); isnum "$v" && printf '%s' "$v"; }
mig_count() { pgn "$1" "$2" 'select count(*) from drizzle.__drizzle_migrations'; }
has_table() { pgn "$1" "$2" "select count(*) from information_schema.tables where table_schema='public' and table_name='$3'"; }
table_rows() { pgn "$1" "$2" "select count(*) from $3"; }
# 🔴 **칸은 「있는가」만 묻지 않는다** — 자료형과 NULL 허용까지 본다. 같은 이름으로
#    다른 꼴을 만든 것은 「있는가」로 안 갈린다(2026-11-07 에 배운 것).
has_column() { pgn "$1" "$2" "select count(*) from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }
col_type()   { pgq "$1" "$2" "select data_type from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }
col_null()   { pgq "$1" "$2" "select is_nullable from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }

# 🔴 **compose 도 stdin 을 읽는다** — 같은 까닭으로 </dev/null 을 붙인다.
dct() { ( cd "$D/deploy" && "$DOCKER" compose -f "$CF" --env-file .env.nas --profile tools "$@" </dev/null ); }
dcu() { ( cd "$D/deploy" && "$DOCKER" compose -f "$CF" --env-file .env.nas "$@" </dev/null ); }

# 🔴 이미지 안을 여는 길 — **경로를 상대로 넘기고 /app/ 를 컨테이너 안에서 붙인다**(⑬).
dock() { "$DOCKER" run --rm --entrypoint sh "$@" </dev/null 2>/dev/null | tr -d '\r'; }

# ── 앱이 답하는가 ────────────────────────────────────────────────────
#   🔴 **3xx 를 통과로 센다** — A/S 는 **307** 로 로그인에 보낸다.
#      빠뜨리면 **멀쩡한 사이트가 ✗ 로 나온다**(2026-10-30 실측).
http_code() { # 1 호스트포트
  curl -s -o /dev/null -w '%{http_code}' --max-time 8 "http://127.0.0.1:$1/" 2>/dev/null
}
http_ok() { printf '%s' "${1:-}" | grep -qE '^(200|30[1237])$'; }

# ── 🔴 지금 운영이 어느 단계인가 ─────────────────────────────────────
#   PRE  옛 태그   NEW 새 태그   ODD 그 밖
state_of() { # 1 지금 2 옛 3 새
  if [ "${1:-}" = "$3" ]; then printf 'NEW'
  elif [ "${1:-}" = "$2" ]; then printf 'PRE'
  else printf 'ODD'; fi
}

printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' "  84-deploy.sh — 여든째 배포 ($MODE)"
printf '%s\n' "   때      : $(date '+%F %T')"
printf '%s\n' "   로그    : $LOG"
printf '%s\n' "   compose : $CF"
printf '%s\n' "   앱 **1** · 도구 **1** · tar **2** · 🔴 **묶음 1** · 🔴🔴 **마이그레이션 1건 · DB 가 바뀐다**"
printf '%s\n' "   (A/S dss_as **${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT}** · 0136 인수/출하 검사 가름)"
printf '%s\n' "   안 건드리는 집 **${KEEP_BOXES_WANT}** · 안 바뀌는 DB **${MIGS_KEEP_WANT}**"
printf '%s\n' "   🔴🔴 **이 판은 83번보다 더 멀리 갑니다 — 운영 자료를 덮어씁니다.**"
printf '%s\n' "      83번은 **더하기만** 했습니다(표 하나 · 칸 둘). 이 판은 **UPDATE 가 둘**입니다:"
printf '%s\n' "      · 공수시간 세 줄을 **조건 없이** 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로"
printf '%s\n' "      · 「조사작업 제외」를 켠 **옛 견적서**에 출하 검사 제외도 켠다"
printf '%s\n' "      🔵 **--check 의 8절이 그 수를 미리 보여 줍니다** — 그것을 보고 정하세요."
printf '%s\n' "   🔴 1-ㄷ 이 **열을 같은 자리에서** 못 박습니다 — 안 건드리는 아홉은 1 ·"
printf '%s\n' "      **올라가는 하나(dss-as)는 0**(목록에 있으면 끝의 맞대기가 가짜 ✗ 를 냅니다)."
printf '%s\n' "   🔴🔴 **기능 표식 여섯 중 다섯이 한글입니다**(83번은 반대였습니다) — 1-ㅂ 이"
printf '%s\n' "      ✗ 면 **그 다섯이 한꺼번에** 0 이 됩니다."
printf '%s\n' "      🔴 그때는 **이미지가 아니라 검사가 깨진 것**입니다(ASCII 쪽이 ✓ 인 것이 증거)."
printf '%s\n' "   🔴🔴 **묶음을 먼저 풀어야 합니다** — A/S 는 .sql 이 **볼륨**에서 돕니다."
printf '%s\n' "      옛 볼륨(${AS_VOL_SQL_WAS}장)으로 db:migrate 를 돌리면 **0건으로 조용히 끝납니다.**"
printf '%s\n' "   🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다)."
printf '%s\n' "══════════════════════════════════════════════════════════════"
# 🔴 **제 md5 를 스스로 찍는다** — DSM 터미널이 긴 명령을 잘라 먹으므로
#    개발 PC 의 Get-FileHash 와 **눈으로 맞댄다.**
printf '  이 파일의 md5: %s\n' "$(md5sum "$0" 2>/dev/null | awk '{print $1}')"
printf '%s\n' "  🔴 **위 값을 개발 PC 의 Get-FileHash -Algorithm MD5 84-deploy.sh 와 맞대세요.**"
printf '%s\n' "     다르면 **올리다 잘린 것**입니다 — 그대로 쓰면 아래 검사가 통째로 거짓이 됩니다."

if [ ! -f "$CF" ]; then stop "compose 파일이 없다 — $CF"; fi
if [ ! -x "$DOCKER" ]; then stop "도커를 못 찾았다 — $DOCKER"; fi

# ══════════════════════════════════════════════════════════════════════
# ── 1. 지금 상태 ──────────────────────────────────────────────────────
# ══════════════════════════════════════════════════════════════════════
step "1. 지금 상태 — **운영이 실제로 쓰는 것**만 본다 (저장소 사본을 안 믿는다)"

# 1-ㄱ-0. 🔴 덤프 이름과 compose 사본 이름의 판 꼬리표가 같은가
# 🔴 **이 줄은 바깥을 안 잰다** — 이 파일 안의 BK 와 DUMP_VER 가 **서로** 맞는지만 본다.
#    59번이 BK 는 v55 로 올리고 DUMP_VER 은 v54 로 두어 덤프가 엉뚱한 이름으로 쌓였다.
# 🔴 [실측 2026-11-18] 여기가 「compose 사본은 **v** 인데 덤프는 v58 다」로 **가짜 ✗**
#    를 냈다. 까닭은 잣대였다 — grep -o 'v[0-9]*' 는 별표라 **숫자 0개도 맞는다.**
#    🔴 판 꼬리표는 **파일 이름 쪽에만** 있으므로 basename 을 먼저 떼고,
#       별표가 아니라 **더하기(한 자리 이상)**로 센다.
b1=$(basename "$BK" | grep -oE 'v[0-9]+' | head -1)
printf '    덤프 꼬리표 %s · compose 사본 이름 %s → 뽑은 꼬리표 [%s]\n' "$DUMP_VER" "$(basename "$BK")" "${b1:-못 뽑음}"
if [ -z "${b1:-}" ]; then
  unk "compose 사본의 판 꼬리표" "이름에서 v숫자 를 못 뽑았다 — 잣대를 보세요"
elif [ "$b1" = "$DUMP_VER" ]; then ok "덤프와 compose 사본의 판 꼬리표가 같다 ($DUMP_VER)"
else bad "compose 사본은 $b1 인데 덤프는 $DUMP_VER 다 — 59번이 이 자리를 놓쳤다"; fi

# 1-ㄱ. 🔴 운영이 지금 쓰는 태그 — 앱 **하나**
say ""
say "── 1-ㄱ. 🔵 앱 **하나** — compose 의 image: 줄을 **통째로** 찍는다"
say "🔵 82번은 여기가 **여덟 줄**이었습니다. 🔴 **고리 꼴을 그대로 뒀고 줄만 줄였습니다.**"
say "🔴 끝의 관문이 「몇 집을 봤는가」를 값으로 셉니다 — 🔴 **집이 하나라 그 관문이**"
say "   **다시 약해집니다**(한 바퀴와 끊긴 것이 같은 수입니다)."
say "🔵 82번은 **포털을 맨 마지막**에 두어야 했습니다(내려가 있는 동안 일곱 사이트의"
say "   로그인이 멈춥니다). 🔵 **이 판에는 포털이 없어 차례가 뜻을 안 갖습니다.**"
PHASE_APP_NEW=0; PHASE_APP_PRE=0; PHASE_APP_ODD=0; SITE_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  K=$(field "$r" 1); SVC=$(field "$r" 2); CN=$(field "$r" 3)
  NEW=$(field "$r" 4); OLD=$(field "$r" 5); PORT=$(field "$r" 7); NAME=$(field "$r" 8)
  SITE_SEEN=$((SITE_SEEN+1))
  ln=$(svc_image_line "$SVC")
  cur=$(printf '%s' "$ln" | awk '{print $2}')
  st=$(state_of "${cur:-}" "$OLD" "$NEW")
  case "$st" in
    NEW) PHASE_APP_NEW=$((PHASE_APP_NEW+1)) ;;
    PRE) PHASE_APP_PRE=$((PHASE_APP_PRE+1)) ;;
    *)   PHASE_APP_ODD=$((PHASE_APP_ODD+1)) ;;
  esac
  printf '      %-14s %-16s %-24s %s\n' "$NAME" "$SVC" "${cur:-없음}" "$st"
  if [ -z "${cur:-}" ]; then
    bad "$NAME — compose 에 $SVC 의 image: 줄이 **없다**"
    say "      🔴 **멈추고 알리세요.**"
  elif [ "$st" = "ODD" ]; then
    hm "$NAME 가 ${cur} 다 — 옛 $OLD 도 새 $NEW 도 아니다. **사람이 보세요**"
  fi
  s=$("$DOCKER" inspect -f '{{.State.Status}}' "$CN" 2>/dev/null)
  i=$("$DOCKER" inspect -f '{{.Config.Image}}' "$CN" 2>/dev/null)
  c=$(http_code "$PORT")
  printf '        상자 %-10s 도는 이미지 %-24s 127.0.0.1:%s → %s\n' "${s:-없음}" "${i:-}" "$PORT" "${c:-못 읽음}"
  if [ "${s:-}" = running ]; then ok "$NAME 상자가 돈다"
  else bad "$NAME 상자가 ${s:-없음} 다 — 배포 전에 이미 멈춰 있다"; fi
  if http_ok "${c:-}"; then ok "$NAME 가 답한다 ($c — 3xx 는 로그인으로 보내는 것이다)"
  else bad "$NAME 가 $c 를 돌려준다 — 200 이나 3xx 를 기대했다"; fi
done <<ENDSITE1
$(rows_of "$SITES")
ENDSITE1
# 🔴 **표본이 비어서 공짜로 통과하지 않게** 한다.
[ "$SITE_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "앱을 ${SITE_SEEN}곳만 봤다 — ${SITES_WANT}곳을 기대했다. SITES 표가 깨졌다"
say "앱 단계 — 새 판 ${PHASE_APP_NEW} · 옛 판 ${PHASE_APP_PRE} · 그 밖 ${PHASE_APP_ODD}"

# 1-ㄴ. 도구 **하나**
say ""
say "── 1-ㄴ. 🔴 도구 **하나** — **--migrate 가 이 줄을 간다**"
say "🔴🔴 **이 판에서는 「도구를 가는 것」과 「묶음을 푸는 것」이 둘 다 전제입니다.**"
say "   🔴 **새 .sql 한 장(0136)은 그 이미지 안에 없습니다** — A/S 는 **볼륨**이 정본입니다."
say "      옛 볼륨(${AS_VOL_SQL_WAS}장)으로 db:migrate 를 돌리면 **0건으로 조용히 끝나고**"
say "      겉으로는 성공으로 보입니다(31·39번이 겪었습니다)."
say "   🔴 **도구를 안 갈면 옛 공용 스키마(vendor/dss-core)로 돕니다** — 새 칸 둘과"
say "      enum 값을 모르는 채로 db:migrate 와 db:preflight 가 돌게 됩니다."
say "   🔵 **npm 명령은 39 → 39 로 안 늘었습니다** — 41번의 Missing script 는 이번에 안 걸립니다."
say "🔵 **자리는 --migrate 안 그대로 뒀습니다** — 거기서 **묶음을 풀고 · 도구 태그를 갈고**"
say "   **수를 다시 셉니다.** 자리를 옮기면 그 되세기가 통째로 사라집니다."
say "🔴🔴 **.sql 이 어디서 도는지가 집마다 세 가지입니다:**"
say "   · 🔵 **A/S 가 여기입니다** — **볼륨**이 정본(/volume1/dss/as-migrations · 이미지 안은 **${AS_IMG_SQL_WANT}장**)"
say "   · 휴가·재고·게시판·개선요청·포털 — **이미지**가 정본(도구 태그가 곧 적용의 전제)"
say "   · 계측기 — 🔴 **도구가 drizzle/ 을 아예 안 담습니다**(0장 · db:migrate 를 못 부릅니다)"
say "   🔴 한 잣대로 뭉뚱그리면 **셋 중 둘이 반드시 가짜 ✗** 입니다(69번의 경고)."
say "🔴🔴 **2-ㄷ 의 뜻이 83번과 바뀌었습니다** — 거기는 「도구 이미지 안이 몇 장인가」를"
say "   쟀고, 이 판은 **볼륨이 몇 장인가**를 잽니다(${AS_VOL_SQL_WAS} → ${AS_VOL_SQL_WANT})."
say "   🔴 **그 꼴을 그대로 베끼면 가짜 ✗ 입니다.**"
PHASE_TOOL_NEW=0; PHASE_TOOL_PRE=0; TOOL_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  SVC=$(field "$r" 2); NEW=$(field "$r" 3); OLD=$(field "$r" 4)
  NAME=$(field "$r" 6); WHY=$(field "$r" 7)
  TOOL_SEEN=$((TOOL_SEEN+1))
  cur=$(svc_image "$SVC")
  st=$(state_of "${cur:-}" "$OLD" "$NEW")
  case "$st" in NEW) PHASE_TOOL_NEW=$((PHASE_TOOL_NEW+1)) ;; PRE) PHASE_TOOL_PRE=$((PHASE_TOOL_PRE+1)) ;; esac
  printf '      %-10s %-16s %-24s %s\n' "$NAME" "$SVC" "${cur:-없음}" "$st"
  printf '        왜 가는가: %s\n' "$WHY"
  if [ -z "${cur:-}" ]; then
    bad "$NAME — compose 에 $SVC 가 **없다**"
  elif [ "$st" = "ODD" ]; then
    hm "$NAME 가 ${cur} 다 — 옛 $OLD 도 새 $NEW 도 아니다. 사람이 보세요"
  fi
done <<ENDTOOL1
$(rows_of "$TOOLS")
ENDTOOL1
[ "$TOOL_SEEN" = "$TOOLS_WANT" ] && ok "도구 ${TOOLS_WANT}개를 다 봤다 (표본이 비지 않았다)" \
  || bad "도구를 ${TOOL_SEEN}개만 봤다 — ${TOOLS_WANT}개를 기대했다"
say "도구 단계 — 새 판 ${PHASE_TOOL_NEW} · 옛 판 ${PHASE_TOOL_PRE}"

# 🔴 단계를 정한다 — 가지를 나누는 변수다.
if [ "$PHASE_APP_NEW" = "$SITES_WANT" ] && [ "$PHASE_TOOL_NEW" = "$TOOLS_WANT" ]; then PHASE=POST
elif [ "$PHASE_APP_PRE" = "$SITES_WANT" ] && [ "$PHASE_TOOL_PRE" = "$TOOLS_WANT" ]; then PHASE=PRE
elif [ "$PHASE_APP_PRE" = "$SITES_WANT" ] && [ "$PHASE_TOOL_NEW" = "$TOOLS_WANT" ]; then PHASE=MID
else PHASE=ODD; fi
printf '\n  🔴 **지금 단계: %s**\n' "$PHASE"
case "$PHASE" in
  PRE)  say "아직 아무것도 안 갈아 끼웠습니다 — --preload 부터 가세요." ;;
  MID)  say "🔴 **--migrate 까지 돌았습니다**(도구만 새 판). 다음은 --go 입니다."
        say "   🔵 --go 뒤에 --rollback 으로 앱만 되돌린 상태도 여기 보입니다."
        say "   🔵🔵 **이 판은 그 둘을 DB 로 가를 수 있습니다** — 82번과 다른 자리입니다."
        say "      🔵 --migrate 가 돌았으면 dss_as 는 **${AS_DB_MIGS_WANT}** 이고 enum 값 ${ENUM_VALUE} 도 **있습니다.**"
        say "      🔴 다만 **--go 를 돌렸는지 되돌렸는지**는 DB 로 못 가립니다(둘 다 같은 꼴입니다) —"
        say "         **로그 파일 이름**을 보세요: deploy84-go-… 뒤에 deploy84-rollback-… 이 있는지." ;;
  POST) say "--go 까지 돌았습니다. --count 로 뒤의 수를 재세요." ;;
  ODD)  hm "단계가 섞여 있습니다 — 위 표를 사람이 보세요. **막지는 않습니다.**"
        say "      🔵 **집이 하나라 섞일 자리가 적습니다** — 앱과 도구가 서로 다른 판이면"
        say "         MID(도구만 새 판)가 맞고, 그 밖이면 누가 손으로 고친 것입니다."
        say "      🔴 **DB 는 2절이 따로 잽니다** — 단계가 ODD 라도 거기서 DBPHASE 를 보세요." ;;
esac

# 1-ㄷ. 🔴 안 건드리는 **아홉** — 「옆으로 안 샜다」는 증거
say ""
say "── 1-ㄷ. 🔴 안 건드리는 **아홉** — 도는가 · 어느 이미지인가 · 언제 켜졌는가"
say "🔴 **도는가만 보지 않습니다** — 이미지와 켜진 때를 **적어 두고 끝에서 맞댑니다.**"
say "   2026-11-18 에 ✗ 가 바로 그 자리에서 났습니다(DB 가 Recreate 됐습니다)."
say "🔵 **아홉 그대로입니다**(83번도 아홉) — 🔴 **다만 목록의 내용이 다릅니다.**"
say "   🔵 아홉은 휴가 · 재고 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털 · PO · RF이슈관리."
say "   🔴 83번에는 **dss-as** 가 여기 있었고 **dss-leave** 가 빠져 있었습니다 — 이 판은 반대입니다."
say "🔴🔴 **올라가는 dss-as 는 이 목록에 있으면 안 됩니다** — 있으면 끝의 맞대기가"
say "   「그 집이 달라졌다」로 **가짜 ✗** 를 냅니다(이미지와 켜진 때가 당연히 달라집니다)."
say "   🔵 **열을 같은 자리에서 함께 셉니다** — 한쪽만 재면 번호가 빗나가도 통과합니다."
say "🔵 **박아 둔 시각이 한 글자도 없습니다** — 여기서 찍은 값을 끝에서 맞댑니다."
KEEP_SEEN=0
KEEP_SNAP=""
for c in $KEEP_BOXES; do
  KEEP_SEEN=$((KEEP_SEEN+1))
  s=$("$DOCKER" inspect -f '{{.State.Status}}' "$c" 2>/dev/null)
  i=$("$DOCKER" inspect -f '{{.Config.Image}}' "$c" 2>/dev/null)
  t=$("$DOCKER" inspect -f '{{.State.StartedAt}}' "$c" 2>/dev/null)
  printf '      %-18s %-10s %-26s 켜진 때 %s\n' "$c" "${s:-없음}" "${i:-}" "${t:-}"
  [ "${s:-}" = running ] || bad "$c 가 안 돈다 — 안 건드렸어야 한다"
  KEEP_SNAP="$KEEP_SNAP$c|${i:-없음}|${t:-없음}
"
done
[ "$KEEP_SEEN" = "$KEEP_BOXES_WANT" ] && ok "안 건드리는 ${KEEP_BOXES_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "안 건드리는 상자를 ${KEEP_SEEN}개만 봤다 — ${KEEP_BOXES_WANT}개를 기대했다"
# 🔴🔴 **열을 같은 자리에서 함께 못 박는다** — 「있는가」만 재면 번호가 빗나가도
#    통과한다. 🔵 **안 건드리는 아홉은 KEEP_BOXES 에서, 올라가는 하나는 SITES 에서**
#    꺼낸다 — 손으로 두 번 적지 않는다.
#    🔴 71·72번은 포털만, 73번은 포털과 재고만, 77번은 셋, 81번은 넷, 82번은 열을 쟀다.
nkeep=0; nbad=0
for c in $KEEP_BOXES; do
  n=$(printf '%s\n' "$KEEP_BOXES" | tr ' ' '\n' | grep -cFx "$c" || true)
  printf '      안 건드리는 목록에 %-18s 가 있나: %s개 (기대 1)\n' "$c" "${n:-?}"
  if [ "${n:-x}" = "1" ]; then nkeep=$((nkeep+1))
  else bad "$c 가 「안 건드리는 집」에 **안 들어 있다** — 🔴 그 집을 한 번도 안 재게 된다"; nbad=$((nbad+1)); fi
done
nsite=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  c=$(field "$r" 3)
  n=$(printf '%s\n' "$KEEP_BOXES" | tr ' ' '\n' | grep -cFx "$c" || true)
  printf '      안 건드리는 목록에 %-18s 가 있나: %s개 (기대 0 — **이번에 올라가는 집이다**)\n' "$c" "${n:-?}"
  if [ "${n:-x}" = "0" ]; then nsite=$((nsite+1))
  else bad "$c 가 「안 건드리는 집」에 **들어 있다** — 🔴 끝의 맞대기가 **가짜 ✗** 를 낸다"; nbad=$((nbad+1)); fi
done <<ENDKEEPX
$(rows_of "$SITES")
ENDKEEPX
printf '      본 것 — 남는 집 %s / %s · 올라가는 집 %s / %s · 어긋난 것 %s (기대 0)\n' \
  "$nkeep" "$KEEP_BOXES_WANT" "$nsite" "$SITES_WANT" "$nbad"
if [ "$nkeep" = "$KEEP_BOXES_WANT" ] && [ "$nsite" = "$SITES_WANT" ] && [ "$nbad" = "0" ]; then
  ok "안 건드리는 ${KEEP_BOXES_WANT}집은 **목록에 있고** 올라가는 ${SITES_WANT}집은 **목록에 없다** (이 배포의 전제와 맞다)"
else
  bad "본 것이 남는 집 ${nkeep} · 올라가는 집 ${nsite} 다 — ${KEEP_BOXES_WANT} · ${SITES_WANT} 를 기대했다"
  doubt
fi
DB_SEEN=0
for c in $KEEP_DB; do
  DB_SEEN=$((DB_SEEN+1))
  s=$("$DOCKER" inspect -f '{{.State.Status}}' "$c" 2>/dev/null)
  t=$("$DOCKER" inspect -f '{{.State.StartedAt}}' "$c" 2>/dev/null)
  printf '      %-18s %-10s 켜진 때 %s\n' "$c" "${s:-없음}" "${t:-}"
  [ "${s:-}" = running ] || bad "$c 가 안 돈다 — DB 가 멈춰 있다"
done
[ "$DB_SEEN" = "$KEEP_DB_WANT" ] && ok "DB 상자 ${KEEP_DB_WANT}개를 다 봤다" \
  || bad "DB 상자를 ${DB_SEEN}개만 봤다"
DBSTART_BEFORE=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-app 2>/dev/null)
DBSTART_BEFORE2=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-auth 2>/dev/null)
ok "DB 둘의 켜진 때를 적어 두었다 (끝에서 다시 봐 **안 멈췄다**는 증거로 쓴다)"
say "🔵 **이번 판이 고치는 DB 는 dss-pg-app 안의 dss_as 하나**입니다 —"
say "   dss-pg-auth 안의 것은 **한 글자도 안 건드립니다.**"
say "   🔴🔴 **다만 PO 가 같은 dss_as 를 함께 씁니다** — 그 집 코드는 새 칸과 enum 값을"
say "      모릅니다(머리말의 ⑧). 🔵 지금은 직원 접근이 닫혀 있어 안전합니다."
say "   🔵 **켜진 때 맞대기는 둘 다 그대로 둡니다** — 그것은 「DB 상자가 다시 뜨지"
say "      않았는가」를 재는 자리라 집이 올라가든 말든 남습니다(--no-deps 가 들었는지"
say "      보는 유일한 자리입니다)."
say "🔴🔴 **go_gate 는 DB 를 일곱 잽니다** — 움직이는 하나(dss_as)와 안 바뀌는 여섯"
say "   (dss_leave · dss_inventory · dss_board · dss_improvements · dss_meters · dss_auth)."
say "   🔵 **상자가 살아 있어도 그 안의 DB 하나가 없어지거나 권한이 닫히면 그 집만**"
say "   **죽습니다** — 그래서 **DB 이름마다 따로** 묻습니다."
say "   🔵 **승인함은 DB 가 없어** 그 관문에 없습니다 — 「빠뜨린 것」이 아닙니다."

# 1-ㄹ. 설정 파일 — 중복 키와 auto (🔴 값은 한 글자도 안 찍는다)
say ""
say "── 1-ㄹ. 🔴 설정 파일 — 중복 줄과 auto (**값은 안 찍는다**)"
say "🔴 중복 줄은 **아래가 이깁니다** — 위를 고치고 아래에 또 적은 것이 원인입니다."
say "🔵 **올라가는 집은 as.env 하나**지만 **일곱을 다 봅니다** — 한 번 빼면 다시"
say "   넣는 사람이 없습니다."
ENV_SEEN=0
for f in $ENV_NAS $ENV_FILES; do
  ENV_SEEN=$((ENV_SEEN+1))
  if [ ! -f "$f" ]; then hm "$(basename "$f") 가 없다 — 그 집을 아직 안 쓰는 것일 수 있다"; continue; fi
  d=$(grep -oE '^[A-Z_][A-Z0-9_]*=' "$f" 2>/dev/null | sort | uniq -d | tr '\n' ' ')
  if [ -z "${d:-}" ]; then ok "$(basename "$f") 중복 키 0"
  else bad "$(basename "$f") 에 중복 키가 있다: $d (🔴 **아래가 이긴다**)"; fi
  a=$(grep -cE '^[A-Z_][A-Z0-9_]*=auto$' "$f" 2>/dev/null || true)
  if [ "${a:-0}" = "0" ]; then ok "$(basename "$f") 에 auto 가 없다"
  else bad "$(basename "$f") 에 auto 가 ${a}줄 있다 — 🔴 컨테이너 안에서 auto 는 172.x 가 된다"; fi
done
say "본 설정 파일 ${ENV_SEEN}개 (없는 것은 ⚠️ 로만 셉니다)"

# 1-ㅁ. 🔴🔴 incoming 폴더 — **이번 판은 여기서 묶음을 가져간다**
say ""
say "── 1-ㅁ. 🔴🔴 incoming 폴더 — **이번 판은 여기서 묶음을 가져갑니다**"
say "🔴 **묶음은 A/S 전용이고 이번 판이 바로 그 집입니다** — 그 집만 도구가 drizzle/ 을"
say "   안 담고 볼륨이 정본이라, 새 .sql 이 **묶음으로만** 갑니다."
say "   🔴 **83번과 뜻이 정반대입니다**(거기는 「여기서 아무것도 안 가져간다」였습니다)."
say "🔴🔴 **옛 묶음과 새 묶음을 지문으로 가릅니다 — 이름이 같습니다.**"
say "   🔵 일흔셋째가 2026-11-26 에 보낸 ${AS_VOL_SQL_WAS}장짜리가 ${OLD_MIGTAR_SIZE}바이트 ·"
say "      md5 ${OLD_MIGTAR_MD5} 입니다 — **그것을 풀면 볼륨이 ${AS_VOL_SQL_WAS}장 그대로**입니다."
say "   🔴 그래서 place_migs 가 **풀기 전에 md5 로 먼저 가릅니다**(쉰여섯째·쉰일곱째가"
say "      **두 판 연속** 옛 묶음을 보내 ✗ 를 냈습니다)."
mkdir -p "$INCOMING" 2>/dev/null; chmod 777 "$INCOMING" 2>/dev/null
ls -l "$INCOMING" 2>/dev/null | sed 's/^/        /'
if [ -f "$MIGTAR" ]; then
  isz=$(stat -c %s "$MIGTAR" 2>/dev/null)
  im5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  printf '      묶음 — %s바이트 · md5 %s\n' "${isz:-?}" "${im5:-?}"
  printf '      일흔셋째의 묶음(%s장) — %s바이트 · md5 %s\n' "$AS_VOL_SQL_WAS" "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
  printf '      이번 판의 묶음(%s장) — %s바이트 · md5 %s\n' "$AS_VOL_SQL_WANT" "${MIGTAR_SIZE:-빈 값}" "${MIGTAR_MD5:-빈 값}"
  if [ "${im5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    bad "🔴🔴 incoming 의 묶음이 **일흔셋째의 그것**입니다(${AS_VOL_SQL_WAS}장) — 이번 것을 보내세요"
    say "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/"
    doubt
  elif [ -n "${MIGTAR_MD5:-}" ] && [ "${im5:-x}" = "$MIGTAR_MD5" ]; then
    ok "incoming 의 묶음이 **이번 판의 것이다** (md5 가 맞다)"
  elif [ -z "${MIGTAR_MD5:-}" ]; then
    hm "이 파일의 MIGTAR_MD5 가 **비어 있습니다** — 84-build.sh --go 의 꼬리말 값을 적으세요"
    say "      🔵 3-ㄴ 이 모드에 따라 ? 또는 ✗ 로 셉니다."
  else
    bad "incoming 의 묶음 md5 가 ${im5:-?} 다 — ${MIGTAR_MD5} 를 기대했다"
    say "      🔴 **옮기다 깨졌거나 엉뚱한 판의 묶음**입니다. 다시 보내세요."
    doubt
  fi
else
  hm "incoming 에 묶음이 **없습니다** — 🔴 **이번 판은 그것이 꼭 있어야 합니다**"
  say "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/"
  say "      🔵 --check 에서는 ⚠️ 로만 셉니다 — 3-ㄴ 이 모드에 따라 ✗ 로 막습니다."
fi

# 1-ㅂ. 🔴🔴 **한글이 컨테이너 경계를 글자 그대로 건너가는가**
#   🔴 **70→71→72→73→81→82→83 으로 내려온 절이다**(70-deploy.sh:803-856 이 원본).
#      🔴🔴 **이번 판은 판정에 쓰는 한글이 스물둘이다** — 83번은 셋이었다.
#      🔴🔴 **기능 표식 여섯 중 다섯이 한글**이라 경계가 깨지면 **그 다섯이 한꺼번에**
#         **✗** 가 난다(83번은 반대로 여섯이 ASCII 였다).
#   🔵 길은 「보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다」다.
#   🔵 NAS 는 리눅스라 Git Bash 의 인자 번역 함정은 없다. 🔴 그래도 **로케일**은
#      다를 수 있고 DSM 터미널이 긴 명령을 잘라 먹은 적도 있다 — 그래서 잰다.
say ""
say "── 1-ㅂ. 🔴🔴 **한글이 컨테이너 안까지 글자 그대로 가는가** (표식 **스물둘**이 한글이다)"
say "🔴 이 줄이 ✗ 면 **이미지가 아니라 검사가 깨진 것**입니다 — 아래 한글 표식의"
say "   0 을 결함으로 읽지 마세요."
say "🔴🔴 **이번 판은 기능 표식 여섯 중 다섯이 한글입니다**(83번은 반대였습니다) —"
say "   경계가 깨지면 **그 다섯이 한꺼번에** 0 이 됩니다."
say "   🔵 **대조는 ASCII 쪽이 맡습니다**: OUTGOING_INSPECTION · return-candidates ·"
say "      shareDocRelativePath 가 ≥1 인데 **한글만 0** 이면 그것 자체가 「한글 grep 이"
say "      안 되는 것」이라는 증거입니다. 🔴 **되돌리지 마세요.**"
say "🔵 **표본은 열하나**입니다 — 기능 쪽 다섯을 전부 넣고 뒷걸음 쪽에서 **바이트**"
say "   **길이의 양 끝**을 골랐습니다(13~91바이트)."
KOIMG=""
for t in "$(field "$(row_by_key "$SITES" as)" 4)" "$(field "$(row_by_key "$SITES" as)" 5)"; do
  [ -n "${t:-}" ] || continue
  if [ -z "${KOIMG:-}" ] && "$DOCKER" image inspect "$t" >/dev/null 2>&1; then KOIMG=$t; fi
done
if [ -z "${KOIMG:-}" ]; then
  unk "한글 경계" "잴 이미지가 없다 — 새 판도 옛 판도 NAS 에 없다"
else
  say "재는 데 쓴 이미지: $KOIMG"
  KO_SEEN=0; KO_OK=0
  ko_probe() { # 1 글자
    local hb v got cb
    KO_SEEN=$((KO_SEEN+1))
    hb=$(printf '%s' "$1" | wc -c | tr -d ' ')
    v=$("$DOCKER" run --rm -e DSSKO="$1" --entrypoint sh "$KOIMG" -c \
      'printf "%s|%s\n" "$DSSKO" "$(printf "%s" "$DSSKO" | wc -c | tr -d " ")"' </dev/null 2>/dev/null | tr -d '\r')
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
    ok "한글 ${KO_MARKS_WANT}개가 **컨테이너까지 글자 그대로 간다** (아래 0 을 결함으로 읽어도 된다)"
    say "      🔵 [실측 2026-12-10 · 개발 PC] 보낸 바이트: [출하 검사] 13 · [원본 용량으로] 19 ·"
    say "         [연락서에 저장] 19 · [이 위치에 저장] 20 · [사내 공유폴더(연락서 폴더)에도] 43 ·"
    say "         [담을 것 없음] 17 · [이 장비의 과거 이력] 27 · [도번 / 비고] 15 · [반환 요청] 13 ·"
    say "         [확장자는 원본과 같게 유지됩니다] 45 · [1. 인수 시의 …] 91."
    say "         받은 쪽이 그와 같으면 경계가 멀쩡합니다."
  else
    bad "본 것 ${KO_SEEN} · 그대로인 것 ${KO_OK} 다 — ${KO_MARKS_WANT} 를 기대했다"
    say "      🔴 **아래 한글 표식의 ✗ 는 전부 이 줄의 결과입니다.** 되돌리지 마세요."
  fi
fi

# ══════════════════════════════════════════════════════════════════════
# ── 2. 🔴🔴 DB — **1건이다.** A/S 만 바뀌고 나머지 여섯은 그대로여야 한다
# ══════════════════════════════════════════════════════════════════════
step "2. 🔴🔴 DB — 마이그레이션 **1건** (A/S ${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT} · 나머지 여섯은 그대로)"
say "🔴🔴 **83번과 마찬가지로 TODO/DONE 이 실제로 갈립니다** — 다만 이 판은 거기서"
say "   한 걸음 더 갑니다: 🔴 **운영 자료를 덮어쓰는 UPDATE 가 둘**입니다(8절이 잽니다)."
say "🔵 아래가 **적용 전 → 뒤**입니다:"
say "     · A/S dss_as  **${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT}** (MIGS)"
say "     · enum 값 ${ENUM_VALUE}  **없음(0) → 있음(1)** · 라벨 ${ENUM_LABELS_WAS} → ${ENUM_LABELS_WANT}개"
say "     · repair_labor_settings 의 칸  **9 → 10** (outgoing_inspection_hours)"
say "     · quotes 에 칸 하나 (outgoing_inspection_excluded · DEFAULT false)"
say "     · 🔴 **공수시간 ${ENUM_SEED_ROWS}줄이 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로 덮어써집니다**"
say "     · 🔵 **나머지 여섯 집은 전에도 뒤에도 같은 수**여야 합니다(MIGS_KEEP)."
say "   🔴 **나머지 여섯이 하나라도 달라지면 이 배포와 무관한 다른 사고입니다.**"
say "🔵 **승인함은 DB 가 아예 없는 집**이라 select 를 한 줄도 안 던집니다 —"
say "   던졌으면 전부 ✗ 가 났을 것입니다."
say "🔴 **빼지 않는 까닭**: 빼면 「운영 DB 가 지금 몇 건인지」를 아무도 안 보게 되고,"
say "   그 수가 어긋나면 **이 배포와 무관한 다른 사고**인데 끝까지 모릅니다."

# 2-ㄱ. 🔴 **움직이는 집 하나** — 전 5 → 후 7 (단계가 실제로 갈린다)
say ""
say "── 2-ㄱ. 🔴 **움직이는 집의 마이그레이션 수** — 전 ${AS_DB_MIGS_WAS} · 후 ${AS_DB_MIGS_WANT}"
DB_DONE=0; DB_TODO=0; DB_ODD=0; DBM_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 2); DB=$(field "$r" 3); BEF=$(field "$r" 4); AFT=$(field "$r" 5)
  WHERE=$(field "$r" 7); NAME=$(field "$r" 8)
  DBM_SEEN=$((DBM_SEEN+1))
  v=$(mig_count "$BOX" "$DB")
  printf '      %-10s %-14s %-16s 지금 %-5s (전 %s → 후 %s · 도는 자리 %s)\n' \
    "$NAME" "$BOX" "$DB" "${v:-못 읽음}" "$BEF" "$AFT" "$WHERE"
  if [ -z "${v:-}" ]; then
    unk "$NAME 마이그레이션 수" "$BOX 가 도는지, 그 DB 가 있는지 보세요"
  elif [ "$v" = "$AFT" ]; then DB_DONE=$((DB_DONE+1)); ok "$NAME 가 이미 $AFT 다 (적용이 끝났다)"
  elif [ "$v" = "$BEF" ]; then DB_TODO=$((DB_TODO+1)); ok "$NAME 가 $BEF 다 (아직 안 올렸다 — 대기 $((AFT - BEF))건)"
  else
    DB_ODD=$((DB_ODD+1))
    bad "$NAME 가 ${v} 다 — $BEF 도 $AFT 도 아니다. **멈추고 알릴 것**"
    say "      🔴 **이 배포본은 ${BEF} 에서 ${AFT} 로 가는 것만 압니다.** 다른 수가 나왔다면"
    say "         누가 다른 길로 올렸다는 뜻입니다."
    doubt
  fi
done <<ENDMIG1
$(rows_of "$MIGS")
ENDMIG1
[ "$DBM_SEEN" = "$MIGS_WANT" ] && ok "움직이는 집 ${MIGS_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "움직이는 집을 ${DBM_SEEN}곳만 봤다 — ${MIGS_WANT}곳을 기대했다. MIGS 표가 깨졌다"
if [ "$DB_DONE" = "$MIGS_WANT" ]; then DBPHASE=DONE
elif [ "$DB_TODO" = "$MIGS_WANT" ]; then DBPHASE=TODO
else DBPHASE=ODD; fi
printf '\n  🔴 **DB 단계: %s** (끝난 집 %s · 안 올린 집 %s · 그 밖 %s)\n' "$DBPHASE" "$DB_DONE" "$DB_TODO" "$DB_ODD"
case "$DBPHASE" in
  TODO) say "🔵 **아직 안 올렸습니다** — --migrate 가 ${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT} 로 올립니다."
        say "   🔴🔴 그 전에 **묶음을 볼륨에 풀어야** 합니다 — 새 .sql 한 장이 그 안에 있습니다."
        say "      🔵 --migrate 가 place_migs 로 그 일을 먼저 합니다."
        say "   🔴 **8절의 숫자를 먼저 보세요** — 공수시간과 옛 견적서가 그만큼 바뀝니다." ;;
  DONE) say "🔵 **이미 올렸습니다** — 아래의 「enum 값 ${ENUM_VALUE} 가 있다」·「칸 둘이 있다」가"
        say "   **맞는 값**입니다. 다음은 --go 입니다." ;;
  *)    hm "단계를 못 가렸습니다 — 아래는 **값만 찍고 판정하지 않습니다.**" ;;
esac

# 2-ㄱ-2. 🔴 **안 바뀌어야 하는 집 여섯**
say ""
say "── 2-ㄱ-2. 🔴 마이그레이션 수 — **이 여섯 집은 전과 같아야 한다**"
say "🔴🔴 **A/S 는 여기 없습니다** — MIGS 표가 들고 있습니다(전 ≠ 후)."
say "   🔴 **두 표에 같은 집을 두면 한쪽이 반드시 ✗** 가 됩니다."
say "🔴🔴 **휴가가 7 입니다 — 5 가 아닙니다.** 83번이 2026-12-09 에 0005·0006 을 올렸습니다."
say "   🔴 5 를 적으면 **멀쩡한 운영이 ✗** 가 납니다."
say "🔵 **승인함은 DB 가 아예 없는 집**이라 이 표에도 없습니다."
say "🔵 **PO 도 없습니다** — 그 집은 dss_as 를 함께 씁니다(MIGS 가 그 수를 듭니다)."
MIGK_SEEN=0; MIGK_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 2); DB=$(field "$r" 3); WANT=$(field "$r" 4); NAME=$(field "$r" 5)
  MIGK_SEEN=$((MIGK_SEEN+1))
  v=$(mig_count "$BOX" "$DB")
  printf '      %-14s %-14s %-16s 지금 %-5s (기대 %s)\n' "$NAME" "$BOX" "$DB" "${v:-못 읽음}" "$WANT"
  if [ -z "${v:-}" ]; then
    unk "$NAME 마이그레이션 수" "$BOX 가 도는지, 그 DB 가 있는지 보세요"
  elif [ "$v" = "$WANT" ]; then MIGK_OK=$((MIGK_OK+1)); ok "$NAME 가 $WANT 그대로다"
  else
    bad "$NAME 가 ${v} 다 — $WANT 를 기대했다. 🔴 **이 배포와 무관한 다른 사고다**"
    say "      🔴 이 배포본은 **A/S 말고는 어느 집에도 .sql 을 안 올립니다.** 수가"
    say "         달라졌다면 누가 다른 길로 올렸다는 뜻입니다. **멈추고 사람이 보세요.**"
    doubt
  fi
done <<ENDMIGK
$(rows_of "$MIGS_KEEP")
ENDMIGK
say "본 집 ${MIGK_SEEN} · 같은 집 ${MIGK_OK} (기대 $MIGS_KEEP_WANT · $MIGS_KEEP_WANT)"
if [ "$MIGK_SEEN" = "$MIGS_KEEP_WANT" ] && [ "$MIGK_OK" = "$MIGS_KEEP_WANT" ]; then
  ok "안 바뀌는 여섯 집의 마이그레이션 수가 **전부 그대로다** (표본이 비지 않았다)"
  DBKEEP=KEEP
else
  bad "본 집 ${MIGK_SEEN} · 같은 집 ${MIGK_OK} 다 — ${MIGS_KEEP_WANT} 을 기대했다"
  DBKEEP=ODD
fi
printf '\n  🔴 **안 바뀌는 집: %s** (KEEP = 그 집들이 다 전과 같다)\n' "$DBKEEP"

# 2-ㄱ-3. 🔴🔴 **이번 판이 만드는 칸 둘** — 단계로 갈린다
say ""
say "── 2-ㄱ-3. 🔴🔴 **이번 판이 만드는 칸 둘** (적용 전 0 · 뒤 2)"
say "🔴 **「있는가」만 보지 않습니다** — 자료형과 NULL 허용까지 봅니다. 같은 이름으로"
say "   다른 꼴을 만든 것은 「있는가」로 안 갈립니다(2026-11-07 에 배운 것)."
say "🔴🔴 **둘의 NULL 허용이 다릅니다** — 섞어 적으면 「있는가」로는 안 갈립니다:"
say "   · repair_labor_settings.outgoing_inspection_hours — integer · **YES**(정하지 않음)"
say "   · quotes.outgoing_inspection_excluded — boolean · **NO**(DEFAULT false NOT NULL)"
say "   🔵 뒤엣것은 기본값이 있어 **기존 줄이 전부 false 로 채워집니다** — 그 자체는"
say "      자료를 안 바꿉니다. 🔴 **자료를 바꾸는 것은 그 뒤의 UPDATE 둘**입니다(8절)."
NC_SEEN=0; NC_HAVE=0; NC_SHAPE=0
while IFS='|' read -r BOX DB T C TY NU MSG; do
  [ -n "${BOX:-}" ] || continue
  NC_SEEN=$((NC_SEEN+1))
  n=$(has_column "$BOX" "$DB" "$T" "$C")
  ty=""; nu=""
  if [ "${n:-0}" = "1" ]; then
    ty=$(col_type "$BOX" "$DB" "$T" "$C")
    nu=$(col_null "$BOX" "$DB" "$T" "$C")
  fi
  printf '      %-30s.%-26s 있나 %-3s · 자료형 %-26s (기대 %s) · NULL %s (기대 %s)\n' \
    "$T" "$C" "${n:-?}" "${ty:-–}" "$TY" "${nu:-–}" "$NU"
  printf '        %s\n' "$MSG"
  if [ "${n:-0}" = "1" ]; then
    NC_HAVE=$((NC_HAVE+1))
    # 🔵 col_type 은 공백을 걷어낸 값으로 돌아온다(pgq 가 tr -d ' ' 를 한다) —
    #    기대값도 같은 꼴로 맞댄다.
    TYC=$(printf '%s' "$TY" | tr -d ' ')
    if [ "${ty:-x}" = "$TYC" ] && [ "${nu:-x}" = "$NU" ]; then NC_SHAPE=$((NC_SHAPE+1)); fi
  fi
done <<ENDNC
$(rows_of "$NEWCOLS")
ENDNC
say "본 칸 ${NC_SEEN} · 있는 칸 ${NC_HAVE} · 꼴까지 맞는 칸 ${NC_SHAPE} (표의 수 $NEWCOLS_WANT)"
if [ "$NC_SEEN" != "$NEWCOLS_WANT" ]; then
  bad "칸을 ${NC_SEEN}개만 봤다 — ${NEWCOLS_WANT}개를 기대했다. NEWCOLS 표가 깨졌다"
else
  case "$DBPHASE" in
    TODO)
      if [ "$NC_HAVE" = "0" ]; then ok "그 칸 둘이 **아직 없다** (적용 전이라 맞다)"
      else
        bad "적용 전인데 칸이 ${NC_HAVE}개 있다 — 0 을 기대했다"
        say "      🔴 누가 손으로 만들었거나 단계 판정이 어긋났습니다. 사람이 보세요."
        doubt
      fi ;;
    DONE)
      if [ "$NC_HAVE" = "$NEWCOLS_WANT" ] && [ "$NC_SHAPE" = "$NEWCOLS_WANT" ]; then
        ok "그 칸 둘이 **적어 둔 꼴 그대로 있다** (0136 이 적은 그대로다)"
      elif [ "$NC_HAVE" != "$NEWCOLS_WANT" ]; then
        bad "칸이 ${NC_HAVE}/${NEWCOLS_WANT} 개다 — 🔴 **적용이 반쪽만 됐습니다.** 멈추고 알릴 것"
        doubt
      else
        bad "칸은 둘 다 있는데 꼴이 맞는 것이 ${NC_SHAPE}개다 — **같은 이름의 다른 칸**이 섞였다"
        say "      🔴 누가 손으로 만들었을 수 있습니다."
        doubt
      fi ;;
    *) say "(단계를 못 가려 판정하지 않습니다 — 값만 찍습니다)" ;;
  esac
fi
# 🔴🔴 **「없다」만 재면 엉뚱한 표를 봐도 통과한다** — 같은 표의 **원래 칸 둘**을
#    **늘 있어야** 하는 쪽으로 함께 센다. 🔵 그리고 **칸 수**도 센다(20 → 22).
say ""
say "   🔴 **반대쪽도 같은 자리에서 셉니다** — 전부터 있던 칸 둘은 **늘 있어야** 합니다."
KC_SEEN=0; KC_HAVE=0; KC_SHAPE=0
while IFS='|' read -r BOX DB T C TY NU MSG; do
  [ -n "${BOX:-}" ] || continue
  KC_SEEN=$((KC_SEEN+1))
  n=$(has_column "$BOX" "$DB" "$T" "$C")
  ty=""; nu=""
  if [ "${n:-0}" = "1" ]; then
    ty=$(col_type "$BOX" "$DB" "$T" "$C"); nu=$(col_null "$BOX" "$DB" "$T" "$C")
    KC_HAVE=$((KC_HAVE+1))
    TYC=$(printf '%s' "$TY" | tr -d ' ')
    [ "${ty:-x}" = "$TYC" ] && [ "${nu:-x}" = "$NU" ] && KC_SHAPE=$((KC_SHAPE+1))
  fi
  printf '      %-30s.%-26s 있나 %-3s · 자료형 %-20s (기대 %s) · NULL %s (기대 %s) — %s\n' \
    "$T" "$C" "${n:-?}" "${ty:-–}" "$TY" "${nu:-–}" "$NU" "$MSG"
done <<ENDKC
$(rows_of "$KEEPCOLS")
ENDKC
say "   본 칸 ${KC_SEEN} · 있는 칸 ${KC_HAVE} · 꼴까지 맞는 칸 ${KC_SHAPE} (기대 $KEEPCOLS_WANT)"
if [ "$KC_SEEN" = "$KEEPCOLS_WANT" ] && [ "$KC_HAVE" = "$KEEPCOLS_WANT" ] && [ "$KC_SHAPE" = "$KEEPCOLS_WANT" ]; then
  ok "전부터 있던 칸 둘이 **그대로 있다** (보고 있는 표가 맞고 되감기지 않았다)"
else
  bad "본 것 ${KC_SEEN} · 있는 것 ${KC_HAVE} · 꼴 ${KC_SHAPE} 다 — ${KEEPCOLS_WANT} 을 기대했다"
  say "      🔴 **이것이 ✗ 면 위의 「칸이 없다」도 못 믿습니다** — 엉뚱한 표를 보고 있을 수 있습니다."
  doubt
fi
# 🔴 **칸 수도 센다** — 적용 전 9 · 뒤 10. 「있는가」만 재면 모양을 못 가른다.
#    🔵 83번은 web_leave_requests 의 20 → 22 였다 — 집도 표도 수도 다 다르다.
ncol=$(pgn dss-pg-app dss_as "select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'repair_labor_settings'")
printf '      repair_labor_settings 의 칸 수: %s (적용 전 9 · 뒤 10)\n' "${ncol:-?}"
case "$DBPHASE" in
  TODO) [ "${ncol:-x}" = "9" ] && ok "칸이 9개다 (적용 전이라 맞다)" \
          || hm "칸이 ${ncol:-?}개입니다 — 적용 전이면 9 를 기대했습니다. 사람이 보세요" ;;
  DONE) [ "${ncol:-x}" = "10" ] && ok "칸이 10개다 (0136 이 하나를 더한 그대로다)" \
          || { bad "칸이 ${ncol:-?}개다 — 10 을 기대했다"; doubt; } ;;
  *)    say "(단계를 못 가려 판정하지 않습니다)" ;;
esac
# 🔴 **잣대가 살아 있는가** — 없는 칸을 물어 0 이 나오는지 본다.
NCP=$(has_column dss-pg-app dss_as repair_labor_settings "__dss_probe_no_such_column__")
printf '      없는 칸을 물었을 때: %s (기대 0)\n' "${NCP:-?}"
[ "${NCP:-x}" = "0" ] && ok "칸을 묻는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
  || bad "없는 칸을 물었는데 ${NCP:-?} 가 나왔다 — **「무조건 있다」인 검사다.** 위 값도 못 믿는다"

# 2-ㄱ-4. 🔴🔴 **이번 판이 만드는 enum 값** — 단계로 갈린다
say ""
say "── 2-ㄱ-4. 🔴🔴 **enum 값 ${ENUM_VALUE} 가 생기는가** — 적용 전 0 · 뒤 1"
say "🔴🔴 **83번에서는 이 절이 「표(pg_class)」를 보았습니다** — 그 판의 과녁이 표였기"
say "   때문입니다. 🔴 **이 판의 과녁은 진짜 enum 값**이라 **pg_enum 으로 되돌렸습니다**"
say "   (81·82번이 쓰던 꼴입니다). 🔴 그대로 두면 **없는 표를 영영 0 으로 재고 통과합니다.**"
say "🔵 **같은 줄에서 반대쪽도 셉니다** — ${ENUM_BEFORE} 는 **늘 1**(그 값이 사라지면 다른 사고입니다)."
say "🔴 **라벨 수도 셉니다**(적용 전 ${ENUM_LABELS_WAS} · 뒤 ${ENUM_LABELS_WANT}) — 「있는가」만 재면 **같은 이름으로"
say "   다시 만든 enum** 을 못 가릅니다(2026-11-28 에 배운 것)."
say "🔴🔴 **공수시간 줄도 셉니다**(${ENUM_SEED_ROWS}줄) — 0136 은 칸을 만들고 **그 값을 함께 덮어씁니다.**"
say "   🔴 칸만 생기고 값이 안 바뀌면 **인수·출하가 갈라지지 않은 채로 금액만 틀립니다** —"
say "   「칸이 있는가」만 재면 그 판을 못 가릅니다."
say "   🔵 83번은 이 자리에서 **0005 의 규정 열 줄**을 셌습니다 — 하는 일은 같고 과녁이 다릅니다."
eh=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_HAS_SQL")
eb=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_BEFORE_SQL")
printf '      [%s] 가 있나: %s · [%s] 가 있나: %s (기대 1)\n' \
  "$ENUM_VALUE" "${eh:-?}" "$ENUM_BEFORE" "${eb:-?}"
if [ -z "${eh:-}" ] || [ -z "${eb:-}" ]; then
  unk "enum 값이 있는가" "못 쟀다 — $ENUM_BOX 가 도는지, $ENUM_DB 가 있는지 보세요"
else
  if [ "${eb}" != "1" ]; then
    bad "[$ENUM_BEFORE] 가 ${eb} 다 — 1 을 기대했다. 🔴 **엉뚱한 DB 를 보고 있다**"
    doubt
  else
    ok "[$ENUM_BEFORE] 가 그대로 있다 (보고 있는 DB 가 맞다)"
  fi
  case "$DBPHASE" in
    TODO)
      if [ "${eh}" = "0" ]; then
        ok "[$ENUM_VALUE] 가 **아직 없다** (적용 전이라 맞다 — 0136 이 만든다)"
      else
        bad "적용 전인데 [$ENUM_VALUE] 가 ${eh} 다 — 0 을 기대했다"
        say "      🔴 누가 손으로 만들었거나 단계 판정이 어긋났습니다. 사람이 보세요."
        doubt
      fi ;;
    DONE)
      ec=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_COUNT_SQL")
      eo=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_ORDER_SQL")
      es=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_SQL")
      ea=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_ALIVE_SQL")
      printf '      라벨 수 %s (기대 %s) · check 제약 %s (기대 1) · 공수시간 줄 %s (기대 %s) · 🔴 못 박힌 줄 %s (기대 %s)\n' \
        "${ec:-?}" "$ENUM_LABELS_WANT" "${eo:-?}" "${es:-?}" "$ENUM_SEED_ROWS" "${ea:-?}" "$ENUM_SEED_ROWS"
      if [ "${eh}" = "1" ] && [ "${ec:-x}" = "$ENUM_LABELS_WANT" ]; then
        ok "[$ENUM_VALUE] 가 **생겼고** 라벨이 ${ENUM_LABELS_WANT}개다 (0136 이 만든 그대로다)"
      else
        bad "[$ENUM_VALUE] 가 ${eh} 이고 라벨이 ${ec:-?}개다 — 1 · $ENUM_LABELS_WANT 을 기대했다"
        say "      🔴 **같은 이름으로 다시 만든 enum** 일 수 있습니다 — 라벨 수가 갈라 줍니다."
        doubt
      fi
      if [ "${eo:-x}" = "1" ]; then
        ok "check 제약(repair_labor_settings_outgoing_inspection_hours_positive)이 서 있다 (0시간짜리가 안 들어간다)"
      else
        bad "check 제약이 ${eo:-?} 다 — 1 을 기대했다. 🔴 **울타리 없이 칸만 생겼습니다**"
        doubt
      fi
      # 🔴🔴 **칸만 생기고 값이 안 바뀐 판을 가른다** — 「칸이 있는가」로는 안 갈린다.
      if [ "${es:-x}" = "$ENUM_SEED_ROWS" ] && [ "${ea:-x}" = "$ENUM_SEED_ROWS" ]; then
        ok "공수시간 **${ENUM_SEED_ROWS}줄이 전부 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로 못 박혔다** (UPDATE ① 이 돌았다)"
      elif [ "${es:-x}" != "$ENUM_SEED_ROWS" ]; then
        bad "공수시간 줄이 ${es:-?}줄이다 — ${ENUM_SEED_ROWS}줄을 기대했다 (장비 종류가 셋이다)"
        doubt
      else
        hm "못 박힌 줄이 ${ea:-?}/${ENUM_SEED_ROWS} 입니다 — 🔵 **관리자가 설정 화면에서 고쳤으면 정상**입니다"
        say "      🔴 다만 --migrate 직후라면 **UPDATE ① 이 안 돈 것**입니다. 8절의 수와 맞대세요."
      fi ;;
    *) say "(단계를 못 가려 판정하지 않습니다 — 값만 찍습니다)" ;;
  esac
fi
# 🔴 **잣대가 살아 있는가** — 없는 라벨을 물어 0 이 나오는지 본다.
n=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_PROBE_SQL")
printf '      없는 라벨을 물었을 때: %s (기대 0)\n' "${n:-?}"
[ "${n:-x}" = "0" ] && ok "enum 을 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
  || bad "없는 라벨을 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

# 2-ㄴ. 🔴 지난 판들이 만든 표 넷 — **뒷걸음 방지**
say ""
say "── 2-ㄴ. 🔴 **지난 판들이 만든 표 넷이 아직 있는가** (뒷걸음 방지)"
say "🔵 **이 배포가 고치는 바로 그 DB** 안에서 봅니다 — db:migrate 가 엉뚱한 것을"
say "   건드리지 않았는지 재는 자리입니다."
KT_SEEN=0; KT_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 1); DB=$(field "$r" 2); T=$(field "$r" 3); NAME=$(field "$r" 4)
  KT_SEEN=$((KT_SEEN+1))
  n=$(has_table "$BOX" "$DB" "$T")
  rows=""
  [ "${n:-0}" = "1" ] && rows=$(table_rows "$BOX" "$DB" "$T")
  printf '      %-34s %-34s 있나 %-3s 줄 %s\n' "$NAME" "$T" "${n:-?}" "${rows:-–}"
  if [ -z "${n:-}" ]; then unk "$NAME 의 $T" "$BOX 가 도는지 보세요"
  elif [ "$n" = "1" ]; then KT_OK=$((KT_OK+1)); ok "$T 가 **그대로 있다** (${rows:-?}줄)"
  else bad "$T 가 **없다** — 🔴 지난 판들이 올린 표가 사라졌다. 멈추고 알릴 것"; fi
done <<ENDKT
$(rows_of "$KEEP_TABLES")
ENDKT
say "본 표 ${KT_SEEN} · 있는 표 ${KT_OK} (기대 $KEEP_TABLES_WANT · $KEEP_TABLES_WANT)"
[ "$KT_SEEN" = "$KEEP_TABLES_WANT" ] && [ "$KT_OK" = "$KEEP_TABLES_WANT" ] \
  && ok "지난 판들의 표 넷이 다 있다 (뒷걸음친 DB 가 아니다)" \
  || bad "본 표 ${KT_SEEN} · 있는 표 ${KT_OK} 다 — ${KEEP_TABLES_WANT} 을 기대했다"
say "🔵 **줄 수가 0 이어도 정상입니다** — 아직 아무도 안 쓴 표일 수 있습니다."
say "   🔴 **다만 repair_labor_settings 는 3줄이어야** 합니다(장비 종류가 셋입니다) —"
say "      2-ㄱ-4 가 그것을 값으로 셉니다."
# 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
n=$(has_table dss-pg-app dss_as "__dss_probe_no_such_table__")
printf '      없는 표를 물었을 때: %s (기대 0)\n' "${n:-?}"
[ "${n:-x}" = "0" ] && ok "표를 묻는 잣대가 **살아 있다**" \
  || bad "없는 표를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다**"

# 2-ㄷ. 🔴🔴 A/S 마이그레이션은 **볼륨**에서 돈다 (휴가와 정반대)
#   🔴🔴 **83번의 2-ㄷ 은 「도구 이미지 안이 몇 장인가」였다** — 그 집은 이미지가
#      정본이었다. 🔴 **A/S 는 볼륨이 정본**이라 그 자리를 **82·81-deploy.sh 의**
#      **볼륨 절**로 바꿔 썼다.
#   🔴 **이 판은 수가 단계로 갈린다**(136 → 137) — 82·81번은 어느 쪽이든 136 이었다.
#   🔵 **도구 이미지 안이 0장인 것도 같은 자리에서 함께 센다** — 한쪽만 재면
#      「볼륨은 맞는데 이미지에도 들어 있는」 꼴을 못 가른다.
say ""
say "── 2-ㄷ. 🔴🔴 **A/S 마이그레이션은 볼륨에서 돈다** (휴가와 **정반대**)"
say "🔴 **A/S 도구 이미지의 $IMG_MIGDIR 은 비어 있습니다**(${AS_IMG_SQL_WANT}장) — 운영에서 그 자리에"
say "   **$MIGDIR 볼륨**이 붙습니다. 그래서 기대값이 **볼륨 ${AS_VOL_SQL_WAS} → ${AS_VOL_SQL_WANT}장**입니다."
say "   🔴 **83번 판을 베껴 「이미지 안 N장」을 기대하지 마세요** — A/S 는 0장이 맞습니다."
say "🔴🔴 **「없는가」만 재면 번호가 빗나가도 통과합니다** — ${AS_VOL_LAST} 이 있는지와"
say "   ${AS_VOL_NEXT} 이 없는지를 **같은 줄에서** 함께 셉니다."
# 🔴🔴 **같은 사실이 두 자리에 적혀 있다 — 먼저 그 둘이 맞는지 본다.**
#    AS_DB_MIGS_WAS·WANT 는 **스칼라**이고, MIGS 표의 **넷째(전)·다섯째(후)** 칸이
#    같은 사실을 들고 있다. 🔴 어긋나면 2-ㄱ 과 6-ㅂ 이 **서로 다른 수를 기대**하게
#    되고, 그것이 2026-12-08 에 난 결함(6682cd5)의 모양이다.
#    🔵 **아홉째 칸(도구 이미지 안)도 함께 맞댄다** — A/S 는 0 이어야 한다.
MROW=$(row_by_key "$MIGS" as)
MBEF=$(field "$MROW" 4); MAFT=$(field "$MROW" 5); MIMG=$(field "$MROW" 9)
printf '      표와 스칼라 대조 — MIGS 넷째 %s(스칼라 %s) · 다섯째 %s(스칼라 %s) · 아홉째 %s(스칼라 %s)\n' \
  "${MBEF:-?}" "$AS_DB_MIGS_WAS" "${MAFT:-?}" "$AS_DB_MIGS_WANT" "${MIMG:-?}" "$AS_IMG_SQL_WANT"
if [ "${MBEF:-x}" = "$AS_DB_MIGS_WAS" ] && [ "${MAFT:-x}" = "$AS_DB_MIGS_WANT" ] \
   && [ "${MIMG:-x}" = "$AS_IMG_SQL_WANT" ]; then
  ok "MIGS 표와 스칼라가 **같은 수를 말한다** (아래 기대값을 믿을 수 있다)"
else
  bad "MIGS 표(${MBEF:-?} · ${MAFT:-?} · ${MIMG:-?})와 스칼라(${AS_DB_MIGS_WAS} · ${AS_DB_MIGS_WANT} · ${AS_IMG_SQL_WANT})가 어긋난다 — **두 절이 다른 수를 기대하게 된다**"
  doubt
fi
# ── 🔴🔴 **볼륨** — 이것이 이 판의 과녁이다
VOLPHASE=ODD
if [ -d "$MIGDIR" ]; then
  vs=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
  vj=$(grep -o '"idx"' "$MIGDIR/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
  vlt=$(ls -1 "$MIGDIR/${AS_VOL_LAST}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  vnx=$(ls -1 "$MIGDIR/${AS_VOL_NEXT}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
  printf '      볼륨 %s — .sql %s장 · idx %s개 · %s %s개 · %s %s개(기대 0)\n' \
    "$MIGDIR" "${vs:-?}" "${vj:-?}" "$AS_VOL_LAST" "${vlt:-?}" "$AS_VOL_NEXT" "${vnx:-?}"
  if [ "${vs:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${vj:-x}" = "$AS_VOL_SQL_WANT" ]; then
    VOLPHASE=DONE
    ok "볼륨이 **${AS_VOL_SQL_WANT}장**이고 목록도 ${AS_VOL_SQL_WANT}개다 (**묶음이 풀렸다**)"
    [ "${vlt:-0}" = "1" ] && ok "마지막이 $AS_VOL_LAST 이다 (이번 판이 올릴 장이 들어 있다)" \
      || { bad "볼륨에 $AS_VOL_LAST 이 ${vlt:-?}개다 — 1 을 기대했다. 🔴 **번호 잣대가 빗나가 있다**"; doubt; }
  elif [ "${vs:-x}" = "$AS_VOL_SQL_WAS" ] && [ "${vj:-x}" = "$AS_VOL_SQL_WAS" ]; then
    VOLPHASE=TODO
    ok "볼륨이 **${AS_VOL_SQL_WAS}장**이다 (**옛 볼륨**이다 — --migrate 전이면 맞다)"
  else
    bad "볼륨이 .sql ${vs:-?} · idx ${vj:-?} 다 — ${AS_VOL_SQL_WAS} 나 ${AS_VOL_SQL_WANT} 을 기대했다"
    say "      🔴 **.sql 과 idx 가 다르면** 목록에 없는 파일이 있다는 뜻이고,"
    say "         drizzle 이 그것을 **아예 모릅니다**(적용이 0건으로 조용히 끝납니다)."
    say "      🔴 **옛 판의 묶음을 풀었을 수 있습니다**(128·129·131·132·134·136장짜리)."
    doubt
  fi
  [ "${vnx:-1}" = "0" ] && ok "볼륨에 $AS_VOL_NEXT 이 없다 (이 배포본은 $AS_VOL_LAST 까지를 전제로 쓰였다)" \
    || { bad "볼륨에 $AS_VOL_NEXT 이 **있다** — 멈추고 알릴 것"; doubt; }
  # 🔴🔴 **이번 판이 올리는 장이 짝으로 있는가** — 수가 맞아도 엉뚱한 장일 수 있다.
  if [ "$VOLPHASE" = "DONE" ]; then
    NS=0; NSEEN=0
    for t in $AS_VOL_NEW; do
      NSEEN=$((NSEEN+1))
      a=$(ls -1 "$MIGDIR/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
      b=$(ls -1 "$MIGDIR/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
      printf '      볼륨의 %-6s .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-0}" "${b:-0}"
      [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && NS=$((NS+1))
    done
    say "      본 장 ${NSEEN} · 짝으로 있는 장 ${NS} (기대 $AS_VOL_NEW_WANT · $AS_VOL_NEW_WANT)"
    [ "$NSEEN" = "$AS_VOL_NEW_WANT" ] && [ "$NS" = "$AS_VOL_NEW_WANT" ] \
      && ok "**이번 판이 올릴 ${AS_VOL_NEW_WANT}장이 볼륨에 짝으로 있다**" \
      || { bad "본 장 ${NSEEN} · 짝으로 있는 장 ${NS} 다 — ${AS_VOL_NEW_WANT} 을 기대했다"; doubt; }
  fi
else
  unk "A/S 마이그레이션 볼륨" "$MIGDIR 가 없다 — 폴더가 안 붙었다"
fi
# ── 🔵 **도구 이미지 안은 0장이어야 한다** — 반대쪽을 같은 자리에서 센다
AST=$(svc_image tools-as)
if [ -n "${AST:-}" ] && "$DOCKER" image inspect "$AST" >/dev/null 2>&1; then
  n=$(dock "$AST" -c "ls $IMG_MIGDIR/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
  printf '      A/S 도구 이미지(%s) 안 %s — .sql %s장 (🔴 **기대 %s**)\n' \
    "$AST" "$IMG_MIGDIR" "${n:-?}" "$AS_IMG_SQL_WANT"
  if [ "${n:-x}" = "$AS_IMG_SQL_WANT" ]; then
    ok "도구 이미지 안이 **${AS_IMG_SQL_WANT}장**이다 (🔵 볼륨이 정본인 것이 맞다)"
    say "      🔴 **여기가 0 이 아니면** 볼륨과 이미지 중 어느 것이 도는지 못 가립니다."
  else
    bad "도구 이미지 안에 .sql 이 ${n:-?}장 들었다 — ${AS_IMG_SQL_WANT} 을 기대했다"
    say "      🔴 Dockerfile 이 drizzle/ 을 담기 시작했다는 뜻입니다 — 멈추고 사람이 보세요."
    doubt
  fi
else
  unk "A/S 도구 이미지 안" "${AST:-태그를 못 읽음} 가 NAS 에 없다 (--preload 전이면 정상)"
fi
# 🔴 **DB 와 볼륨이 같은 단계인가** — 둘이 어긋나면 사람이 손으로 만진 것이다.
printf '      단계 맞대기 — DB %s · 볼륨 %s\n' "$DBPHASE" "$VOLPHASE"
if [ "$DBPHASE" = "$VOLPHASE" ]; then
  ok "DB 와 볼륨의 단계가 같다 ($DBPHASE)"
elif [ "$DBPHASE" = "TODO" ] && [ "$VOLPHASE" = "DONE" ]; then
  ok "🔵 **볼륨은 새 판(${AS_VOL_SQL_WANT}장)인데 DB 는 아직 ${AS_DB_MIGS_WAS} 입니다** — --migrate 가 묶음을 풀고"
  say "      db:migrate 를 돌리기 **직전**이면 맞는 꼴입니다(그 사이에 멈춘 것)."
  say "      🔴 **그대로 두지 말고 --migrate 를 끝까지 돌리세요.**"
else
  bad "DB 는 $DBPHASE 인데 볼륨은 $VOLPHASE 다 — 🔴 **DB 가 앞서 있다.** 멈추고 사람이 보세요"
  say "      🔴 볼륨에 없는 .sql 이 DB 에 적용돼 있다는 뜻입니다 — 누가 다른 길로 올렸습니다."
  doubt
fi
# ══════════════════════════════════════════════════════════════════════
# ── 3. 들여올 tar **둘** (🔵 묶음은 안 보낸다) ─────────────────
# ══════════════════════════════════════════════════════════════════════
step "3. 들여올 tar 둘 **+ 묶음 하나** — **옮기다 깨졌는가** (🔴 이 판은 묶음이 있다)"
say "🔴 지문은 **굽는 쪽에서 잰 값**입니다. NAS 에서 재서 채우면 자기가 잰 값으로"
say "   자기를 재는 꼴이 되어 **영영 통과합니다.**"

# ── 🔴🔴 3-ㄱ-0. **태그를 바꾸는 네 자리가 서로 맞는가** (이 절이 이번에 생겼다)
#   🔴🔴 [실측] **78번과 80번이 두 판 연속** tar2tag 를 빠뜨려 --preload 가 멈췄다.
#      SITES·TOOLS·TARS 는 다 고치고 **그 함수만 옛 태그로 남아 있었다.**
#      🔴 **경고 주석으로는 안 막힌다**는 것이 두 번 증명됐다 — 그래서 **값으로 잰다.**
#   🔵 재는 법: TARS 의 **모든 tar 이름**을 tar2tag 에 넣어 보고, 그 답이
#      **SITES·TOOLS 의 새 태그 목록에 실제로 있는지**를 센다.
#      🔴 **반대쪽도 같은 줄에서 센다** — SITES·TOOLS 의 tar 이름이 TARS 에 다 있는가.
#      한쪽만 재면 「tar2tag 는 맞는데 TARS 에 줄이 모자란」 꼴을 못 가른다.
say ""
say "── 3-ㄱ-0. 🔴🔴 **태그를 바꾸는 네 자리 대조** (SITES · TOOLS · TARS · tar2tag)"
say "🔴 78·80번이 **두 판 연속** tar2tag 를 빠뜨려 --preload 가 멈췄습니다 —"
say "   경고문으로는 안 막혀서 **값으로** 잽니다."
NEWTAGS=$( { rows_of "$SITES" | while IFS= read -r r; do field "$r" 4; printf '\n'; done
             rows_of "$TOOLS" | while IFS= read -r r; do field "$r" 3; printf '\n'; done; } )
TARNAMES=$( { rows_of "$SITES" | while IFS= read -r r; do field "$r" 6; printf '\n'; done
              rows_of "$TOOLS" | while IFS= read -r r; do field "$r" 5; printf '\n'; done; } )
X_SEEN=0; X_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  T=$(field "$r" 1)
  X_SEEN=$((X_SEEN+1))
  g=$(tar2tag "$T")
  h=$(printf '%s\n' "$NEWTAGS" | grep -cFx -- "${g:-__none__}" || true)
  i2=$(printf '%s\n' "$TARNAMES" | grep -cFx -- "$T" || true)
  printf '      %-30s tar2tag → %-26s SITES·TOOLS 에 있나 %s(기대 1) · 그 tar 이름이 표에 있나 %s(기대 1)\n' \
    "$T" "${g:-**못 뽑음**}" "${h:-?}" "${i2:-?}"
  if [ -n "${g:-}" ] && [ "${h:-0}" = "1" ] && [ "${i2:-0}" = "1" ]; then
    X_OK=$((X_OK+1))
  elif [ -z "${g:-}" ]; then
    bad "🔴🔴 tar2tag 가 [$T] 를 **모른다** — --preload 가 그 자리에서 멈춘다"
    say "      🔴 **그 함수에 줄을 더하세요.** 78·80번이 두 판 연속 여기서 멈췄습니다."
    doubt
  else
    bad "[$T] → [${g:-?}] 가 SITES·TOOLS 와 안 맞는다 (${h:-?} · ${i2:-?})"
    say "      🔴 **네 자리 중 하나가 옛 값입니다.** SITES · TOOLS · TARS · tar2tag 를"
    say "         **함께** 보세요."
    doubt
  fi
done <<ENDX
$(rows_of "$TARS")
ENDX
NT=$(printf '%s\n' "$NEWTAGS" | grep -c . || true)
say "본 tar ${X_SEEN} · 네 자리가 맞는 것 ${X_OK} (기대 $TARS_WANT · $TARS_WANT) · SITES+TOOLS 의 새 태그 ${NT:-?}개 (기대 $((SITES_WANT + TOOLS_WANT)))"
if [ "$X_SEEN" = "$TARS_WANT" ] && [ "$X_OK" = "$TARS_WANT" ] && [ "${NT:-x}" = "$((SITES_WANT + TOOLS_WANT))" ]; then
  ok "**네 자리가 서로 맞는다** (SITES ${SITES_WANT} + TOOLS ${TOOLS_WANT} = TARS ${TARS_WANT} = tar2tag ${TARS_WANT})"
  say "      🔵 이 줄이 ✓ 면 --preload 가 **「태그를 모른다」로 멈추지 않습니다.**"
else
  bad "본 것 ${X_SEEN} · 맞는 것 ${X_OK} · 새 태그 ${NT:-?} 다 — ${TARS_WANT} · ${TARS_WANT} · $((SITES_WANT + TOOLS_WANT)) 를 기대했다"
  doubt
fi

# ── 🔴🔴 3-ㄱ-1. **MARKS_JUDGE 와 APPMARKS 가 서로 맞는가** (이 절이 이번에 생겼다)
#   🔴🔴 [2026-12-07 실측] 이 판을 처음 쓸 때 **as 를 32 로 적어 두었는데 APPMARKS
#      에는 31개**였다. 그대로 두면 --preload 가 「31개만 돌았다 — 32개를 기대했다」로
#      **멀쩡한 이미지에 ✗** 를 낸다. 🔴 **손으로 두 번 적는 수**는 반드시 맞대야 한다.
#   🔵 82-build.sh 는 굽기 전에 같은 대조를 한다 — 🔴 **이 파일에는 없었다.**
#      그 둘의 APPMARKS 는 **집마다 줄 수가 다를 수 있어**(이 파일이 A/S 뒷걸음을
#      하나 더 들고 있다) **build 의 값을 베껴 오면 안 된다.** 여기서 따로 센다.
#   🔵 **곁들이(side)는 안 센다** — preload_inside 가 feature·keep 만 셈에 넣는다.
say ""
say "── 3-ㄱ-1. 🔴 **MARKS_JUDGE 와 APPMARKS 대조** (판정에 쓰는 표식 수)"
MJ_SEEN=0; MJ_SUM=0; MJ_BAD=0
while IFS='|' read -r JK JN; do
  [ -n "${JK:-}" ] || continue
  MJ_SEEN=$((MJ_SEEN+1))
  isnum "${JN:-}" && MJ_SUM=$((MJ_SUM + JN))
  f=$(rows_of "$APPMARKS" | grep -c "^${JK}|feature|" || true)
  k=$(rows_of "$APPMARKS" | grep -c "^${JK}|keep|" || true)
  s=$((f + k))
  printf '      %-14s 표 %s · APPMARKS 실측 %s (기능 %s + 뒷걸음 %s)\n' "$JK" "${JN:-?}" "$s" "$f" "$k"
  if [ "$s" != "${JN:-x}" ]; then
    bad "MARKS_JUDGE 의 [$JK] 가 ${JN:-?} 인데 APPMARKS 에는 ${s}개다 — **--preload 가 가짜 ✗ 를 낸다**"
    MJ_BAD=$((MJ_BAD+1))
  fi
done <<ENDMJ
$(rows_of "$MARKS_JUDGE")
ENDMJ
say "본 집 ${MJ_SEEN} (기대 $MARKS_JUDGE_WANT) · 판정에 쓰는 표식 합 ${MJ_SUM} · 어긋난 집 ${MJ_BAD}"
if [ "$MJ_SEEN" = "$MARKS_JUDGE_WANT" ] && [ "$MJ_BAD" = "0" ]; then
  ok "두 표가 집마다 같다 (${MARKS_JUDGE_WANT}집 · 합 ${MJ_SUM})"
else
  bad "본 집 ${MJ_SEEN} · 어긋난 집 ${MJ_BAD} 다 — ${MARKS_JUDGE_WANT}집 · 0 을 기대했다"
  doubt
fi

say ""
TAR_SEEN=0; TAR_OK=0; TAR_BLANK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  T=$(field "$r" 1); WSZ=$(field "$r" 2); WM5=$(field "$r" 3)
  TAR_SEEN=$((TAR_SEEN+1))
  P="$IMGD/$T"
  if [ ! -f "$P" ]; then
    case "$MODE" in
      --check|--count|--rollback) unk "$T" "아직 $IMGD 에 없다 (--preload 전이면 정상)" ;;
      *) bad "$T 가 $IMGD 에 **없다** — scp 로 보내셨나요"; say "      scp -O $T dss-nas:$IMGD/" ;;
    esac
    continue
  fi
  sz=$(stat -c %s "$P" 2>/dev/null)
  m5=$(md5sum "$P" 2>/dev/null | awk '{print $1}')
  printf '      %-28s %s바이트  md5 %s\n' "$T" "${sz:-?}" "${m5:-?}"
  if [ -z "${WSZ:-}" ] || [ -z "${WM5:-}" ]; then
    TAR_BLANK=$((TAR_BLANK+1))
    case "$MODE" in
      --check|--count|--rollback) unk "$T 의 지문" "TARS 표가 **비어 있다** — 굽고 나서 채우세요" ;;
      *) bad "$T 의 지문이 TARS 표에 **비어 있다** — 굽기 꼬리말의 네 줄을 채우세요" ;;
    esac
    continue
  fi
  if [ "${sz:-x}" = "$WSZ" ] && [ "${m5:-x}" = "$WM5" ]; then
    TAR_OK=$((TAR_OK+1)); ok "$T 크기와 md5 가 구울 때와 같다"
  else
    bad "$T 가 다르다 — 크기 ${sz:-?} (기대 $WSZ) · md5 ${m5:-?} (기대 $WM5)"
    say "      🔴 **옮기다 깨졌거나 옛 판을 보냈습니다.** 다시 보내세요."
  fi
done <<ENDTAR1
$(rows_of "$TARS")
ENDTAR1
[ "$TAR_SEEN" = "$TARS_WANT" ] && ok "tar ${TARS_WANT}개를 다 봤다 (표본이 비지 않았다)" \
  || bad "tar 을 ${TAR_SEEN}개만 봤다 — ${TARS_WANT}개를 기대했다. TARS 표가 깨졌다"
if [ "$TAR_BLANK" != "0" ]; then
  printf '\n  🔴🔴🔴 **TARS 표가 %s줄 비어 있습니다.**\n' "$TAR_BLANK"
  say "   84-build.sh --go 가 꼬리말에 찍어 주는 **두 줄**을 이 파일의 TARS 에 그대로"
  say "   붙여 넣은 **뒤에** scp 하세요. 쉰세째에는 빈 표가 그대로 올라가 --preload 가"
  say "   ✗ 둘로 멈췄습니다."
  say "   🔴🔴 **묶음 값 둘(MIGTAR_SIZE·MIGTAR_MD5)도 함께 채우세요** — 83번에는 그 둘이"
  say "      아예 없었습니다. TARS 만 채우고 빠뜨리면 바로 아래 3-ㄴ 이 ✗ 입니다."
fi

# 3-ㄴ. 🔴🔴 **마이그레이션 묶음** — 83번에서 되살린 절이다
#   🔴 82·81·77·71번에는 여기에 「묶음이 왔는가 · 지문이 맞는가 · 묶음 안이 몇 장인가 ·
#      그 장이 지우는 문장을 담았는가」가 **한 벌**로 있었다.
#      🔵 83번은 그 한 벌을 통째로 뺐다(휴가에는 그 개념이 없다).
#   🔴🔴 **이 판은 그 한 벌을 82-deploy.sh 에서 되살렸다** — MIGDIR·MIGTAR 변수 ·
#      place_migs() · 이 절 · --migrate 의 6-ㄷ. 🔴 **하나만 되살리면 묶음을 풀고도**
#      **볼륨을 한 번도 안 세게** 된다.
#   🔴 **묶음 안을 여는 자리마다 tar | grep -q 를 if 에 바로 안 문다**(함정 ⑦) —
#      전부 **세어서 담는 꼴**로 쓴다.
say ""
say "── 3-ㄴ. 🔴🔴 **마이그레이션 묶음** — A/S 는 이것이 **새 .sql 이 가는 유일한 길**이다"
say "🔴 **83번에는 이 절이 통째로 없었습니다**(휴가는 .sql 이 이미지 안에서 돕니다)."
say "🔴 **묶음을 안 보내면 --migrate 가 0건으로 조용히 끝납니다**(31·39번)."
say "🔵 **옛 묶음과 이름이 같습니다** — 그래서 **지문으로** 가릅니다."
if [ ! -f "$MIGTAR" ]; then
  case "$MODE" in
    --check|--count|--rollback) unk "묶음" "아직 $INCOMING 에 없다 (보내기 전이면 정상)" ;;
    *) bad "묶음이 $INCOMING 에 **없다** — scp 로 보내셨나요"
       say "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/" ;;
  esac
else
  msz=$(stat -c %s "$MIGTAR" 2>/dev/null)
  mm5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  printf '      묶음 — %s바이트 · md5 %s\n' "${msz:-?}" "${mm5:-?}"
  printf '      적어 둔 값 — %s바이트 · md5 %s\n' "${MIGTAR_SIZE:-**비어 있음**}" "${MIGTAR_MD5:-**비어 있음**}"
  printf '      옛 묶음(%s장) — %s바이트 · md5 %s\n' "$AS_VOL_SQL_WAS" "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
  if [ -z "${MIGTAR_SIZE:-}" ] || [ -z "${MIGTAR_MD5:-}" ]; then
    case "$MODE" in
      --check|--count|--rollback) unk "묶음의 지문" "MIGTAR_SIZE·MIGTAR_MD5 가 **비어 있다** — 굽고 나서 채우세요" ;;
      *) bad "묶음의 지문이 **비어 있다** — 84-build.sh --go 꼬리말의 두 줄을 채우세요" ;;
    esac
  elif [ "${mm5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    bad "🔴🔴 **그것은 일흔셋째의 묶음이다**(${AS_VOL_SQL_WAS}장) — 풀면 볼륨이 ${AS_VOL_SQL_WAS}장 그대로다"
    say "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/  ← 이번 것을 보내세요"
    doubt
  elif [ "${msz:-x}" = "$MIGTAR_SIZE" ] && [ "${mm5:-x}" = "$MIGTAR_MD5" ]; then
    ok "묶음의 크기와 md5 가 **구울 때와 같다** (옮기다 안 깨졌다)"
  else
    bad "묶음이 다르다 — 크기 ${msz:-?} (기대 $MIGTAR_SIZE) · md5 ${mm5:-?} (기대 $MIGTAR_MD5)"
    say "      🔴 **옮기다 깨졌거나 옛 판을 보냈습니다.** 다시 보내세요."
    doubt
  fi
  # 🔴🔴 **묶음 안을 센다** — 지문이 맞아도 **안이 엉뚱할** 수 있다.
  #    🔵 tar 를 grep -q 에 안 물린다(함정 ⑦) — 세어서 담는다.
  s=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -cE '^drizzle/[0-9]{4}_.*[.]sql$' || true)
  j=$(tar -xzOf "$MIGTAR" drizzle/meta/_journal.json 2>/dev/null | grep -o '"idx"' | wc -l | tr -d ' ')
  nx=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -cE "^drizzle/${AS_VOL_NEXT}_.*[.]sql" || true)
  printf '      묶음 안 — .sql %s장 · idx %s개 (기대 %s · %s) · %s %s개(기대 0)\n' \
    "${s:-?}" "${j:-?}" "$AS_VOL_SQL_WANT" "$AS_VOL_SQL_WANT" "$AS_VOL_NEXT" "${nx:-?}"
  if [ "${s:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${j:-x}" = "$AS_VOL_SQL_WANT" ]; then
    ok "묶음 안이 ${AS_VOL_SQL_WANT}장이고 목록도 ${AS_VOL_SQL_WANT}개다 (목록에서 빠진 .sql 이 없다)"
  else
    bad "묶음 안이 .sql ${s:-?} · idx ${j:-?} 다 — ${AS_VOL_SQL_WANT} 을 기대했다"
    say "      🔴 목록에 없는 .sql 은 drizzle 이 **아예 모릅니다**(적용이 0건으로 끝납니다)."
    say "      🔴 **${AS_VOL_SQL_WAS} 가 나오면 옛 묶음**입니다."
    doubt
  fi
  [ "${nx:-1}" = "0" ] && ok "묶음에 $AS_VOL_NEXT 이 없다 (이 배포본은 $AS_VOL_LAST 까지를 전제로 쓰였다)" \
    || { bad "묶음에 $AS_VOL_NEXT 이 **있다** — 멈추고 알릴 것"; doubt; }
  # 🔴 **이번 판이 올릴 장**이 짝으로 들어 있는가.
  MS=0; MSEEN=0
  for t in $AS_VOL_NEW; do
    MSEEN=$((MSEEN+1))
    a=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -cE "^drizzle/${t}_.*[.]sql" || true)
    b=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -cE "^drizzle/meta/${t}_snapshot[.]json" || true)
    printf '      묶음 안의 %-6s .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-0}" "${b:-0}"
    [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && MS=$((MS+1))
  done
  say "      본 장 ${MSEEN} · 짝으로 있는 장 ${MS} (기대 $AS_VOL_NEW_WANT · $AS_VOL_NEW_WANT)"
  [ "$MSEEN" = "$AS_VOL_NEW_WANT" ] && [ "$MS" = "$AS_VOL_NEW_WANT" ] \
    && ok "**이번 판이 올릴 ${AS_VOL_NEW_WANT}장이 묶음 안에 짝으로 있다**" \
    || { bad "본 장 ${MSEEN} · 짝으로 있는 장 ${MS} 다 — ${AS_VOL_NEW_WANT} 을 기대했다"; doubt; }
  # 🔴🔴 **그 장의 생김새** — 지우는 문장 0 · UPDATE 둘.
  #    🔴 **UPDATE 는 주석을 걷고 센다** — 0136 의 주석에 그 낱말이 둘 더 있다.
  for t in $AS_VOL_NEW; do
    NM=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -E "^drizzle/${t}_.*[.]sql" | head -1)
    if [ -z "${NM:-}" ]; then bad "묶음 안의 $t 을 못 읽었다"; continue; fi
    TB=$(tar -xzOf "$MIGTAR" "$NM" 2>/dev/null)
    traw=$(printf '%s\n' "$TB" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tnet=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tupdraw=$(printf '%s\n' "$TB" | grep -c 'UPDATE ' || true)
    tupd=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -v 'ON UPDATE' | grep -c 'UPDATE ' || true)
    tav=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'ADD VALUE' || true)
    tev=$(printf '%s\n' "$TB" | grep -cF "$ENUM_VALUE" || true)
    printf '      %s — 지우는 문장 날것 %s/걷은뒤 %s(기대 0) · 🔴 UPDATE 날것 %s/걷은뒤 %s(기대 2) · ADD VALUE %s(기대 1) · [%s] %s줄\n' \
      "$t" "${traw:-?}" "${tnet:-?}" "${tupdraw:-?}" "${tupd:-?}" "${tav:-?}" "$ENUM_VALUE" "${tev:-?}"
    if [ "${tnet:-x}" = "0" ] && [ "${tupd:-x}" = "2" ] && [ "${tav:-x}" = "1" ] \
       && [ "${tev:-0}" -ge 1 ] 2>/dev/null; then
      ok "$t 이 **지우는 문장 0 · UPDATE 2 · ADD VALUE 1** 이다 (84-build.sh 의 4-ㄷ 과 같은 값이다)"
      say "      🔴🔴 **UPDATE 둘은 운영 자료를 덮어씁니다** — 8절이 그 영향을 숫자로 보여 줍니다."
    else
      bad "$t 이 지우는 문장 ${tnet:-?} · UPDATE ${tupd:-?} · ADD VALUE ${tav:-?} · 표식 ${tev:-?} 다"
      say "      🔴 **84-build.sh 의 4-ㄷ 과 다른 수**라면 보낸 묶음이 저장소와 어긋납니다."
      doubt
    fi
  done
fi
# ── 4. 🔵 이번 판과 무관하지만 **빼지 않는** 검사들 ──────────────────
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **이 절의 넷은 전부 A/S 쪽 자리다** — 연락서 폴더 · 양식 폴더 · PO 의 쓰기
#      권한 · 발주서 폴더. 🔵 **그 집은 이번 판에 한 줄도 안 올라간다.**
#   🔴 **그래도 안 뺐다** — 「한 번 빼면 다시 넣는 사람이 없다」가 이 저장소의
#      규율이고, 이 넷은 **읽기만** 한다(ls · has_table_privilege).
#      🔵 올라가는 집이 바뀔 때마다 빼고 넣으면, **빼는 판이 한 번만 있어도**
#         그 뒤로 영영 안 돌아온다.
step "4. 🔵 빼지 않는 검사 — 한 번 빼면 다시 넣는 사람이 없다"
# 4-ㄱ. 🔵 연락서 폴더
say "── 4-ㄱ. 연락서 폴더 — 🔴🔴 **이번 판이 바로 그 자리를 고친다**"
say "🔴🔴 **83번에서는 「무관한데 안 뺐다」였습니다** — 이 판에서는 **제 뜻으로 돕니다.**"
say "   이번 갈래 일곱 가운데 **넷이 연락서 폴더를 건드립니다**(올린 파일이 바로 안 가기 ·"
say "   [연락서에 저장] · 탐색기형 고르기 · 줄여받기)."
say "   🔴 **그래서 이 수가 줄어들면 멈추세요** — 이 배포는 공유폴더에서 한 장도 안 지웁니다."
AST=$(svc_image tools-as)
if [ -n "${AST:-}" ] && "$DOCKER" image inspect "$AST" >/dev/null 2>&1; then
  v=$(dct run --rm --entrypoint sh tools-as -c "printf '%s %s\n' \"\$(ls $KYO_SRC 2>/dev/null | wc -l)\" \"\$(ls $KYO_CONV 2>/dev/null | wc -l)\"" 2>/dev/null | tr -d '\r' | tail -1)
  a=$(printf '%s' "$v" | awk '{print $1}'); b=$(printf '%s' "$v" | awk '{print $2}')
  printf '      %s %s개(기대 %s 이상) · %s %s개(기대 %s 이상)\n' "$KYO_SRC" "${a:-?}" "$KYO_SRC_MIN" "$KYO_CONV" "${b:-?}" "$KYO_CONV_MIN"
  if isnum "${a:-}" && [ "${a:-0}" -ge "$KYO_SRC_MIN" ] 2>/dev/null; then ok "연락서 원본 폴더가 **실제로 열린다** (${a}개)"
  else bad "연락서 원본 폴더가 ${a:-못 읽음}개다 — ACL 때문에 안 열릴 수 있다(group_add 100)"; fi
  if isnum "${b:-}" && [ "${b:-0}" -ge "$KYO_CONV_MIN" ] 2>/dev/null; then ok "변환본 폴더가 열린다 (${b}개)"
  else hm "변환본 폴더가 ${b:-못 읽음}개다 — 사람이 보세요"; fi
else
  unk "연락서 폴더" "A/S 도구 이미지를 아직 못 쓴다"
fi
# 4-ㄴ. 🔵 양식 폴더가 그대로 있는가 (이번 판은 양식을 **한 장도 안 올린다**)
say ""
if [ -d "$TPLDIR" ]; then
  n=$(find "$TPLDIR" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
  printf '      %s 안 파일 %s개 (이번 판은 양식을 **한 장도 안 올린다**)\n' "$TPLDIR" "${n:-?}"
  if [ "${n:-0}" -ge 1 ] 2>/dev/null; then ok "양식 폴더가 그대로 있다 (${n}장)"
  else bad "양식 폴더가 비었다 — 견적서·보고서 출력이 통째로 죽는다"; fi
else
  bad "양식 폴더가 없다 — $TPLDIR"
fi
# 4-ㄷ. 🔴 PO 가 repair_cases 에 쓸 수 있는가 — PO 를 안 건드려도 잰다
say ""
say "── 4-ㄷ. 🔴 PO 의 쓰기 권한 — PO 를 안 건드려도 잰다"
say "🔴🔴 **이번 판은 PO 가 모르는 것을 하나 늘립니다 — 일곱에서 여덟이 됩니다**(머리말 ⑧)."
say "   🔴 **이 배포가 바꾸는 DB 는 dss_as 하나**이고, **PO 가 바로 그 DB 를 함께 씁니다.**"
say "      🔴 공용 스키마(vendor/dss-core)도 **움직입니다** — 새 칸 둘과 enum 값 하나."
say "      🔴 PO 의 dss-core 핀은 8730c94 라 **그것을 모릅니다.**"
say "   🔵 **그래도 PO 가 깨지지는 않습니다** — 더하기만 한 칸이고 옛 코드는 안 읽습니다."
say "      🔴 **다만 공수시간은 PO 쪽에서도 같은 DB 값입니다** — 금액 화면이 있으면 달라져 보입니다."
say "   🔵 **지금은 안전합니다** — 2026-11-08 에 직원의 PO 접근 권한을 다 뺐습니다."
say "   🔴 이 절은 PO 가 repair_cases 에 **여전히 쓸 수 있는가**를 봅니다(뒷걸음 자리)."
say "   🔴 **PO 를 다시 여는 날 여덟을 한 묶음으로 이식하세요.**"
role=$("$DOCKER" exec "$PO_APP_CN" sh -c 'printf "%s" "$DATABASE_URL"' </dev/null 2>/dev/null | sed -n 's|^[a-z]*://\([^:]*\):.*|\1|p')
if [ -n "${role:-}" ]; then
  say "PO 가 쓰는 역할 이름: $role (🔴 비밀값은 안 찍습니다)"
  u=$(pgq dss-pg-app dss_as "select has_table_privilege('$role','$PO_WRITE_TABLE','UPDATE')")
  s=$(pgq dss-pg-app dss_as "select has_table_privilege('$role','$PO_WRITE_TABLE','SELECT')")
  printf '      %s 에 UPDATE %s · SELECT %s\n' "$PO_WRITE_TABLE" "${u:-?}" "${s:-?}"
  if [ "${u:-}" = "t" ] || [ "${s:-}" = "t" ]; then
    ok "PO 의 권한을 값으로 쟀다 (UPDATE ${u:-?} · SELECT ${s:-?})"
  else
    hm "PO 의 권한을 못 쟀거나 둘 다 f 다 — 사람이 보세요"
  fi
else
  unk "PO 의 역할 이름" "$PO_APP_CN 안에서 DATABASE_URL 을 못 읽었다"
fi
# 4-ㄹ. 🔵 발주서 공유폴더
say ""
if [ -n "${AST:-}" ] && "$DOCKER" image inspect "$AST" >/dev/null 2>&1; then
  n=$(dct run --rm --entrypoint sh tools-as -c "ls $PO_ARCHIVE 2>/dev/null | wc -l" 2>/dev/null | tr -d ' \r' | tail -1)
  printf '      %s 안 %s개\n' "$PO_ARCHIVE" "${n:-?}"
  if isnum "${n:-}" && [ "${n:-0}" -ge 1 ] 2>/dev/null; then ok "발주서 공유폴더가 열린다 (${n}개)"
  else hm "발주서 공유폴더가 ${n:-못 읽음}개다 — 이번 범위와 무관해 ⚠️ 로만 셉니다"; fi
else
  unk "발주서 공유폴더" "A/S 도구 이미지를 아직 못 쓴다"
fi

# ══════════════════════════════════════════════════════════════════════
# ── 8. 🔴🔴 **운영에서 달라질 것** — SELECT 만 한다 (이 판에서 생긴 절)
# ══════════════════════════════════════════════════════════════════════
#   🔴 **83-deploy.sh 에는 이 절이 없다.** 까닭은 0136 이 **운영 자료를 덮어쓰는
#      UPDATE 를 둘** 들고 있기 때문이다 — 사람이 `--migrate` 로 갈지를
#      **그 숫자를 보고** 정해야 한다.
#   🔴 **84-build.sh 의 8절과 같은 질의다** — 개발 PC 의 수와 여기 수를 맞댈 수 있게
#      글자 그대로 맞췄다. 🔴 두 자리를 따로 쓰면 어긋난 까닭을 영영 못 가른다.
#   🔴 **아무것도 바꾸지 않는다** — 던지는 것은 SELECT 뿐이다.
#   🔵 **모든 모드에서 돈다** — --migrate 전과 뒤에 같은 표가 찍혀 **그 자체로
#      전후 맞대기**가 된다.
step "8. 🔴🔴 운영에서 달라질 것 — **SELECT 만 한다** (이 판에서 생긴 절)"
say "🔴 **83번에는 이 절이 없었습니다** — 그 판은 DB 를 **더하기만** 했습니다."
say "   🔴 이 판은 0136 이 **운영 자료를 덮어쓰므로**(UPDATE 둘) 그 영향을 **미리 재어**"
say "      보여 줍니다. 🔵 사람이 --migrate 로 갈지를 **이 숫자를 보고** 정합니다."
say "🔵 **84-build.sh 의 8절과 같은 질의입니다** — 개발 PC 에서 돌린 수와 **그대로**"
say "   맞댈 수 있습니다. 🔴 개발 DB 는 데모 자료라 **수는 아주 다릅니다** — 맞대는 것은"
say "   **수가 아니라 모양**입니다(장비 종류 셋 · 합계가 어떻게 달라지는가)."
say "🔵 **「소켓이라 trust 로 그냥 통과한다」는 걱정은 이 절에 안 걸립니다** — 여기서"
say "   재는 것은 **권한이 아니라 자료**입니다. 권한을 재는 자리는 4-ㄷ 이고 거기는"
say "   **앱이 쓰는 역할**로 묻습니다."
say "🔴🔴 **단계마다 읽을 칸이 다릅니다** — outgoing_inspection_hours 는 0136 이 만드는"
say "   칸이라 적용 전에는 **없습니다.** 🔵 그래서 **칸이 있는지 먼저 묻고** 질의를 고릅니다."
AS_PHASE=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_LABOR_COL_SQL")
say ""
say "── 8-ㄱ. 🔴 잣대부터 — **없는 표를 물어 0 이 나오는가**"
pb=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_DB_PROBE_SQL")
printf '      없는 표를 물었을 때: %s (기대 0)\n' "${pb:-못 읽음}"
if [ "${pb:-x}" = "0" ]; then
  ok "DB 에 묻는 길이 **살아 있다** (아래 수를 믿을 수 있다)"
else
  bad "없는 표가 ${pb:-못 읽음} 로 나왔다 — 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 아래를 못 믿는다"
  doubt
fi
say ""
say "── 8-ㄴ. 🔴🔴 **공수시간이 지금 얼마인가 · 바뀐 뒤엔 얼마인가**"
say "🔴 0136 이 **조건 없이** investigation_hours = ${AS_INV_HOURS_WANT} · outgoing_inspection_hours = ${AS_OUT_HOURS_WANT} 로 덮어씁니다."
say "🔴🔴 **합계는 네 몫의 합이고 NULL 은 0 이 아니라 「없음」입니다** —"
say "   기본 작업비 = (인수 + 출하 + 통전 + 서류) × 시간당 단가 이고, **정하지 않은**"
say "   **몫은 더하지 않습니다**(vendor/dss-core 의 schema/repair-labor.ts 와"
say "   src/lib/domain/quote-labor-cost.ts 의 그 규칙 그대로입니다)."
say "   🔴 coalesce(…, 0) 으로 접으면 「정하지 않았다」가 「0시간」이 되어 **합계가 거짓**입니다."
say "      아래에서 **'-' 가 「없음」**이고 셈에서 빠집니다."
say "      🔵 칸 이름이 investigation_* 인데 사람이 보는 글자는 **「인수 검사」**입니다."
if [ "${AS_PHASE:-0}" = "1" ]; then
  say "      🔵 **이 DB 는 0136 이 이미 적용된 단계입니다**(outgoing_inspection_hours 칸이 있습니다)."
  LABOR_SQL=$AS_LABOR_SQL_AFTER
else
  say "      🔵 **이 DB 는 0136 적용 전 단계입니다**(outgoing_inspection_hours 칸이 없습니다)."
  LABOR_SQL=$AS_LABOR_SQL_BEFORE
fi
LB=$(pgrows "$ASC_BOX" "$ASC_DB" "$LABOR_SQL")
LB_SEEN=0; LB_OK=0
printf '      %-18s %-12s %-5s %-5s %-5s %-5s  %-16s  %s\n' \
  "장비 종류" "시간당단가" "인수" "출하" "통전" "서류" "지금 합계" "바뀐 뒤"
while IFS='|' read -r EK HR IH OH PH DH; do
  [ -n "${EK:-}" ] || continue
  LB_SEEN=$((LB_SEEN+1))
  # 🔴 **'-' 는 「없음」이라 셈에서 뺀다.** 넷 다 '-' 면 합계가 「없음」이다.
  nowh=0; nown=0
  for v in "$IH" "$OH" "$PH" "$DH"; do
    isnum "${v:-}" && { nowh=$((nowh + v)); nown=$((nown+1)); }
  done
  afth=$((AS_INV_HOURS_WANT + AS_OUT_HOURS_WANT))
  for v in "$PH" "$DH"; do
    isnum "${v:-}" && afth=$((afth + v))
  done
  # 🔵 금액은 **DB 에서 읽은 단가**로 센다 — 코드에 박지 않는다(단가가 오른 날
  #    조용히 틀리지 않게). numeric 이라 소수점이 붙어 오므로 정수부만 쓴다.
  hri=${HR%%.*}
  if [ "$nown" = "0" ]; then
    nowtxt="없음"
  elif isnum "${hri:-}"; then
    nowtxt="${nowh}h · ₩$((nowh * hri))"
  else
    nowtxt="${nowh}h · ₩?"
  fi
  if isnum "${hri:-}"; then afttxt="${afth}h · ₩$((afth * hri))"; else afttxt="${afth}h · ₩?"; fi
  printf '      %-18s %-12s %-5s %-5s %-5s %-5s  %-16s  %s\n' \
    "$EK" "${HR:-?}" "${IH:-?}" "${OH:-?}" "${PH:-?}" "${DH:-?}" "$nowtxt" "$afttxt"
  LB_OK=$((LB_OK+1))
done <<ENDLABOR
$(printf '%s\n' "$LB" | grep -v '^[[:space:]]*$')
ENDLABOR
say "      본 줄 ${LB_SEEN} (기대 $AS_LABOR_ROWS_WANT) · 시간당 단가 참고값 ₩$AS_HOURLY_RATE_NOTE"
if [ "$LB_SEEN" = "$AS_LABOR_ROWS_WANT" ] && [ "$LB_OK" = "$AS_LABOR_ROWS_WANT" ]; then
  ok "공수시간을 **${AS_LABOR_ROWS_WANT}줄 다 읽었다** (표본이 비지 않았다)"
  if [ "${AS_PHASE:-0}" = "1" ]; then
    say "      🔵 **적용 뒤라 「지금」과 「바뀐 뒤」가 같아야 합니다** — 다르면 누가 화면에서"
    say "         고친 것입니다(설정 화면에서 고칠 수 있는 값입니다)."
  else
    say "      🔴🔴 **「바뀐 뒤」 칸이 --migrate 가 만들 값입니다.** 줄어드는 장비가 있으면"
    say "         그만큼 **기본 작업비가 줄어듭니다** — 2026-12-10 결정으로 **의도한 변화**입니다."
    say "         🔴 **그 금액을 보고 --migrate 로 갈지 정하세요.**"
  fi
else
  bad "공수시간을 ${LB_SEEN}줄만 읽었다 — ${AS_LABOR_ROWS_WANT}줄을 기대했다"
  say "      🔴 **빈 결과는 삼켜진 오류일 수 있습니다** — 8-ㄱ 의 잣대를 먼저 보세요."
  doubt
fi
say ""
say "── 8-ㄷ. 🔴🔴 **옛 견적서 몇 장이 바뀌나**"
say "🔴 0136 의 둘째 UPDATE 가 **investigation_excluded 가 켜진 장**에"
say "   outgoing_inspection_excluded 를 켭니다."
say "🔴 **is_deleted 로 거르지 않습니다**(마이그레이션도 안 거릅니다) — 휴지통에 든 장도"
say "   되살릴 수 있고, 되살아난 장이 옛 뜻을 잃으면 안 되기 때문입니다."
say "   🔵 다만 **살아 있는 장과 휴지통에 든 장을 갈라서** 보여 줍니다."
qa=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_QUOTES_SQL")
ql=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_QUOTES_ALIVE_SQL")
qt=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_QUOTES_TRASH_SQL")
qall=$(pgn "$ASC_BOX" "$ASC_DB" "$AS_QUOTES_ALL_SQL")
printf '      🔴 **바뀔 장 %s장** = 살아 있는 %s장 + 휴지통 %s장   (견적서 전체 %s장)\n' \
  "${qa:-?}" "${ql:-?}" "${qt:-?}" "${qall:-?}"
if ! isnum "${qa:-}" || ! isnum "${ql:-}" || ! isnum "${qt:-}" || ! isnum "${qall:-}"; then
  bad "견적서 수를 못 읽었다 (바뀔 ${qa:-못 읽음} · 살아 ${ql:-못 읽음} · 휴지통 ${qt:-못 읽음} · 전체 ${qall:-못 읽음})"
  doubt
elif [ "$((ql + qt))" != "$qa" ]; then
  bad "살아 있는 ${ql} + 휴지통 ${qt} 가 ${qa} 와 안 맞는다 — 질의가 서로 다른 것을 세고 있다"
  doubt
elif [ "$qall" -lt "$qa" ]; then
  bad "전체 ${qall}장이 바뀔 ${qa}장보다 적다 — 🔴 **잣대가 거짓이다**"
  doubt
else
  ok "바뀔 장 ${qa}장을 **살아 있는 쪽과 휴지통 쪽으로 갈라서 셌다** (전체 ${qall}장 중)"
  say "      🔴 **반대쪽(전체 ${qall}장)을 같은 줄에서 셉니다** — 「0장이 바뀐다」가 **표가"
  say "         비어서** 0 인지 **정말 0** 인지 이것으로 갈립니다."
  say "      🔵 **--migrate 뒤에 --count 의 ④ 가 바로 이 수**여야 합니다(0 이 아니었다면)."
fi
say ""
say "🔵 **이 절은 아무것도 안 바꿨습니다** — 던진 것은 **SELECT 일곱**뿐입니다"
say "   (단계 가르기 1 · 잣대 1 · 공수시간 1 · 견적서 4). 🔴 쓰기는 한 줄도 없습니다."

# ══════════════════════════════════════════════════════════════════════
# ── --count : 🔴 **이 배포가 보여 주는 것이 달라지는 자리를 센다** ────
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **82번의 ⓪~㉑ 은 A/S 와 재고의 자리였다** — 내자 줄 · 고장 개소 태그 ·
#      권한 행 · 견적 결재 · 납기 확정 · [수리 대기] 단계 · 반환 신청 · 첨부 분류 ….
#      🔴 그 집들은 이번에 **한 줄도 안 올라가고**, 그 참고값은 **2026-12-03 운영
#      실측**이라 이미 낡았다 — 그대로 두면 **이 배포와 무관한 수**를 ⚠️ 로 쏟아 낸다.
#      🔴 **A/S·재고가 다시 올라가는 판에서는 82-deploy.sh 의 effect_counts 를
#         통째로 가져와라** — 그 안에 ⓪~㉑ 과 잣대 검사 여덟이 **한 벌**로 들어 있다.
#   🔵 **이 판은 A/S 의 자리 여덟(①~⑧)을 센다** — 83번은 휴가의 여덟이었다.
#      🔴 휴가가 다시 올라가는 판에서는 83-deploy.sh 의 effect_counts 를 가져와라.
#   🔴🔴 **참고값을 한 줄도 안 적었다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없다.
#      🔵 개발 DB 는 **데모 자료**라 수가 아주 다르다(「개발 DB 엔 과거 건이 없다」 —
#         연락서 469장이 개발에서는 3장이었다).
#      🔴 **지어낸 수를 적는 것이 안 적는 것보다 나쁘다** — 다음 판이 그것을 실측으로
#         읽는다. 🔵 **이 판이 찍는 수가 다음 판의 참고값**이 된다.
#   🔴 **✗ 를 내는 자리는 잣대 검사뿐이다**(없는 값으로 물어 0 이 나오는가).
#      단계로 갈리는 판정은 **2절과 6절과 8절**이 한다 — 여기는 **세기만** 한다.
#   🔴 **GROUP BY 1 을 쓰지 않는다.** 62번이 그것 때문에 질의 둘이 통째로 거절돼
#      **✓ 를 띄운 채 속이 비어** 있었다. 🔵 ② 는 **group by category** 로 적었다.
#   🔴 표·칸 이름은 전부 **운영과 같은 꼴의 개발 DB 에서 확인한 것**이다
#      [실측 2026-12-10 · information_schema]. 지어내지 않았다.
effect_counts() {
  step "🔢 이 배포가 **보여 주는 것**이 달라지는 자리 — 세기만 한다 (전부 select)"
  say "🔴🔴 **이 배포는 DB 를 바꾸고, 83번과 달리 자료를 덮어씁니다.**"
  say "   🔵 **달라지는 자리는 셋**입니다:"
  say "      · **④ 출하 검사 제외가 켜진 견적서** — 칸이 생겨야 셀 수 있습니다"
  say "      · **⑥ 공수시간** — 세 줄이 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로 **덮어써집니다**"
  say "      · **enum 값 ${ENUM_VALUE}** — 없음 → 있음"
  say "   🔵 **①②③⑤⑦⑧ 은 전에도 뒤에도 같아야** 합니다 — 이 배포는 **파일도 줄도**"
  say "      **하나도 지우지 않습니다.**"
  say "🔴 **참고값을 안 적었습니다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없습니다."
  say "   🔵 **올리기 전에 한 번, 올린 뒤에 한 번** 돌려 **두 로그를 맞대세요.**"
  say "   🔵 이 판이 찍는 수가 **다음 판의 참고값**이 됩니다."
  say "🔴 **✗ 를 내는 것은 잣대 검사뿐입니다**(없는 값으로 물어 0 이 나오는가)."

  local a b c d e f g h n alive

  # ── ① 수리 건 — 바탕이 되는 수
  say ""
  say "── ① 수리 건 (모든 거르개가 걸리는 바탕)"
  a=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_REQ_ALL_SQL")
  b=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_REQ_LIVE_SQL")
  printf '      repair_cases 전체 %s줄 · 휴지통 밖 %s줄\n' "${a:-?}" "${b:-?}"
  if [ -z "${a:-}" ]; then unk "수리 건 수" "못 쟀다 — $ASC_BOX 가 도는지, $ASC_DB 가 있는지 보세요"
  elif [ -z "${b:-}" ]; then hm "전체는 ${a}줄인데 **휴지통 밖을 못 쟀습니다** — 질의가 거절됐을 수 있습니다"
  else ok "수리 건을 값으로 쟀다 (전체 ${a} · 휴지통 밖 ${b})"; fi
  # 🔴 **잣대가 살아 있는가** — 없는 분류로 물어 0 이 나오는지 본다.
  n=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_REQ_PROBE_SQL")
  printf '      없는 분류로 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "첨부를 세는 잣대가 **살아 있다** (아래 수를 믿을 수 있다)" \
    || bad "없는 분류를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 아래 수도 못 믿는다"

  # ── ② 분류별 — 🔴 group by category (GROUP BY 1 을 쓰지 않는다)
  say ""
  say "── ② 수리 건에 붙은 첨부를 **분류별로** (🔴 이 배포가 고르는 칸을 좁힙니다)"
  pgrows "$ASC_BOX" "$ASC_DB" "$ASC_REQ_BY_STATUS_SQL" | sed 's/^/        /'
  say "      🔵 위 목록이 **전후로 같아야** 합니다 — 이 배포는 **값을 안 지웁니다.**"
  say "      🔴 막는 것은 **새로 들어오는 길 하나**뿐입니다(수리 건 선택지 19 → 14)."

  # ── ③ 거둔 분류 다섯 — 🔵 이미 붙어 있는 것은 그대로다
  say ""
  say "── ③ 🔴 **이번 판이 거둔 분류 다섯**이 수리 건에 몇 장 붙어 있나"
  say "   (견적서 · 오실로스코프 데이터 · 로그 파일 · 펌웨어 · 회로도)"
  c=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_CONDOLENCE_SQL")
  printf '      그 다섯으로 올라간 첨부 %s장 (휴지통 밖)\n' "${c:-?}"
  if [ -z "${c:-}" ]; then
    unk "거둔 분류의 첨부" "못 쟀다 — category 의 값이 다를 수 있습니다. 사람이 보세요"
  else
    ok "거둔 분류의 첨부를 값으로 쟀다 (${c}장)"
    say "      🔵 **이 수는 전후로 같아야** 합니다 — 이미 올라간 파일은 **그대로 보이고**"
    say "         **내려받을 수 있습니다.** 🔴 **줄어들면 누가 자료를 지운 것**입니다."
    say "      🔵 0 이어도 정상입니다 — 현장에서 그 다섯을 안 썼다는 뜻이고,"
    say "         그것이 이번에 거둔 **까닭 그 자체**입니다."
  fi

  # ── ④ 🔴🔴 **이번 판이 만드는 칸이 켜진 줄** — 칸이 있을 때만 묻는다
  say ""
  say "── ④ 🔴🔴 **출하 검사 제외가 켜진 견적서** — 이 배포가 **만드는 칸**이다"
  say "🔴 **칸이 있는지 먼저 묻습니다** — 없는데 질의를 던지면 42703(칸 없음)으로"
  say "   거절되고, 그 빈 결과가 **진짜 결함처럼** 보입니다."
  n=$(has_column "$ASC_BOX" "$ASC_DB" quotes outgoing_inspection_excluded)
  printf '      outgoing_inspection_excluded 칸이 있나: %s (적용 전 0 · 뒤 1)\n' "${n:-?}"
  if [ -z "${n:-}" ]; then
    unk "그 칸" "못 쟀다 — $ASC_BOX 가 도는지 보세요"
  elif [ "$n" = "0" ]; then
    ok "그 칸이 **아직 없다** (🔵 적용 전이라 맞다 — 0136 이 만든다)"
    say "      🔵 **올린 뒤에 다시 돌리면 그 칸이 생기고 아래 수가 찍힙니다.**"
  else
    d=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_LIMITED_SQL")
    printf '      출하 검사 제외가 켜진 견적서 %s장\n' "${d:-?}"
    if [ -z "${d:-}" ]; then
      hm "칸은 있는데 수를 못 쟀습니다 — 사람이 보세요"
    else
      ok "출하 검사 제외가 켜진 장을 값으로 쟀다 (${d}장)"
      say "      🔴🔴 **올린 직후에 0 이면 UPDATE ② 가 안 돈 것**입니다 — 8절이 「바뀔 장」을"
      say "         미리 셌습니다. **그 수와 맞대세요.**"
      say "      🔵 그 수가 **0 이었다면 0 이 맞습니다**(조사작업 제외를 켠 장이 없었다는 뜻)."
    fi
  fi

  # ── ⑤ 견적서 — 모수
  say ""
  say "── ⑤ 견적서 (🔵 작업비 셈이 걸리는 모수 — 이 배포는 줄을 안 더하거나 지웁니다)"
  e=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_EMP_SQL")
  printf '      휴지통 밖 견적서 %s장\n' "${e:-?}"
  if [ -z "${e:-}" ]; then unk "견적서 수" "못 쟀다"
  else
    ok "견적서 수를 값으로 쟀다 (${e}장)"
    say "      🔴 **이 배포가 그 장들의 작업비 셈을 바꿉니다**(인수/출하 가름)."
    say "         🔵 **이미 적힌 금액(work_cost)은 안 바뀝니다** — 사람이 적용한 값 그대로입니다."
    say "         🔴 바뀌는 것은 **앞으로 제안되는 금액**입니다 — 눈 확인이 유일한 길입니다."
  fi

  # ── ⑥ 🔴🔴 공수시간 — 이 배포가 **덮어쓰는** 표
  say ""
  say "── ⑥ 🔴🔴 **공수시간 줄** — 이 배포가 **덮어쓰는** 표다"
  f=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_STEPS_SQL")
  printf '      repair_labor_settings %s줄 (기대 %s — 장비 종류가 셋이다)\n' "${f:-?}" "$ENUM_SEED_ROWS"
  if [ -n "${f:-}" ]; then
    ok "공수시간 줄을 값으로 쟀다 (${f}줄)"
    say "      🔴 **그 값이 어떻게 달라지는지는 8절이 표로 보여 줍니다.**"
    pgrows "$ASC_BOX" "$ASC_DB" "select equipment_kind || ' | 인수 ' || coalesce(investigation_hours::text,'-') || ' | 통전 ' || coalesce(power_test_hours::text,'-') || ' | 서류 ' || coalesce(document_hours::text,'-') from repair_labor_settings order by equipment_kind" | sed 's/^/        /'
    say "      🔵 **출하 검사 칸은 여기 안 찍습니다** — 적용 전에는 그 칸이 없어 질의가"
    say "         거절됩니다. 🔴 **8절이 단계를 가려서** 그 칸까지 보여 줍니다."
  else
    unk "공수시간 줄" "못 쟀다"
  fi

  # ── ⑦ 수리 작업 목록 — 뒷걸음
  say ""
  say "── ⑦ 수리 작업 목록 (🔵 「2) 수리작업 빼기」가 **고른 작업 수**로 판정하므로 모수다)"
  g=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_DELEG_SQL")
  printf '      repair_task_catalog %s줄 (휴지통 밖)\n' "${g:-?}"
  [ -n "${g:-}" ] && ok "수리 작업 목록을 값으로 쟀다 (${g}줄)" || unk "수리 작업 목록" "못 쟀다"
  say "      🔵 **이 수는 전후로 같아야** 합니다 — 이 배포는 목록을 안 건드립니다."

  # ── ⑧ 내자 견적서 표 — 뒷걸음
  say ""
  say "── ⑧ 내자 견적서 표 (뒷걸음 — 일흔셋째가 올린 표)"
  h=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_HOLIDAY_SQL")
  printf '      domestic_order_quotes %s줄\n' "${h:-?}"
  if [ -n "${h:-}" ]; then
    ok "내자 견적서 표를 값으로 쟀다 (${h}줄)"
    say "      🔵 **0 이어도 정상입니다** — 아직 아무도 안 만들었다는 뜻입니다."
    say "      🔴 **표가 사라지면 못 잽니다** — 그때는 2-ㄴ 이 먼저 ✗ 를 냅니다."
  else
    unk "내자 견적서 표" "못 쟀다"
  fi

  # ── 🔴 **이번 판이 만드는 enum 값** — 단계로 갈린다 (2-ㄱ-4 와 같은 질의)
  say ""
  say "── 🔴🔴 **enum 값 ${ENUM_VALUE}** — 이 배포가 **만드는 값**이다"
  a=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_HAS_SQL")
  printf '      [%s] 가 있나: %s (적용 전 0 · 뒤 1)\n' "$ENUM_VALUE" "${a:-?}"
  if [ -z "${a:-}" ]; then
    unk "그 값" "못 쟀다 — $ENUM_BOX 가 도는지 보세요"
  elif [ "$a" = "0" ]; then
    ok "그 값이 **아직 없다** (🔵 적용 전이라 맞다)"
    say "      🔴 그러면 **눈 확인에서 견적서의 「출하 검사 제외」 칸이 안 보이는 것이 정상**입니다."
  else
    b=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_SQL")
    alive=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_ALIVE_SQL")
    printf '      공수시간 줄 %s개 (기대 %s) · 🔴 인수 %s · 출하 %s 으로 못 박힌 줄 %s개\n' \
      "${b:-?}" "$ENUM_SEED_ROWS" "$AS_INV_HOURS_WANT" "$AS_OUT_HOURS_WANT" "${alive:-?}"
    ok "그 값이 **생겼다** (🔵 --migrate 가 돌았다는 뜻입니다)"
    say "      🔴🔴 **못 박힌 줄이 ${ENUM_SEED_ROWS} 보다 적으면** 관리자가 설정 화면에서 고친 것이거나"
    say "         **UPDATE ① 이 안 돈 것**입니다 — 8절의 표와 맞대세요."
    pgrows "$ENUM_BOX" "$ENUM_DB" "select equipment_kind || ' | 인수 ' || coalesce(investigation_hours::text,'-') || ' | 출하 ' || coalesce(outgoing_inspection_hours::text,'-') || ' | 통전 ' || coalesce(power_test_hours::text,'-') || ' | 서류 ' || coalesce(document_hours::text,'-') from repair_labor_settings order by equipment_kind" | sed 's/^/        /'
  fi
  # 🔴 **잣대가 살아 있는가** — 없는 라벨을 물어 0 이 나오는지 본다.
  n=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_PROBE_SQL")
  printf '      없는 라벨을 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "enum 을 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 라벨을 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"
}

if [ "$MODE" = "--count" ]; then
  effect_counts
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '%s\n' "🔵 --count 는 **아무것도 안 바꿉니다.** 올리기 전과 뒤에 한 번씩 돌려 맞대세요."
  printf '%s\n' "   🔴🔴 **이 배포에서 달라지는 자리는 셋입니다** — 🔴 83번보다 하나 더 많고,"
  printf '%s\n' "      그 하나가 **자료를 덮어쓰는 쪽**입니다:"
  printf '%s\n' "      · **enum 값 ${ENUM_VALUE}** — 없음(0) → 있음(1)"
  printf '%s\n' "      · **④ 출하 검사 제외가 켜진 견적서** — 칸이 생겨야 셀 수 있습니다"
  printf '%s\n' "        🔴 **8절이 미리 센 「바뀔 장」과 같아야** 합니다"
  printf '%s\n' "      · **⑥ 공수시간** — 🔴 세 줄이 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로 **덮어써집니다**"
  printf '%s\n' "   🔵 **①②③⑤⑦⑧ 은 전후로 같아야** 합니다 — 이 배포는 **파일도 줄도 하나도**"
  printf '%s\n' "      **지우지 않습니다.**"
  printf '%s\n' "   🔴 **그 밖이 달라졌으면 사람이 보세요.**"
  printf '%s\n' "   🔴 **참고값이 한 줄도 없습니다** — 운영 A/S DB 를 잰 적이 없기 때문입니다."
  printf '%s\n' "      🔵 개발 DB 는 데모 자료라 수가 아주 다릅니다(연락서 469장이 개발에선 3장)."
  printf '%s\n' "      🔵 **이 로그의 수가 다음 판의 참고값**입니다. 두 번 돌려 맞대세요."
  printf '%s\n' "   🔵 **83번의 ①~⑧(휴가)은 이 판에 없습니다** — 그 집은 이번에 한 줄도"
  printf '%s\n' "      안 올라갑니다. 🔴 다시 올라가는 판에서는 83-deploy.sh 에서 통째로 가져오세요."
  [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && exit 0
  exit 1
fi

if [ "$MODE" = "--check" ]; then
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s   · 단계 %s · DB %s · 볼륨 %s · 안 바뀌는 DB %s\n' \
    "$PASS" "$FAIL" "$UNK" "$PHASE" "${DBPHASE:-?}" "${VOLPHASE:-?}" "$DBKEEP"
  printf '\n%s\n' "🔵 --check 는 **아무것도 안 바꿨습니다.**"
  printf '%s\n' "   다음: tar **둘**과 🔴 **묶음 하나**를 보낸 뒤 --preload → --check → --migrate → --go"
  printf '%s\n' "   🔴🔴 **이번 판은 --migrate 가 DB 를 실제로 바꿉니다**(1건):"
  printf '%s\n' "      덤프를 뜨고 · **묶음을 볼륨에 풀고**(새 .sql 한 장이 그 안에 있습니다) ·"
  printf '%s\n' "      **도구 태그를 갈고** · db:preflight · db:migrate 를 돌린 뒤"
  printf '%s\n' "      **수가 ${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT} 로 늘었는지** 다시 세고 ·"
  printf '%s\n' "      **enum 값 ${ENUM_VALUE} 와 칸 둘이 생겼는지**를 값으로 봅니다."
  printf '%s\n' "   🔴🔴 **그리고 운영 자료를 덮어쓰는 UPDATE 가 둘 있습니다** —"
  printf '%s\n' "      **위 8절의 숫자를 보고** --migrate 로 갈지 정하세요."
  printf '%s\n' "   🔴🔴 **묶음을 꼭 보내세요** — A/S 는 .sql 이 **볼륨**에서 돕니다."
  printf '%s\n' "      안 보내면 --migrate 가 **0건으로 조용히 끝납니다**(31·39번)."
  printf '%s\n' "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/"
  printf '%s\n' "   🔵 **집이 하나입니다** — --go 가 앱 **하나**를 띄웁니다. 정지 창이 **40~60초**로 짧습니다."
  printf '%s\n' "   🔴 ✗ 가 났으면 **검사가 틀렸나를 먼저 보세요** — 기대값이 틀릴 확률이"
  printf '%s\n' "      배포만큼 높습니다. 기대값의 출처는 이 파일 머리말에 적혀 있습니다."
  [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && exit 0
  exit 1
fi

# 🔴 여기부터는 **바꾸는 모드**다. ✗ 가 있으면 가지 않는다.
if [ "$FAIL" != "0" ]; then
  stop "✗ 가 ${FAIL}개 있습니다. 위를 보세요 — **아무것도 안 바꿨습니다.**"
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 이미지 안을 재는 길 (--preload 가 쓴다) ═══════════════════════════
# ══════════════════════════════════════════════════════════════════════
#   🔴 **앱과 도구는 담긴 것이 다르다** — 앱은 번들, 도구는 소스 그대로다.
#      그리고 **A/S 와 포털이 drizzle 에서 반대다.** 한 잣대로 재면 가짜 ✗ 가 난다.
#   🔵 넷째 인자는 **판정에 안 쓰는 곁들이 값**이다.
bundle_mark() { # 1 태그 2 글자 3 사람이 부르는 말 4 (선택) 곁들여 찍을 글자
  local v s t d ds dt
  v=$("$DOCKER" run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF -- "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF -- "$M" /app/.next/static 2>/dev/null | wc -l)"' </dev/null 2>/dev/null | tr -d '\r')
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '        [%s] — server %s개 · static %s개 (🔴 합이 1 이상이어야 한다)\n' "$2" "${s:-?}" "${t:-?}"
  if [ -n "${4:-}" ]; then
    d=$("$DOCKER" run --rm -e M="$4" --entrypoint sh "$1" -c \
      'printf "%s %s\n" "$(grep -rlF -- "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF -- "$M" /app/.next/static 2>/dev/null | wc -l)"' </dev/null 2>/dev/null | tr -d '\r')
    ds=$(printf '%s' "$d" | awk '{print $1}'); dt=$(printf '%s' "$d" | awk '{print $2}')
    printf '        [%s] — server %s개 · static %s개 (🔵 **판정에 안 쓰는 곁들이 값**)\n' "$4" "${ds:-?}" "${dt:-?}"
  fi
  if isnum "${s:-}" && isnum "${t:-}" && [ "$((s + t))" -ge 1 ]; then ok "$3"
  else
    bad "$3 — **없다.** 올리지 마세요"
    say "      🔵 **검사 자신을 먼저 의심하세요.** 🔴 **이 파일의 표식은 번들에서 한 번도**"
    say "         **안 세어 봤습니다** — 83-build.sh 가 굽기 전에 쓰였고, **--preload 가**"
    say "         **처음** 세는 자리입니다(71번은 구운 뒤 열여덟을 다 세어 적었습니다)."
    say "      🔵 71번이 **구운 번들에서** 확인해 둔 것(참고): 뒷걸음 열 중 아홉이 ≥1 이고"
    say "         shareDocRelativePath 는 **23개**였습니다. **뒷걸음이 0 이면 진짜 결함**입니다."
    say "      🔴 **기능 표식이 0 이면** 그것이 **코드 줄에서 딴 이름**인지 **문자열 리터럴**"
    say "         인지 보세요. 🔵 이 판의 일곱은 **전부 리터럴**입니다 —"
    say "         갈래 글자([출하 검사]) · enum 값([OUTGOING_INSPECTION]) ·"
    say "         단추 글자([연락서에 저장] · [이 위치에 저장]) · 화면 안내."
    say "         🔴 **그래서 0 이면 그 코드가 안 담긴 쪽일 확률이 높습니다.**"
    say "      🔴🔴 **그 글자가 한글이면 1-ㅂ 절부터 보세요** — 이 판은 기능 여섯 중"
    say "         **다섯이 한글**입니다. ASCII 쪽(OUTGOING_INSPECTION · return-candidates ·"
    say "         shareDocRelativePath)이 ✓ 인데 한글만 0 이면 그것은 **검사 탓**입니다"
    say "         (이미지를 되돌리지 마세요)."
    say "      🔴 **코드 줄에서 따온 글자는 번들에 안 남습니다** — 지역 이름은 minify 가"
    say "         갈아 치우고 export 이름은 웹팩이 줄입니다(part.drawingNo, part.note 가"
    say "         71번에서 그 실물이었습니다 — 소스 1줄 · 번들 0/0). 82번은 모듈 경로"
    say "         [kr-holidays] 로 같은 데 데었습니다(import 하나 + 주석 넷 · 번들 0)."
    if [ -n "${4:-}" ] && isnum "${ds:-}" && isnum "${dt:-}" && [ "$((ds + dt))" -ge 1 ]; then
      say "      🔴 **곁들이 글자는 1 이상입니다** — 이미지가 통째로 비어 있지는 않습니다."
      say "         🔵 이 판의 첫 곁들이는 **export 이름**(REPAIR_CASE_RETIRED_CATEGORIES)이라"
      say "            **남는 것이 오히려 뜻밖**입니다."
      say "         🔵 올리지 말고 개발 PC 에서 다시 재세요(84-build.sh --verify) —"
      say "            검사 쪽이 틀린 것이면 **다시 구울 일이 아닙니다.**"
    else
      say "      🔴 **곁들이 글자도 0 입니다** — 옛 소스가 담긴 이미지일 수 있습니다."
      say "         🔵 다만 이 판의 곁들이는 **export·프롭 이름**이라 **멀쩡한 판에서도 0 일**"
      say "            **수 있습니다** — 곁들이 0 만으로 결함이라 단정하지 마세요."
      say "         🔵 그 두 갈래(분류 거두기 · 수리작업 빼기)는 **도구 표식**이 가립니다."
    fi
  fi
}

# 🔵 **판정에 안 쓰고 찍기만 하는 곁들이.**
#    🔴🔴 **이 판의 곁들이 넷 가운데 둘은 「번들에 표식이 없는 갈래」의 자취다** —
#       REPAIR_CASE_RETIRED_CATEGORIES(분류 다섯 거두기)와 repairSectionDropped
#       (2) 수리작업 빼기). 그 둘은 **새 리터럴을 한 글자도 안 더하는 변경**이라
#       번들에서 가릴 길이 없다. 🔵 **판정은 도구 표식(TOOLMARKS)이 한다.**
#       🔴 **여기 0 이 나와도 결함이 아니다** — 값만 남겨 다음 판이 읽게 한다
#          (71번이 TONE_COUNT 로 같은 일을 했고, 그 값은 **0** 이었다).
bundle_note() { # 1 태그 2 글자 3 사람이 부르는 말
  local v s t
  v=$("$DOCKER" run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF -- "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF -- "$M" /app/.next/static 2>/dev/null | wc -l)"' </dev/null 2>/dev/null | tr -d '\r')
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '        [%s] — server %s개 · static %s개 (🔵 **판정에 안 씀** — %s)\n' "$2" "${s:-?}" "${t:-?}" "$3"
}

# 🔴 목록 하나를 이미지 안에서 한 장씩 묻는다 — **없는 경로 하나를 함께** 묻는다.
#    🔴 set -f 로 글롭을 끈다. **이번 목록에는 괄호·대괄호가 든 경로가 둘** 있다
#       (끝의 두 장 — AS_KEY_FILES 의 주석).
# 🔴 **도구 이미지 안 .sql 기대값** — MIGS 표의 **아홉째 칸 하나만** 읽는다
#    (76-deploy.sh:2211 이 쓰던 그 방식이다 — 손으로 두 번 적지 않는다).
#    🔵 **이 판의 그 칸은 0 이다** — A/S 는 **볼륨**이 정본이라 이미지 안이 비어 있다.
#       🔴 83번은 그 칸이 **7** 이었다(그 집은 이미지가 정본) — **그대로 베끼면**
#          **멀쩡한 이미지가 ✗** 다.
#       🔴 **표에 없는 집도 0 이 된다** — 계측기(drizzle 을 안 담는다)가 그 꼴이다.
# 🔴🔴 **「도는 자리」 칸을 함께 보지 않는다.** 2026-12-08 에 여기서 다섯 집이
#    **가짜 ✗** 를 냈다 — 일곱째 칸(도는 자리)을 **다섯째 칸**(후)으로 잘못 세어
#    where 에 image 대신 28·5·1·4·11 이 들어갔고, 전부 「기대 0」으로 떨어졌다.
#    🔵 A/S 와 계측기는 원래 0 이라 **우연히 통과해** 개발 PC 의 --verify 에서도
#       안 드러났다. 🔴 **같은 사실을 두 칸에서 읽으면 또 어긋난다** — 한 칸만 읽는다.
#    🔴🔴 **이 판은 그 「우연히 통과하는」 쪽이다** — 그래서 2-ㄷ 이 **볼륨 쪽**을
#       따로 세어 받친다. 🔵 그쪽이 이 판의 진짜 판정 자리다.
img_sql_want() { # 1 저장소 열쇠
  local row
  row=$(row_by_key "$MIGS" "$1")
  if [ -z "${row:-}" ]; then printf '0'; return 0; fi
  printf '%s' "$(field "$row" 9)"
}
# 🔴 **핵심 파일 표본은 이미지마다 다르다** — 76·82-deploy.sh 의 key_files() 꼴 그대로다.
#    🔵 **이 판에는 줄이 하나뿐이다** — 다른 집의 목록은 82-deploy.sh 에 있다.
#    🔴 집마다 **담기지 않는 폴더가 달라** 한 목록을 베끼면 멀쩡한 이미지가 ✗ 가 된다.
key_files() { # 1 이미지 열쇠
  case "$1" in
    astools) printf '%s' "$AS_KEY_FILES" ;;
  esac
}
key_files_want() { # 1 이미지 열쇠
  case "$1" in
    astools) printf '%s' "$AS_KEY_FILES_WANT" ;;
  esac
}
# 🔴 **vendor/dss-ui 를 도구가 담아야 하는 집** — A/S · 휴가 · 게시판 셋뿐이다.
#    🔵 **가지를 지우지 않았다** — 그 집들이 다시 올라오는 날 열쇠만 더하면 된다.
tool_wants_vendor() { # 1 이미지 열쇠 → yes|no
  case "$1" in
    astools) printf 'yes' ;;
    *)          printf 'no' ;;
  esac
}
# 🔴 **scripts/ 를 도구가 담아야 하는 집** — 개선요청만 아니다.
tool_wants_scripts() { # 1 이미지 열쇠 → yes|no
  case "$1" in
    improvementstools) printf 'no' ;;
    *)                 printf 'yes' ;;
  esac
}

ask_files() { # 1 태그 2 목록(줄바꿈) 3 기대 수 4 사람이 부르는 말
  local v got seen probe
  v=$("$DOCKER" run --rm -e DSS_FILES="$2" -e DSS_MISS="$PROBE_MISS" --entrypoint sh "$1" -c \
    'set -f; printf "%s\n%s\n" "$DSS_FILES" "$DSS_MISS" | while IFS= read -r f; do [ -n "$f" ] || continue; if [ -f "/app/$f" ]; then echo "yes $f"; else echo "no  $f"; fi; done' </dev/null 2>/dev/null | tr -d '\r')
  printf '%s\n' "$v" | sed 's/^/          /'
  seen=$(printf '%s\n' "$v" | grep -c '^\(yes\|no \)' || true)
  got=$(printf '%s\n' "$v" | grep -c '^yes ' || true)
  probe=$(printf '%s\n' "$v" | grep -c "^no  $PROBE_MISS" || true)
  printf '        %s — 본 것 %s · 있는 것 %s (기대 %s · %s) · 없는 경로가 no 로 나왔나 %s(기대 1)\n' \
    "$4" "${seen:-0}" "${got:-0}" "$(( $3 + 1 ))" "$3" "${probe:-0}"
  if [ "${probe:-0}" != "1" ]; then
    bad "**없는 경로가 no 로 안 나왔다** — 「무조건 yes」인 검사다. 위 yes 도 못 믿는다"
  elif [ "${seen:-0}" = "$(( $3 + 1 ))" ] && [ "${got:-0}" = "$3" ]; then
    ok "$4 ${3}장이 다 담겼다 (표본이 비지 않았다)"
  else
    bad "$4 — 본 것 ${seen:-0} · 있는 것 ${got:-0} 다 — $3 을 기대했다"
    say "      🔴 본 것이 모자라면 **목록을 넘기는 길이 끊긴 것**(글롭 함정)이고,"
    say "         있는 것만 모자라면 **옛 소스가 담긴 이미지**입니다."
  fi
}

preload_inside() {
  step "🔎 들여온 이미지 **안**을 센다 — 겉이 아니라 결과"
  say "🔴 「실었다」와 「쓸 만한 이미지다」는 다른 말입니다."
  # 🔴 **몇 개를 실제로 봤는지 센다.** 고리가 한 바퀴만 돌고 끝나도 ✗ 0 으로
  #    통과할 수 있다. 🔴 **이 판은 앱 하나 · 도구 하나라 그 관문이 다시 약해진다**
  #    (한 바퀴와 끊긴 것이 같은 수다). 🔵 그 자리는 **도구 표식 넷 · 짝 파일 아홉 ·
  #    핵심 파일 열둘 · 지운 파일 둘 · 번들 표식 서른다섯**이 대신 받친다.
  PRE_APP_SEEN=0; PRE_TOOL_SEEN=0
  # ── 앱 하나
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); NEW=$(field "$r" 4); NAME=$(field "$r" 8)
    PRE_APP_SEEN=$((PRE_APP_SEEN+1))
    printf '\n    ── %s  %s (앱 · **번들**)\n' "$NAME" "$NEW"
    if ! "$DOCKER" image inspect "$NEW" >/dev/null 2>&1; then bad "$NAME — $NEW 가 안 실렸다"; continue; fi
    v=$(dock "$NEW" -c "test -f /app/server.js && echo yes || echo no")
    printf '        /app/server.js: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME runner 스테이지가 맞다" \
      || bad "$NAME 에 /app/server.js 가 없다 — runner 가 아닌 것을 구웠다"
    # 🔴🔴 **public/ 의 기대값이 집마다 다르다**(PUBLIC_WANT 의 주석).
    #    🔵 **A/S 는 차 있는 집**이다(9개). 🔴 83번의 값(판정 최솟값 0)을 그대로 두면
    #    **빈 public 이 그냥 통과한다**. 🔴 거꾸로 휴가·재고에 9 를 들이대면
    #    **멀쩡한 이미지가 ✗** 다(62번의 가짜 ✗ · 69번이 고쳤다) — 넷째 칸이 그 둘을 가른다.
    #    🔵 **「폴더가 아예 없어야」 하는 가지(PW=no)도 지우지 않았다** — 승인함이 그런 집이다.
    PR=$(row_by_key "$PUBLIC_WANT" "$K"); PW=$(field "$PR" 2); PNW=$(field "$PR" 3); PMIN=$(field "$PR" 4)
    v=$(dock "$NEW" -c 'if [ -d /app/public ]; then printf "yes %s\n" "$(ls -1 /app/public 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    pst=$(printf '%s' "$v" | awk '{print $1}'); pn=$(printf '%s' "$v" | awk '{print $2}')
    printf '        /app/public: %s (파일 %s개 · 기대 %s · 참고 %s개 · 판정 최솟값 %s)\n' \
      "${pst:-못 읽음}" "${pn:-?}" "${PW:-?}" "${PNW:-?}" "${PMIN:-?}"
    if [ -z "${PW:-}" ]; then
      bad "$NAME — PUBLIC_WANT 표에 [$K] 줄이 **없다**. 기대값이 빈 글자가 되어 아무것도 안 잰다"
      say "      🔴 77번이 휴가 줄을 빠뜨려 **가짜 ✗** 를 낸 자리가 바로 이것입니다."
    elif [ "${pst:-}" != "${PW:-}" ]; then
      bad "$NAME 의 /app/public 이 ${pst:-못 읽음} 다 — ${PW:-?} 를 기대했다"
      say "      🔵 있어야 할 집에 없으면 정적 파일이 404 가 되고 COPY 가 멈춘 것입니다."
      say "      🔵 없어야 할 집에 생겼으면 그 집 Dockerfile 이 바뀐 것입니다."
    elif [ "${PW:-}" = "no" ]; then
      ok "$NAME public/ 이 **아예 없다** (🔴 **그 집은 없는 것이 정상**입니다)"
      say "      🔵 승인함이 그런 집입니다 — 🔴 **A/S 는 여기로 오면 안 됩니다**(PUBLIC_WANT 가 yes)."
    elif [ "${pn:-0}" -ge "${PMIN:-1}" ] 2>/dev/null; then
      if [ "${PMIN:-1}" = "0" ]; then
        ok "$NAME public/ 폴더가 있다 (${pn}개 — 🔵 **이 집은 비어 보이는 것이 정상**입니다)"
        say "      🔵 .gitkeep 한 장뿐이고 ls -1 은 숨은 파일을 안 셉니다 — A/S 의 9개를"
        say "         여기 들이대면 **가짜 ✗** 가 납니다(69-deploy.sh 의 그 자리)."
      else
        ok "$NAME public/ 이 담겼다 (${pn}개 · 참고 ${PNW:-?}개)"
      fi
    else
      bad "$NAME public/ 은 있는데 파일이 ${pn:-?}개다 — ${PMIN:-1}개 이상(참고 ${PNW:-?})을 기대했다"
    fi
    # 🔴 **표식을 APPMARKS 표에서 그 집 것만 꺼내 돈다** — 집마다 다르다.
    #    🔵 이 판은 기능 6 + 뒷걸음 29 + 곁들이 4 이고, **집마다 판정에 쓰는 수**는
    #       MARKS_JUDGE 표가 들고 있다(A/S 35).
    SIDE=$(rows_of "$APPMARKS" | while IFS='|' read -r R KD M N; do
             [ "$R" = "$K" ] && [ "$KD" = "side" ] && printf '%s\n' "$M"; done | head -1)
    MKRAN=0
    while IFS='|' read -r R KD M N; do
      [ -n "${R:-}" ] || continue
      [ "$R" = "$K" ] || continue
      case "$KD" in
        feature) MKRAN=$((MKRAN+1)); bundle_mark "$NEW" "$M" "$NAME 번들에 **이번 판의 글자**가 있다 ($N)" "${SIDE:-}" ;;
        keep)    MKRAN=$((MKRAN+1)); bundle_mark "$NEW" "$M" "$NAME 에 **지난 판이 올린 글자**가 그대로 있다 ($N)" ;;
        side)    bundle_note "$NEW" "$M" "$N" ;;
      esac
    done <<ENDBM
$(rows_of "$APPMARKS")
ENDBM
    # 🔴 **집마다 기대 수가 다르다** — 한 수로 뭉뚱그리면 집이 늘었을 때 거의 다 ✗ 다.
    #    🔴🔴 **81번은 여기가 「as 면 AS_MARKS_WANT, 아니면 0」이었다** — 집이 늘면
    #       그 줄을 함께 고쳐야 하고, 안 고치면 **기대 0** 이 되어 **아무것도 안 재는**
    #       **✓** 가 된다. 🔵 76·82-deploy.sh 처럼 **표에서 꺼낸다.**
    MKWANT=$(field "$(row_by_key "$MARKS_JUDGE" "$K")" 2)
    printf '        이 집에서 **판정에 쓴 표식** %s개 (기대 %s)\n' "$MKRAN" "${MKWANT:-?}"
    if [ -z "${MKWANT:-}" ]; then
      bad "$NAME — MARKS_JUDGE 표에 [$K] 줄이 **없다**. 기대값이 빈 글자가 되어 아무것도 안 잰다"
    elif [ "$MKRAN" = "$MKWANT" ]; then
      ok "$NAME 번들 표식 ${MKWANT}개를 다 돌았다 (표본이 비지 않았다)"
      say "      🔴🔴 **기능 표식 여섯 가운데 다섯이 한글입니다**(83번은 반대였습니다)."
      say "         ASCII 는 [OUTGOING_INSPECTION] 하나뿐이고 뒷걸음에도 한글이 열일곱입니다."
      say "      🔴 **한글만 한꺼번에 0 이면 1-ㅂ 절부터 보세요** — 그때는 이미지가 아니라"
      say "         검사가 깨진 것입니다(ASCII 쪽이 ✓ 인 것이 그 증거입니다)."
      say "      🔵 **곁들이 넷 가운데 둘은 「번들에 표식이 없는 갈래」의 자취**입니다 —"
      say "         0 이어도 결함이 아니고, 그 둘은 **도구 표식**이 가립니다."
      say "      🔵 위 **곁들이**의 수를 **다음 판이 이 로그에서 읽습니다.**"
    else
      bad "$NAME 번들 표식을 ${MKRAN}개만 돌았다 — ${MKWANT}개를 기대했다. APPMARKS 표가 깨졌다"
    fi
  done <<ENDPRE1
$(rows_of "$SITES")
ENDPRE1
  # ── 도구 하나
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); NEW=$(field "$r" 3); NAME=$(field "$r" 6)
    PRE_TOOL_SEEN=$((PRE_TOOL_SEEN+1))
    printf '\n    ── %s  %s (도구 · **소스가 글자 그대로**)\n' "$NAME" "$NEW"
    if ! "$DOCKER" image inspect "$NEW" >/dev/null 2>&1; then bad "$NAME — $NEW 가 안 실렸다"; continue; fi
    v=$(dock "$NEW" -c "test -f /app/package.json && echo yes || echo no")
    printf '        /app/package.json: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME tools 스테이지가 맞다" \
      || bad "$NAME 에 /app/package.json 이 없다 — **runner 를 구웠다**(--target tools 를 빠뜨렸다)"
    v=$(dock "$NEW" -c "test -d /app/node_modules/tsx && echo yes || echo no")
    printf '        /app/node_modules/tsx: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME 에 tsx 가 있다" \
      || bad "$NAME 에 tsx 가 없다 — tsx 로 도는 도구가 그 자리에서 죽는다"
    v=$(dock "$NEW" -c "test -d /app/node_modules/drizzle-kit && echo yes || echo no")
    printf '        /app/node_modules/drizzle-kit: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME 에 drizzle-kit 이 있다" \
      || bad "$NAME 에 drizzle-kit 이 없다 — **db:migrate 가 그 자리에서 죽는다**"
    # 🔴🔴 **도구 표식이 넷이라 고리로 돈다** — 71번은 row_by_key 로 **한 줄만**
    #    꺼냈다. 그 함수는 맞는 줄을 **이어 붙여** 돌려주므로 여러 줄이면 글자가
    #    통째로 깨진다. 🔴 **몇 개를 돌았는지 끝에서 단언한다.**
    #    🔴🔴 **그 넷 가운데 둘은 번들에 표식이 없는 갈래다** — 고리가 한 바퀴만
    #       돌면 「분류 다섯 거두기」와 「2) 수리작업 빼기」가 **아무 검사도 안 받는다.**
    #    🔴🔴 **칸을 다섯으로 읽는다**(열쇠|표식|파일|기준|지금). 🔵 82-deploy.sh 는
    #       **넷으로** 읽어 마지막 변수에 「0|2」가 통째로 들어갔고, 그래서 줄 수
    #       맞대기가 **늘 ⚠️** 였다[2026-12-09 실측]. 🔴 그 자리를 고쳤다.
    #    🔵 경로를 상대로 넘기고 /app/ 를 컨테이너 안에서 붙인다.
    #    🔵 yes/no 가 아니라 **센 줄 수**를 받는다 — 0 과 「못 읽음」을 가른다.
    TMRAN=0
    while IFS='|' read -r TK TMK TMF TMWAS TMW; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$K" ] || continue
      TMRAN=$((TMRAN+1))
      v=$("$DOCKER" run --rm -e M="$TMK" -e F="$TMF" --entrypoint sh "$NEW" -c \
        'p="/app/$F"; if [ -f "$p" ]; then printf "hit %s\n" "$(grep -cF -- "$M" "$p")"; else printf "missing 0\n"; fi' </dev/null 2>/dev/null | tr -d '\r')
      tst=$(printf '%s' "$v" | awk '{print $1}'); tn=$(printf '%s' "$v" | awk '{print $2}')
      printf '        도구 표식 [%s] in %s — 파일 %s · 그 글자 %s줄 (기대 hit · %s)\n' \
        "$TMK" "$TMF" "${tst:-못 읽음}" "${tn:-?}" "${TMW:-1}"
      if [ "${tst:-}" = "hit" ] && [ "${tn:-0}" -ge 1 ] 2>/dev/null; then
        ok "$NAME — **그 갈래의 코드가 담겼다** (${tn}줄)"
        [ "${tn}" = "${TMW:-1}" ] || hm "그 글자가 ${tn}줄입니다 — ${TMW:-1} 을 기대했습니다. 사람이 보세요"
      elif [ "${tst:-}" = "hit" ]; then
        bad "$NAME 에 그 글자가 **0줄**이다 — **옛 소스가 담긴 이미지다**"
      elif [ "${tst:-}" = "missing" ]; then
        bad "$NAME 에 그 파일 자체가 없다 — src/ 가 온전히 안 담겼다"
      else
        bad "$NAME 의 표식을 못 읽었다 (받은 값 [${v:-}])"
      fi
    done <<ENDTMIMG
$(rows_of "$TOOLMARKS")
ENDTMIMG
    TMW=$(field "$(row_by_key "$TOOLMARKS_PER" "$K")" 2)
    printf '        이 이미지에서 돈 도구 표식 %s개 (기대 %s)\n' "$TMRAN" "${TMW:-?}"
    if [ -z "${TMW:-}" ]; then
      bad "$NAME — TOOLMARKS_PER 표에 [$K] 줄이 **없다**. 기대값이 빈 글자가 되어 아무것도 안 잰다"
    elif [ "$TMRAN" = "$TMW" ]; then
      ok "도구 표식 ${TMW}개를 다 돌았다 (갈래 넷을 다 가렸다)"
      say "      🔴 **넷이 서로 다른 갈래입니다** — 인수·출하 가름(quote-labor-cost.ts) ·"
      say "         🔴 **분류 다섯 거두기**(attachment-category.ts) ·"
      say "         🔴 **2) 수리작업 빼기**(matcher-quote-template.ts) ·"
      say "         탐색기형 폴더 고르기(ShareDocFolderPickerDialog.tsx)."
      say "         🔴 **가운데 둘은 번들에 표식이 없어 여기가 유일한 판정 자리**입니다."
      say "         한쪽만 ✓ 면 **반쪽만 담긴 판**입니다."
    else
      bad "도구 표식을 ${TMRAN}개만 돌았다 — ${TMW}개를 기대했다. **한 갈래가 아무 검사도 안 받았다**"
    fi
    # ── 🔴 **집마다 갈리는 자리 넷을 여기서 한꺼번에 잰다**(표에서 꺼낸다):
    #       핵심 파일 목록 · /app/drizzle 안 .sql · vendor/dss-ui · scripts/
    RKT=$(repo_key_of "$K")
    KF=$(key_files "$K"); KFW=$(key_files_want "$K")
    if [ -z "${KF:-}" ] || [ -z "${KFW:-}" ]; then
      bad "$NAME — key_files() 에 [$K] 가 **없다**. 그 이미지가 핵심 파일 검사를 **한 번도 안 받는다**"
    else
      ask_files "$NEW" "$KF" "$KFW" "$NAME 의 핵심 파일"
      say "      🔵 **끝 둘의 대괄호·괄호가 그 자체로 글롭 잣대**입니다 — 목록을 넘기는"
      say "         길이 끊기면 그 줄이 **먼저 no 로** 떨어져 「옛 소스가 담겼다」와 갈립니다."
      say "      🔵 **vendor/dss-core 의 파일이 한 줄 들어 있습니다** — 이번 판이 그 안을"
      say "         움직였고, 그 줄이 「서브모듈이 담겼는가」를 [ -f ] 로 묻는 자리입니다."
      say "      🔴 **drizzle/ 의 .sql 은 이 목록에 없습니다** — A/S tools 는 그 폴더를 안 담습니다."
    fi
    # 🔴🔴 **/app/drizzle 안 .sql — 집마다 정반대다**(A/S·계측기 0장 ↔ 휴가 7장 ↔ 재고 28장).
    W=$(img_sql_want "$RKT")
    n=$(dock "$NEW" -c "ls $IMG_MIGDIR/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
    if [ "${W:-0}" = "0" ]; then
      printf '        %s 안 .sql: %s장 (🔴 **기대 0** — 이 집은 이미지가 정본이 아니다)\n' "$IMG_MIGDIR" "${n:-?}"
      if isnum "${n:-}" && [ "${n:-1}" = "0" ]; then
        ok "$NAME 은 drizzle/ 이 **비어 있다** (🔵 A/S 는 볼륨이 정본이다 — 그것이 맞다)"
        say "      🔴🔴 **그래서 이 판의 목숨은 이 줄이 아니라 「묶음」입니다**(3-ㄴ · 6-ㄷ)."
        say "         🔵 83번에서는 여기가 목숨이었습니다(그 집은 이미지가 정본)."
      else
        bad "$NAME 안에 .sql 이 ${n:-?}장 있다 — 볼륨과 이미지 중 어느 것이 도는지 못 가른다"
        doubt
      fi
    else
      j=$(dock "$NEW" -c "grep -o '\"idx\"' $IMG_MIGDIR/meta/_journal.json 2>/dev/null | wc -l"); j=$(printf '%s' "$j" | tr -d ' ')
      printf '        %s 안 .sql: %s장 · idx %s개 (기대 %s · %s — 🔴🔴 **이미지가 정본이다**)\n' \
        "$IMG_MIGDIR" "${n:-?}" "${j:-?}" "$W" "$W"
      if [ "${n:-x}" = "$W" ] && [ "${j:-x}" = "$W" ]; then
        ok "$NAME 안에 마이그레이션 ${W}장이 구워졌다 (목록도 ${W}개다)"
        say "      🔴🔴 **그 집에서는 이 줄이 배포의 목숨입니다** — 수가 옛 도구면"
        say "         --migrate 가 **0건으로 조용히 끝나고** 겉으로는 성공으로 보입니다."
        say "      🔴 **A/S 는 여기가 0장이어야 합니다**(볼륨이 정본) — 한 잣대로 뭉뚱그리면"
        say "         둘 중 하나가 반드시 가짜 ✗ 입니다."
      else
        bad "$NAME 안이 .sql ${n:-?} · idx ${j:-?} 다 — ${W} 를 기대했다"
        say "      🔴 .dockerignore 가 drizzle/ 을 막으면 **빈 폴더가 담기고** 적용이 0건으로"
        say "         조용히 끝납니다."
        doubt
      fi
      # 🔴🔴 **이번 판이 올리는 장이 짝으로 있는가** — 🔵 **A/S 는 이 가지에 안 온다**
      #    (W 가 0 이라 위쪽 가지로 간다). 🔴 **그래도 절을 지우지 않았다** —
      #    이미지가 정본인 집이 다시 올라오는 날 그대로 돈다.
      NS=0; NSEEN=0
      for t in $AS_VOL_NEW; do
        NSEEN=$((NSEEN+1))
        a=$(dock "$NEW" -c "ls $IMG_MIGDIR/${t}_*.sql 2>/dev/null | wc -l"); a=$(printf '%s' "$a" | tr -d ' ')
        b=$(dock "$NEW" -c "ls $IMG_MIGDIR/meta/${t}_snapshot.json 2>/dev/null | wc -l"); b=$(printf '%s' "$b" | tr -d ' ')
        printf '        이미지 안의 %-6s .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-0}" "${b:-0}"
        [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && NS=$((NS+1))
      done
      say "        본 장 ${NSEEN} · 짝으로 있는 장 ${NS} (기대 $AS_VOL_NEW_WANT · $AS_VOL_NEW_WANT)"
      [ "$NSEEN" = "$AS_VOL_NEW_WANT" ] && [ "$NS" = "$AS_VOL_NEW_WANT" ] \
        && ok "**이번 판이 올릴 ${AS_VOL_NEW_WANT}장이 이미지 안에 짝으로 있다**" \
        || { bad "본 장 ${NSEEN} · 짝으로 있는 장 ${NS} 다 — ${AS_VOL_NEW_WANT} 을 기대했다"; doubt; }
    fi
    # 🔴🔴 **vendor/dss-ui — 담아야 하는 집이 셋뿐이다**(A/S·휴가·게시판)
    VW=$(tool_wants_vendor "$K")
    v=$(dock "$NEW" -c 'if [ -d /app/vendor/dss-ui/src ]; then printf "yes %s\n" "$(ls -1 /app/vendor/dss-ui/src 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    vst=$(printf '%s' "$v" | awk '{print $1}'); vn=$(printf '%s' "$v" | awk '{print $2}')
    printf '        /app/vendor/dss-ui/src: %s (파일 %s개 · 기대 %s)\n' "${vst:-못 읽음}" "${vn:-?}" "$VW"
    if [ "$VW" = "yes" ]; then
      if [ "${vst:-}" = "yes" ] && [ "${vn:-0}" -ge 1 ] 2>/dev/null; then
        ok "$NAME 에 @dss/ui 가 담겼다 (src 가 그것을 import 한다)"
      else
        bad "$NAME 에 vendor/dss-ui 가 **없다** — Cannot find module 이 난다"
      fi
    else
      if [ "${vst:-}" = "no" ]; then
        ok "$NAME 은 vendor 를 **안 담았다** (🔴 **그 집은 없는 것이 정상**이다)"
      else
        hm "$NAME 에 vendor 가 담겼습니다 — 그 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요"
      fi
    fi
    # 🔴 **scripts/ — 개선요청만 안 담는다**
    SW=$(tool_wants_scripts "$K")
    v=$(dock "$NEW" -c 'if [ -d /app/scripts ]; then printf "yes %s\n" "$(ls -1 /app/scripts 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    sst=$(printf '%s' "$v" | awk '{print $1}'); sn=$(printf '%s' "$v" | awk '{print $2}')
    printf '        /app/scripts: %s (파일 %s개 · 기대 %s)\n' "${sst:-못 읽음}" "${sn:-?}" "$SW"
    if [ "$SW" = "yes" ]; then
      if [ "${sst:-}" = "yes" ] && [ "${sn:-0}" -ge 1 ] 2>/dev/null; then
        ok "$NAME 에 scripts/ 가 담겼다 (${sn}개)"
        say "      🔵 **A/S 의 시험 목록 파일 넷이 거기 있습니다**(scripts/test-lists/*.txt)."
        say "         🔵 **db:preflight 가 부르는 check-pending-migrations.ts 도 거기입니다.**"
      else
        bad "$NAME 에 scripts/ 가 **없다** — 그 안에서 도는 도구 명령이 Missing script 로 죽는다"
      fi
    else
      if [ "${sst:-}" = "no" ]; then
        ok "$NAME 은 scripts/ 를 **안 담았다** (🔴 **개선요청만 그렇다**)"
      else
        hm "$NAME 에 scripts/ 가 담겼습니다 — 그 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요"
      fi
    fi
    # ── 🔴🔴 **이번 판이 가져오는 새 파일 아홉이 다 담겼는가**
    #    🔵 82-deploy.sh 에는 이 자리가 없었다(짝 파일 표를 build 쪽에만 두었다).
    #    🔴 **빠지면 화면이 import 에서 죽는다.**
    #    🔴🔴 **drizzle/ 두 장은 여기 없다** — A/S tools 가 그 폴더를 안 담는다.
    #       🔵 83번에는 그 둘이 이 표 안에 있었다(그 집은 이미지가 정본).
    #       🔵 이 판에서 그 둘을 재는 자리는 **3-ㄴ(묶음)과 2-ㄷ(볼륨)**이다.
    TP_SEEN=0; TP_OK=0
    while IFS='|' read -r TK PF; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$K" ] || continue
      TP_SEEN=$((TP_SEEN+1))
      v=$("$DOCKER" run --rm -e F="$PF" --entrypoint sh "$NEW" -c \
        'set -f; if [ -f "/app/$F" ]; then echo yes; else echo no; fi' </dev/null 2>/dev/null | tr -d '\r')
      printf '        새 파일 [%s] %s (기대 yes)\n' "$PF" "${v:-못 읽음}"
      if [ "${v:-}" = "yes" ]; then TP_OK=$((TP_OK+1))
      else bad "$NAME 에 $PF 이 **없다** — 새 코드가 안 담겼다"; fi
    done <<ENDTP
$(rows_of "$TOOLMARK_PAIRS")
ENDTP
    printf '        새 파일 %s / %s 장\n' "$TP_OK" "$TOOLMARK_PAIRS_WANT"
    [ "$TP_SEEN" = "$TOOLMARK_PAIRS_WANT" ] && [ "$TP_OK" = "$TOOLMARK_PAIRS_WANT" ] \
      && ok "$NAME 에 이번 판의 새 파일 ${TOOLMARK_PAIRS_WANT}장이 다 담겼다" \
      || { bad "본 것 ${TP_SEEN} · 있는 것 ${TP_OK} 다 — ${TOOLMARK_PAIRS_WANT} 을 기대했다"; doubt; }
    # ── 🔴🔴 **지운 파일이 이미지에서도 사라졌는가** — 이번 판은 2장이라 두 바퀴 돈다.
    #    🔵 83번에서는 0장이라 **0바퀴**였다 — 절을 그대로 두고 줄만 넣었다.
    #    🔴 **작업본에서 없어진 것과 「이미지에 없는 것」은 다른 질문이다** — 옛 소스를
    #       구우면 작업본은 깨끗한데 이미지에만 남는다.
    TGI_SEEN=0; TGI_OK=0
    while IFS='|' read -r TK GF RF; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$K" ] || continue
      TGI_SEEN=$((TGI_SEEN+1))
      v=$("$DOCKER" run --rm -e G="$GF" -e R="$RF" --entrypoint sh "$NEW" -c \
        'set -f; a=no; b=no; [ -f "/app/$G" ] && a=yes; [ -f "/app/$R" ] && b=yes; printf "%s %s\n" "$a" "$b"' </dev/null 2>/dev/null | tr -d '\r')
      ga=$(printf '%s' "$v" | awk '{print $1}'); gb=$(printf '%s' "$v" | awk '{print $2}')
      printf '        지운 것 [%s] %s (기대 no) · 대신 선 것 [%s] %s (기대 yes)\n' \
        "$GF" "${ga:-못 읽음}" "$RF" "${gb:-못 읽음}"
      if [ "${ga:-}" = "no" ] && [ "${gb:-}" = "yes" ]; then TGI_OK=$((TGI_OK+1))
      elif [ "${ga:-}" = "yes" ]; then
        bad "$GF 이 **이미지에 아직 있다** — 옛 소스를 구웠다. 올리지 마세요"
      else
        bad "$RF 이 **이미지에 없다** — 지운 자리를 대신할 파일이 안 담겼다"
      fi
    done <<ENDTGI
$(rows_of "$TOOLMARK_GONE")
ENDTGI
    printf '        지운 파일 검사 %s개 (기대 %s) · 맞는 것 %s\n' "$TGI_SEEN" "$TOOLMARK_GONE_WANT" "$TGI_OK"
    [ "$TGI_SEEN" = "$TOOLMARK_GONE_WANT" ] && [ "$TGI_OK" = "$TOOLMARK_GONE_WANT" ] \
      && ok "지운 파일 고리가 ${TOOLMARK_GONE_WANT}바퀴 돌았다 (이미지에서도 둘 다 사라졌다)" \
      || bad "본 것 ${TGI_SEEN} · 맞는 것 ${TGI_OK} 다 — ${TOOLMARK_GONE_WANT} 을 기대했다"
    # 🔵 **/templates 는 여기서 안 잰다** — 그것은 **운영 볼륨**이라 4-ㄴ 이 본다.
    # 🔵 **계측기 전용 자리(drizzle.config.ts 가 없어야 한다)는 없다** — 그 집은
    #    이번에 안 올라간다(82-deploy.sh 의 meterstools 가지).
  done <<ENDPRE2
$(rows_of "$TOOLS")
ENDPRE2
  # 🔴 **표본이 비어서 공짜로 통과하지 않게** 한다.
  say ""
  printf '    본 앱 %s / %s · 본 도구 %s / %s\n' "$PRE_APP_SEEN" "$SITES_WANT" "$PRE_TOOL_SEEN" "$TOOLS_WANT"
  [ "$PRE_APP_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}개의 안을 다 봤다" \
    || bad "앱을 ${PRE_APP_SEEN}개만 봤다 — ${SITES_WANT}개를 기대했다. **고리가 안 돌았다**"
  [ "$PRE_TOOL_SEEN" = "$TOOLS_WANT" ] && ok "도구 ${TOOLS_WANT}개의 안을 다 봤다" \
    || bad "도구를 ${PRE_TOOL_SEEN}개만 봤다 — ${TOOLS_WANT}개를 기대했다. **고리가 안 돌았다**"
}

# ══════════════════════════════════════════════════════════════════════
# ── 5. --preload : tar 둘을 들여놓는다 ───────────────────────────────
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--preload" ]; then
  step "5. --preload — tar 둘을 싣는다 (🔴 **아직 안 갈아 끼운다**)"
  say "🔵 쓰는 것: NAS 의 도커 이미지 저장소뿐입니다. compose 도 DB 도 **볼륨도** 안 건드립니다."
  say "🔴🔴 **묶음은 여기서 안 풉니다** — --migrate 가 place_migs 로 풉니다."
  say "   🔵 3-ㄴ 이 **그 묶음이 왔는지와 안이 몇 장인지**는 이미 값으로 쟀습니다."
  say "   🔴 **새 .sql 한 장(0136)은 도구 이미지 안에 없습니다** — A/S 는 볼륨이 정본입니다."
  LOADED=0; LOADFAIL=0; LOAD_SEEN=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    T=$(field "$r" 1)
    LOAD_SEEN=$((LOAD_SEEN+1))
    TAG=$(tar2tag "$T")
    if [ -z "${TAG:-}" ]; then bad "$T 의 태그를 모른다 — tar2tag 에 적혀 있지 않다"; LOADFAIL=$((LOADFAIL+1)); continue; fi
    if "$DOCKER" image inspect "$TAG" >/dev/null 2>&1; then
      ok "$TAG 가 이미 실려 있다 (건너뛴다)"; LOADED=$((LOADED+1)); continue
    fi
    printf '    싣는 중 %s → %s\n' "$T" "$TAG"
    # 🔵 docker load -i <파일> 은 **파일 입력**이라 고리 결함과 무관하다.
    if "$DOCKER" load -i "$IMGD/$T" >/dev/null 2>&1; then
      if "$DOCKER" image inspect "$TAG" >/dev/null 2>&1; then
        ok "$TAG 를 실었다"; LOADED=$((LOADED+1))
      else
        bad "$T 를 실었는데 $TAG 가 안 생겼다 — **tar 안의 태그가 다르다**"; LOADFAIL=$((LOADFAIL+1))
      fi
    else
      bad "$T 를 못 실었다"; LOADFAIL=$((LOADFAIL+1))
    fi
  done <<ENDLOAD
$(rows_of "$TARS")
ENDLOAD
  printf '\n  실은 것 %s / %s · 실패 %s (본 줄 %s)\n' "$LOADED" "$TARS_WANT" "$LOADFAIL" "$LOAD_SEEN"
  [ "$LOAD_SEEN" = "$TARS_WANT" ] && ok "tar ${TARS_WANT}개를 다 봤다" \
    || bad "tar 을 ${LOAD_SEEN}개만 봤다 — TARS 표가 깨졌다"
  if [ "$LOADFAIL" != "0" ]; then stop "싣기에 실패한 것이 ${LOADFAIL}개 있습니다. **compose 는 안 건드렸습니다.**"; fi
  preload_inside
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  if [ "$FAIL" != "0" ]; then
    stop "이미지 안에 ✗ 가 ${FAIL}개 있습니다 — **compose 는 안 건드렸습니다.**"
  fi
  printf '\n%s\n' "✅ 둘을 다 실었고 안도 온전합니다. **아직 아무것도 안 갈아 끼웠습니다.**"
  printf '%s\n' "   다음: --check 로 다시 재고 → --migrate (🔴🔴 **DB 가 바뀌고 자료를 덮어씁니다**)"
  printf '%s\n' "   🔴🔴 **--migrate 가 묶음을 볼륨에 풉니다** — 그 전에 묶음이 $INCOMING 에"
  printf '%s\n' "      와 있어야 합니다(3-ㄴ 이 값으로 쟀습니다)."
  printf '%s\n' "   🔴 **--check 의 8절 숫자를 보고** --migrate 로 갈지 정하세요."
  exit 0
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 덤프 · compose 사본 ═══════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════
#   🔵 **하나가 뜬다**(82번은 일곱 · 81·83번은 하나였다). **올라가는 집이 하나**다.
#   🔴🔴 **이 판은 DB 를 실제로 바꾸고, 83번과 달리 자료를 덮어쓴다.**
#      🔴 --rollback 은 **앱만** 되돌린다 — 칸과 enum 값은 DB 에 남고,
#         🔴🔴 **공수시간과 옛 견적서의 체크는 되돌아가지 않는다.**
#      🔴 **그것을 정말 되돌려야 하는 날 쓸 것이 이 덤프뿐이다.**
#   🔴 **안 올라가는 집의 덤프는 안 뜬다** — 그 집들의 DB 는 한 글자도 안 바뀌므로
#      되돌릴 일이 없다. 🔵 2-ㄱ-2 가 **그 여섯이 그대로인지**를 값으로 본다.
#      🔴 **그 집들이 다시 올라가는 판에서는 82-deploy.sh 의 DUMPS 일곱 줄을 되살려라.**
#   🔵 **PO 의 덤프를 따로 안 뜬다** — 그 집은 **같은 dss_as** 를 쓴다(아래 한 줄이 곧 그것이다).
#   🔴 **고리 꼴로 적었다**(62번의 make_dumps 꼴) — 집이 늘면 줄만 더한다.
#      🔵 **못 뜨면 멈춘다** — 되돌릴 길부터 만드는 자리다.
DUMPS='
dss-pg-app|dss_as|A/S관리
'
DUMPS_WANT=1
make_dump() {
  mkdir -p "$BKDB" 2>/dev/null; chmod 777 "$BKDB" 2>/dev/null
  say "🔵 덤프 자리: $BKDB (🔴 받을 폴더는 777 이어야 scp·컨테이너가 쓸 수 있습니다)"
  DUMP_N=0; DUMP_SEEN=0
  while IFS='|' read -r DBOX DNAME DLABEL; do
    [ -n "${DBOX:-}" ] || continue
    DUMP_SEEN=$((DUMP_SEEN+1))
    f="$BKDB/$DNAME-$DUMP_VER-$STAMP.dump"
    printf '    뜨는 중 %s (%s) …\n' "$DNAME" "$DLABEL"
    # 🔵 pg_dump 도 stdin 을 안 읽는다 — -i 를 떼고 </dev/null 을 붙인다.
    #    🔴 **고리 안이라 더 중요하다** — stdin 을 빨아들이면 고리가 한 바퀴만 돈다.
    if "$DOCKER" exec "$DBOX" sh -c "pg_dump -U \"\$POSTGRES_USER\" -d $DNAME -Fc" </dev/null > "$f" 2>/dev/null; then
      sz=$(stat -c %s "$f" 2>/dev/null)
      if isnum "${sz:-}" && [ "${sz:-0}" -gt 1000 ]; then
        ok "$DNAME 덤프 ${sz}바이트 — $f"; DUMP_N=$((DUMP_N+1))
      else
        bad "$DNAME 덤프가 ${sz:-0}바이트다 — **쓸 수 없는 덤프다**"
      fi
    else
      bad "$DNAME 덤프를 못 떴다 — $DBOX 가 도는지 보세요"
    fi
  done <<ENDDUMP
$(rows_of "$DUMPS")
ENDDUMP
  printf '  뜬 덤프 %s / %s (본 줄 %s)\n' "$DUMP_N" "$DUMPS_WANT" "$DUMP_SEEN"
  if [ "$DUMP_SEEN" != "$DUMPS_WANT" ]; then
    bad "덤프 표를 ${DUMP_SEEN}줄만 돌았다 — ${DUMPS_WANT}줄을 기대했다. **고리가 안 돌았다**"
    return 1
  fi
  [ "$DUMP_N" = "$DUMPS_WANT" ] || return 1
  ok "되돌릴 길이 있다 (🔴 **이 판에서는 이것이 유일한 되돌리기다** — 자료를 덮어쓴다)"
  return 0
}

backup_compose() {
  mkdir -p "$D/backups" 2>/dev/null
  if cp -a "$CF" "$BK"; then ok "compose 사본을 떴다 — $BK"
  else stop "compose 사본을 못 떴다 — **아무것도 안 바꿨습니다.**"; fi
}

# ══════════════════════════════════════════════════════════════════════
# ══ 🔴🔴 **place_migs() — 묶음을 볼륨에 푼다** (83번에서 되살렸다) ════
# ══════════════════════════════════════════════════════════════════════
#   🔴 82·77·71-deploy.sh 의 그 함수를 **글자 그대로 가져와** 값만 고쳤다 —
#      incoming 의 묶음을 풀어 /volume1/dss/as-migrations 볼륨에
#      **통째로 갈아 끼우는** 함수다.
#   🔵 83-deploy.sh 에는 이 함수가 없었다(휴가에는 그 개념이 없다).
#   🔴🔴 **한 벌로 함께 있어야 한다**: MIGDIR·MIGTAR 변수 · 이 함수 ·
#      3-ㄴ 의 묶음 절 · --migrate 의 6-ㄷ. 🔴 하나만 되살리면 **묶음을 풀고도**
#      **볼륨을 한 번도 안 세게** 된다.
#   🔵 **「0건이면 읽기만 하고 돌아서는」 맨 앞 관문을 지우지 않았다** — 이 판은
#      1건이라 그 가지를 안 타지만, 0건인 판이 다시 올 때 그대로 돈다.
#   🔴 **옛 묶음을 풀지 않는다** — 이름이 같아서 **md5 로 먼저 가른다.**
#   🔴 **푼 뒤에 볼륨을 다시 센다** — 「풀었다」와 「볼륨이 그렇게 됐다」는 다른 말이다.
place_migs() {
  local U B s j t n a b m5
  # ── 🔵 **0건이면 읽기만 하고 돌아선다**(75-deploy.sh 에서 글자 그대로)
  if [ "$AS_VOL_NEW_WANT" = "0" ]; then
    s=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
    j=$(grep -o '"idx"' "$MIGDIR/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
    printf '    볼륨(읽기만) — .sql %s장 · idx %s개 (기대 %s · %s · **안 건드린다**)\n' \
      "${s:-?}" "${j:-?}" "$AS_VOL_SQL_WANT" "$AS_VOL_SQL_WANT"
    if [ "${s:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${j:-x}" = "$AS_VOL_SQL_WANT" ]; then
      ok "볼륨이 이미 ${AS_VOL_SQL_WANT}장이다 — **이번 판은 0건이라 한 글자도 안 바꿨다**"
      return 0
    fi
    bad "볼륨이 .sql ${s:-?} · idx ${j:-?} 다 — ${AS_VOL_SQL_WANT} 을 기대했다"
    return 1
  fi
  # ── 🔴 여기 아래는 **77·82번의 몸통 그대로**다 (1건 이상일 때만 돈다)
  if [ ! -f "$MIGTAR" ]; then
    s=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
    if [ "${s:-0}" = "$AS_VOL_SQL_WANT" ]; then
      ok "묶음이 없지만 볼륨이 이미 ${AS_VOL_SQL_WANT}장이다 (이미 풀었다 — 건너뛴다)"; return 0
    fi
    bad "묶음이 없고 볼륨도 ${s:-?}장이다 — $MIGTAR 를 보내세요"; return 1
  fi
  # 🔴🔴 **옛 묶음을 풀지 않는다** — 지문으로 먼저 가른다(이름이 같다).
  m5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  if [ "${m5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    bad "🔴🔴 **그것은 일흔셋째의 묶음이다**(${AS_VOL_SQL_WAS}장) — 풀면 볼륨이 ${AS_VOL_SQL_WAS}장 그대로다"
    say "      scp -O as-migrations.tar.gz dss-nas:$INCOMING/  ← 이번 것을 보내세요"
    return 1
  fi
  U="$INCOMING/unpack-$STAMP"
  mkdir -p "$U" || { bad "푸는 자리를 못 만들었다"; return 1; }
  if ! tar -xzf "$MIGTAR" -C "$U"; then bad "묶음을 못 풀었다"; return 1; fi
  s=$(ls -1 "$U/drizzle"/*.sql 2>/dev/null | wc -l | tr -d ' ')
  j=$(grep -o '"idx"' "$U/drizzle/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
  n=0
  for t in $AS_VOL_NEW; do
    a=$(ls -1 "$U/drizzle/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
    b=$(ls -1 "$U/drizzle/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
    [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && n=$((n+1))
  done
  printf '    푼 것 — .sql %s장 · idx %s개 · 이번 장 %s/%s (기대 %s · %s · %s)\n' \
    "${s:-?}" "${j:-?}" "$n" "$AS_VOL_NEW_WANT" "$AS_VOL_SQL_WANT" "$AS_VOL_SQL_WANT" "$AS_VOL_NEW_WANT"
  if [ "${s:-x}" != "$AS_VOL_SQL_WANT" ] || [ "${j:-x}" != "$AS_VOL_SQL_WANT" ] || [ "${n}" != "$AS_VOL_NEW_WANT" ]; then
    bad "푼 것이 기대와 다르다 — **볼륨을 안 건드렸다**"
    say "      🔴 목록에 없는 .sql 은 drizzle 이 **아예 모릅니다**(적용이 0건으로 끝납니다)."
    say "      🔴 **옛 판의 묶음일 수 있습니다**(128·129·131·132·134·136장짜리). 3-ㄴ 을 보세요."
    return 1
  fi
  B="$D/backups/as-migrations-$DUMP_VER-$STAMP"
  if cp -a "$MIGDIR" "$B" 2>/dev/null; then ok "옛 볼륨을 치워 두었다 — $B"
  else hm "옛 볼륨 사본을 못 떴습니다 — 그래도 진행합니다(덤프가 있습니다)"; fi
  if ! cp -a "$U/drizzle/." "$MIGDIR/"; then bad "볼륨에 못 넣었다"; return 1; fi
  # 🔴 **푼 뒤에 볼륨을 다시 센다** — 「풀었다」와 「볼륨이 그렇게 됐다」는 다른 말이다.
  s=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
  j=$(grep -o '"idx"' "$MIGDIR/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
  n=0
  for t in $AS_VOL_NEW; do
    a=$(ls -1 "$MIGDIR/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
    b=$(ls -1 "$MIGDIR/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
    [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && n=$((n+1))
  done
  printf '    볼륨 — .sql %s장 · idx %s개 · 이번 장 %s/%s (기대 %s · %s · %s)\n' \
    "${s:-?}" "${j:-?}" "$n" "$AS_VOL_NEW_WANT" "$AS_VOL_SQL_WANT" "$AS_VOL_SQL_WANT" "$AS_VOL_NEW_WANT"
  if [ "${s:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${j:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${n}" = "$AS_VOL_NEW_WANT" ]; then
    ok "볼륨이 **${AS_VOL_SQL_WANT}장**이 됐다 ($AS_VOL_NEW 이 .sql·스냅샷 짝으로 들어왔다)"
    rm -rf "$U" 2>/dev/null
    return 0
  fi
  bad "볼륨이 .sql ${s:-?} · idx ${j:-?} · 이번 장 ${n} 다 — ${AS_VOL_SQL_WANT} 을 기대했다"
  return 1
}

# ══════════════════════════════════════════════════════════════════════
# ── 6. --migrate : 🔴🔴 **DB 가 바뀐다**(2건) · 도구 하나를 먼저 간다 ──
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--migrate" ]; then
  step "6. --migrate — 🔴🔴 **DB 가 바뀌고 자료를 덮어쓴다** (.sql 1건 · 묶음을 먼저 푼다)"
  say "🔴🔴 **83번보다 한 걸음 더 갑니다.** 거기는 **더하기만** 했습니다(표 하나 · 칸 둘)."
  say "   🔴 **이 모드는 운영 자료를 덮어씁니다:**"
  say "     · enum 값 ${ENUM_VALUE} 가 생기고 칸 둘이 늡니다(0136)."
  say "     · 🔴 **공수시간 ${ENUM_SEED_ROWS}줄이 조건 없이 인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT} 으로 덮어써집니다.**"
  say "     · 🔴 **「조사작업 제외」를 켠 옛 견적서에 출하 검사 제외가 켜집니다.**"
  say "   🔵 **그 수는 --check 의 8절이 미리 보여 줬습니다** — 안 보셨으면 먼저 보세요."
  say "🔴 차례가 **뜻을 갖습니다**: 덤프 → compose 사본 → **묶음을 볼륨에 푼다** →"
  say "   **도구 태그를 간다** → **볼륨이 ${AS_VOL_SQL_WANT}장인지 본다** → db:preflight → db:migrate →"
  say "   **수가 ${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT} 로 늘었는지 다시 센다** → **enum 값과 칸이 생겼는지 본다.**"
  say "   🔴🔴 **묶음을 먼저 푸는 것이 핵심입니다** — 옛 볼륨(${AS_VOL_SQL_WAS}장)으로 돌리면"
  say "      **0건으로 조용히 끝나고** 겉으로는 성공으로 보입니다(31·39번이 겪었습니다)."
  say "🔵 **다시 돌려도 안전합니다** — drizzle 은 이미 적용한 것을 건너뜁니다."
  say "   🔴 **다만 UPDATE 둘은 「이미 적용한 것」으로 건너뛰어집니다** — 같은 .sql 이"
  say "      두 번 안 돌기 때문입니다. 🔵 그러니 **사람이 설정 화면에서 고친 값은 안 덮어씁니다.**"
  say "🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다)."
  if [ "$DBPHASE" = "DONE" ] && [ "$PHASE_TOOL_NEW" = "$TOOLS_WANT" ]; then
    ok "DB 가 이미 ${AS_DB_MIGS_WANT} 이고 도구도 새 판이다 — 바꿀 것이 없다"
    printf '\n%s\n' "✅ 할 일이 없습니다. 다음은 --go 입니다."
    exit 0
  fi

  say ""
  say "── 6-ㄱ. 🔴🔴 되돌릴 길부터 만든다 — **덤프 하나**"
  say "🔴🔴 **이 판에서 덤프는 「만들어만 두는 보험」이 아닙니다** — DB 가 실제로"
  say "   바뀌고, --rollback 은 **앱만** 되돌립니다(칸과 enum 값은 남습니다)."
  say "   🔴🔴 **그리고 공수시간과 옛 견적서의 체크는 되돌아가지 않습니다** —"
  say "      그것을 되짚을 길은 **이 덤프뿐**입니다."
  say "🔵 **안 올라가는 여섯 집의 덤프는 안 뜹니다** — 그 DB 는 한 글자도 안 바뀝니다."
  say "   🔴 그 집들이 다시 올라가는 판에서는 82-deploy.sh 의 DUMPS 일곱 줄을 되살리세요."
  if ! make_dump; then stop "덤프를 못 떴습니다 — **아무것도 안 바꿨습니다.** 되돌릴 길부터 만드세요."; fi

  say ""
  say "── 6-ㄴ. compose 사본"
  backup_compose

  say ""
  say "── 6-ㄷ. 🔴🔴 **묶음을 볼륨에 푼다** — A/S 는 이것이 **적용의 전제**다"
  say "🔴 82·77·71번의 place_migs() 를 **글자 그대로 되살렸습니다**(83번에는 없었습니다)."
  say "🔴 **옛 묶음을 안 풉니다** — 이름이 같아서 **md5 로 먼저 가릅니다.**"
  say "🔴 **푼 뒤에 볼륨을 다시 셉니다** — 「풀었다」와 「볼륨이 그렇게 됐다」는 다른 말입니다."
  if ! place_migs; then
    stop "묶음을 못 풀었습니다 — **DB 도 앱도 안 건드렸습니다.** compose 사본: $BK"
  fi

  say ""
  say "── 6-ㄹ. 🔴 **도구 태그를 간다** (그 안에 **공용 스키마**가 들어 있다)"
  say "🔴🔴 **공용 묶음(vendor/dss-core)이 이번에 움직였습니다** — 새 칸 둘과 enum 값."
  say "🔴 **도구를 갑니다** — 두 가지가 걸립니다:"
  say "   ㄴ) src 92 + scripts 3 + vendor 1 장이 바뀌었다 ·"
  say "   ㄹ) 🔴🔴 **공용 스키마가 움직였다**(안 갈면 db:preflight·db:migrate 가 옛 스키마로 돈다)."
  say "   🔵 **ㄱ(npm 명령)은 안 걸립니다** — 39 → 39 입니다."
  say "   🔵 **새 .sql 은 그 안에 없습니다** — 볼륨이 정본입니다(6-ㄷ 가 그것을 풀었습니다)."
  SWAP_T=0; SWAP_T_SEEN=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    SVC=$(field "$r" 2); NEW=$(field "$r" 3); NAME=$(field "$r" 6)
    SWAP_T_SEEN=$((SWAP_T_SEEN+1))
    cur=$(svc_image "$SVC")
    if [ "${cur:-}" = "$NEW" ]; then ok "$NAME 가 이미 $NEW 다 (건너뛴다)"; SWAP_T=$((SWAP_T+1)); continue; fi
    if ! "$DOCKER" image inspect "$NEW" >/dev/null 2>&1; then
      bad "$NAME — $NEW 가 NAS 에 **없다**. --preload 부터 하세요"; continue
    fi
    swap_image "$SVC" "$NEW" && SWAP_T=$((SWAP_T+1))
  done <<ENDSWAPT
$(rows_of "$TOOLS")
ENDSWAPT
  printf '  바꾼 도구 줄 %s / %s (본 줄 %s)\n' "$SWAP_T" "$TOOLS_WANT" "$SWAP_T_SEEN"
  if [ "$SWAP_T_SEEN" != "$TOOLS_WANT" ] || [ "$SWAP_T" != "$TOOLS_WANT" ]; then
    stop "도구 줄을 다 못 바꿨습니다 — **DB 도 앱도 안 건드렸습니다.** compose 사본: $BK"
  fi
  # 🔴 compose 가 아직 읽히는가 — 한 줄이 깨지면 **모든 compose 명령이 통째로 죽는다.**
  if dcu config >/dev/null 2>&1; then ok "compose 가 아직 읽힌다 (config 가 통과한다)"
  else
    bad "compose 가 **안 읽힌다** — 되돌립니다"
    cp -a "$BK" "$CF" && say "compose 를 사본으로 되돌렸습니다: $BK"
    stop "compose 가 깨졌습니다. DB 도 앱도 안 건드렸습니다."
  fi

  say ""
  say "── 6-ㅁ. 🔴🔴 **갈아 끼운 도구 안에 .sql 이 ${AS_DB_MIGS_WANT}장인가** — 돌리기 전에 값으로 본다"
  say "🔵 **82번의 db:preflight 자리입니다.** 그 명령은 A/S 에만 있어 이 집에서는"
  say "   **Missing script** 로 멈춥니다 — 그래서 **같은 일을 다른 길로** 합니다."
  say "🔴 **여기서 ✗ 면 db:migrate 를 안 돌립니다** — 옛 도구로 돌리면 **0건으로**"
  say "   **조용히 끝나고** 겉으로는 성공으로 보입니다."
  PFT=$(field "$(row_by_key "$TOOLS" astools)" 3)
  if [ -z "${PFT:-}" ]; then
    bad "TOOLS 표에서 astools 의 새 태그를 못 꺼냈다 — 표가 깨졌다"
    stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
  fi
  # 🔴🔴 **도구 이미지 안은 0장이어야 한다** — A/S 는 볼륨이 정본이다.
  n=$(dock "$PFT" -c "ls $IMG_MIGDIR/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
  printf '      새 도구(%s) 안 .sql %s장 (🔴 **기대 %s** — 볼륨이 정본이다)\n' \
    "$PFT" "${n:-?}" "$AS_IMG_SQL_WANT"
  if [ "${n:-x}" = "$AS_IMG_SQL_WANT" ]; then
    ok "새 도구 안이 **${AS_IMG_SQL_WANT}장**이다 (🔵 A/S 는 그것이 맞다)"
  else
    bad "새 도구 안에 .sql 이 ${n:-?}장 있다 — ${AS_IMG_SQL_WANT} 을 기대했다. **돌리지 않습니다**"
    say "      🔴 볼륨과 이미지 중 **어느 것이 도는지 못 가립니다.**"
    say "      🔵 도구 줄은 이미 갈았습니다. 되돌리려면 compose 사본: $BK"
    stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
  fi
  # 🔴🔴 **볼륨이 ${AS_VOL_SQL_WANT}장인가** — 6-ㄷ 가 푼 결과를 **다시** 센다.
  #    🔴 「풀었다」와 「지금 그렇다」는 다른 말이다.
  vs=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
  vj=$(grep -o '"idx"' "$MIGDIR/meta/_journal.json" 2>/dev/null | wc -l | tr -d ' ')
  printf '      볼륨(%s) .sql %s장 · idx %s개 (기대 %s · %s)\n' \
    "$MIGDIR" "${vs:-?}" "${vj:-?}" "$AS_VOL_SQL_WANT" "$AS_VOL_SQL_WANT"
  if [ "${vs:-x}" = "$AS_VOL_SQL_WANT" ] && [ "${vj:-x}" = "$AS_VOL_SQL_WANT" ]; then
    ok "볼륨이 **${AS_VOL_SQL_WANT}장**이고 목록도 ${AS_VOL_SQL_WANT}개다 (올릴 장이 들어 있다)"
  else
    bad "볼륨이 .sql ${vs:-?} · idx ${vj:-?} 다 — ${AS_VOL_SQL_WANT} 을 기대했다. **돌리지 않습니다**"
    say "      🔴 **${AS_VOL_SQL_WAS}장이면 묶음이 안 풀린 것**입니다 — 6-ㄷ 를 다시 보세요."
    stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
  fi
  # 🔴 **올릴 장이 짝으로 있는가** — 수가 맞아도 엉뚱한 장일 수 있다.
  NS=0; NSEEN=0
  for t in $AS_VOL_NEW; do
    NSEEN=$((NSEEN+1))
    a=$(ls -1 "$MIGDIR/${t}"_*.sql 2>/dev/null | wc -l | tr -d ' ')
    b=$(ls -1 "$MIGDIR/meta/${t}"_snapshot.json 2>/dev/null | wc -l | tr -d ' ')
    printf '      볼륨의 %-6s .sql %s개 · 스냅샷 %s개 (기대 1 · 1)\n' "$t" "${a:-0}" "${b:-0}"
    [ "${a:-0}" = "1" ] && [ "${b:-0}" = "1" ] && NS=$((NS+1))
  done
  say "올릴 장 — 본 것 ${NSEEN} · 짝으로 있는 것 ${NS} (기대 $AS_VOL_NEW_WANT · $AS_VOL_NEW_WANT)"
  if [ "$NSEEN" = "$AS_VOL_NEW_WANT" ] && [ "$NS" = "$AS_VOL_NEW_WANT" ]; then
    ok "**${AS_VOL_LAST} 이 .sql 과 스냅샷 짝으로 들어 있다**"
  else
    bad "올릴 장이 ${NS}/${AS_VOL_NEW_WANT} 다 — **돌리지 않습니다**"
    say "      🔴 수는 맞는데 이 줄이 ✗ 면 **엉뚱한 장이 담긴 것**입니다."
    stop "DB 는 한 글자도 안 바꿨습니다."
  fi
  # 🔴🔴 **db:preflight 를 부른다** — A/S 에만 있는 명령이다(83번은 안 불렀다).
  #    🔵 하는 일: 밀린 .sql 을 읽어 **지우는 문장**이 있는지 본다
  #       (scripts/check-pending-migrations.ts → src/lib/db/migration-safety.ts).
  #    🔴 종료 코드 [실측 2026-12-10 · 그 파일의 264·277줄]:
  #       **0** = 사라질 자료 없음 · **1** = 사라질 자료 있음 · **2** = DB 에 못 붙음.
  #    🔴🔴 **그래서 이 판은 0 이 나온다 — 그런데 그것이 「안전하다」는 뜻이 아니다.**
  #       그 잣대가 보는 것은 DROP_TABLE · TRUNCATE · DELETE · DROP_COLUMN ·
  #       DROP_SCHEMA 다섯뿐이고 🔴 **UPDATE 는 그 목록에 없다**(migration-safety.ts:28~32).
  #       0136 은 **운영 자료를 덮어쓰는 UPDATE 가 둘**인데 이 명령은 「사라지는 자료
  #       없이 적용할 수 있습니다」라고 말한다. 🔴 **그 글을 보고 안심하지 마라** —
  #       덮어쓰는 쪽을 재는 자리는 **--check 의 8절**이다.
  #    🔵 그래서 여기서는 ✗ 를 내지 않고 **찍기만** 한다. **막는 것은 위의 볼륨·DB 수
  #       관문**이고, 이 줄이 하는 일은 **그 명령이 이 이미지에 실제로 있는지**를
  #       보이는 것이다(엉뚱한 집의 도구면 Missing script 가 뜬다).
  say ""
  say "── 6-ㅁ-2. 🔴 **db:preflight** — A/S 에만 있는 명령이다 (83번은 안 불렀다)"
  say "🔴🔴 **이 명령은 「지우는 문장」만 봅니다 — UPDATE 는 그 목록에 없습니다.**"
  say "   그래서 **0 이 나오는 것이 이 판에서는 당연**하고, **안전하다는 뜻이 아닙니다.**"
  say "   🔵 덮어쓰는 쪽을 미리 잰 것은 **--check 의 8절**입니다. 그 수를 보고 오세요."
  PFSVC=$(field "$(row_by_key "$TOOLS" astools)" 2)
  dct run --rm "$PFSVC" npm run db:preflight 2>&1 | sed 's/^/      /'
  PFRC=${PIPESTATUS[0]}
  say "(종료 코드 ${PFRC:-?} — 🔵 **찍기만 합니다. 이 값으로 막지 않습니다**)"
  if printf '%s' "${PFRC:-}" | grep -q '^0$'; then
    ok "db:preflight 가 **끝까지 돌았다** (그 명령이 이 이미지에 있다 · 지우는 문장 없음)"
  else
    hm "db:preflight 가 종료 코드 ${PFRC:-?} 로 끝났습니다 — 🔵 **막지 않습니다**"
    say "      🔴 **Missing script 가 보이면 멈추세요** — 그것은 **엉뚱한 집의 도구**를"
    say "         가리키고 있다는 뜻입니다(그 명령은 A/S 에만 있습니다)."
    say "      🔴 **1 이면 「사라질 자료가 있다」는 뜻입니다** — 0136 에는 지우는 문장이"
    say "         한 줄도 없으므로 **1 이 나오면 엉뚱한 .sql 이 볼륨에 있는 것**입니다."
    say "         🔴🔴 **그때는 멈추고 사람이 보세요.**"
    say "      🔵 **2 는 DB 에 못 붙은 것**입니다 — 위의 DB 수 세기가 ✓ 였다면 그 상자가"
    say "         아니라 **도구가 보는 DATABASE_URL** 쪽을 보세요."
  fi

  say ""
  say "── 6-ㅂ. 🔴🔴 **db:migrate 를 돌린다 — 한 장이 올라간다**"
  say "🔴🔴 **아무 때나 안 돌립니다**(76번에서 온 관문을 **이 판의 뜻으로 고쳤습니다**) —"
  say "   🔵 82번은 「**도구 이미지 안 .sql 수 == 운영 DB 의 수**일 때만 돌린다」였습니다."
  say "   🔴🔴 **A/S 는 그 잣대가 아예 안 통합니다** — 도구 이미지 안이 **${AS_IMG_SQL_WANT}장**이고"
  say "      **$MIGDIR 볼륨이 정본**이기 때문입니다. 그 잣대로 재면 **늘 ✗** 가 납니다."
  say "   🔴 그래서 A/S 의 관문은 이렇게 섭니다:"
  say "     · **볼륨이 ${AS_VOL_SQL_WANT}장**이어야 한다(6-ㅁ 이 그 값으로 쟀습니다 — 6-ㄷ 가 푼 결과)."
  say "     · **운영 DB 가 전(${AS_DB_MIGS_WAS}) 이나 후(${AS_DB_MIGS_WANT})** 여야 한다 — 그 밖이면 **안 돌립니다.**"
  say "       🔴 **그때 돌리면 우리가 모르는 .sql 이 적용됩니다.**"
  say "🔴 **계측기는 이 고리에 없습니다** — 그 도구에는 drizzle 설정이 없습니다(이 판에는"
  say "   그 집이 아예 없습니다)."
  MIG_RAN=0; MIG_SEEN2=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); BOX=$(field "$r" 2); DB=$(field "$r" 3)
    BEF=$(field "$r" 4); AFT=$(field "$r" 5); CMDN=$(field "$r" 6)
    WHERE=$(field "$r" 7); NAME=$(field "$r" 8); IMGSQL=$(field "$r" 9)
    tr2=$(row_by_key "$TOOLS" "${K}tools"); SVC=$(field "$tr2" 2); TTAG=$(field "$tr2" 3)
    MIG_SEEN2=$((MIG_SEEN2+1))
    printf '\n    ── %s (%s · %s · 도는 자리 %s)\n' "$NAME" "$DB" "$SVC" "$WHERE"
    if [ -z "${SVC:-}" ]; then
      bad "$NAME — TOOLS 표에서 ${K}tools 의 서비스 이름을 못 꺼냈다. 표가 깨졌다"
      stop "DB 는 한 글자도 안 바꿨습니다."
    fi
    # 🔴 ① **운영 DB 의 수가 전이나 후인가** — 그 밖이면 **안 돌린다.**
    v=$(mig_count "$BOX" "$DB")
    printf '      운영 DB %s건 (전 %s · 후 %s)\n' "${v:-못 읽음}" "$BEF" "$AFT"
    if [ "${v:-x}" != "$BEF" ] && [ "${v:-x}" != "$AFT" ]; then
      bad "$NAME 의 DB 가 ${v:-?} 다 — $BEF 나 $AFT 를 기대했다. **돌리지 않습니다**"
      say "      🔴 **이 배포와 무관한 다른 사고**입니다. 멈추고 사람이 보세요. 덤프: $BKDB"
      stop "DB 는 한 글자도 안 바꿨습니다."
    fi
    # 🔴 ② **.sql 이 도는 자리**의 장 수가 후(${AFT}) 와 같은가 — 그래야 올라간다.
    #    🔴🔴 **그 자리가 집마다 다르다**(82번에서 배운 것) — 이미지인 집은 이미지를,
    #       **A/S 는 볼륨을** 센다. 한 잣대로 재면 **둘 중 하나가 늘 가짜 ✗** 가 된다.
    if [ "$WHERE" = "image" ]; then
      n=$(dock "$TTAG" -c "ls $IMG_MIGDIR/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
      printf '      새 도구 이미지(%s) 안 .sql %s장 (기대 %s)\n' "$TTAG" "${n:-?}" "$IMGSQL"
      if [ "${n:-x}" != "$IMGSQL" ]; then
        bad "$NAME 의 도구 이미지 안 .sql 이 ${n:-?}장이다 — ${IMGSQL}장을 기대했다. **돌리지 않습니다**"
        say "      🔴 **${BEF}장이면 옛 도구입니다** — 그대로 돌리면 **0건으로 조용히 끝납니다.**"
        say "      🔵 도구 줄은 이미 갈았습니다. 되돌리려면 compose 사본: $BK"
        stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
      fi
      if [ "${v:-x}" = "$AFT" ]; then
        ok "$NAME — DB ${v}건 == 이미지 ${n}장 (🔵 **이미 올라가 있다** — 다시 돌려도 안전하다)"
      else
        ok "$NAME — DB ${v}건 · 이미지 ${n}장 (🔴 **$((AFT - BEF))건이 올라간다**)"
      fi
    else
      # 🔴🔴 **이 판의 한 집이 바로 여기 들어온다**(A/S · volume). 83번에서는 이 가지가
      #    비어 있었고 「이 판에는 그런 집이 없다」고 적혀 있었습니다 — **이번에는 반대**입니다.
      #    🔵 이미지 쪽 기대값(IMGSQL)은 ${AS_IMG_SQL_WANT} 이라 여기서 재면 안 됩니다. **볼륨을 셉니다.**
      n=$(ls -1 "$MIGDIR"/*.sql 2>/dev/null | wc -l | tr -d ' ')
      printf '      볼륨(%s) .sql %s장 (기대 %s)\n' "$MIGDIR" "${n:-?}" "$AFT"
      if [ "${n:-x}" != "$AFT" ]; then
        bad "$NAME 의 볼륨 .sql 이 ${n:-?}장이다 — ${AFT}장을 기대했다. **돌리지 않습니다**"
        say "      🔴 **${BEF}장이면 묶음이 안 풀린 것**입니다 — 그대로 돌리면 **0건으로 조용히 끝납니다.**"
        say "      🔵 6-ㄷ(묶음 풀기)를 다시 보세요. compose 사본: $BK"
        stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
      fi
      if [ "${v:-x}" = "$AFT" ]; then
        ok "$NAME — DB ${v}건 == 볼륨 ${n}장 (🔵 **이미 올라가 있다** — 다시 돌려도 안전하다)"
      else
        ok "$NAME — DB ${v}건 · **볼륨** ${n}장 (🔴 **$((AFT - BEF))건이 올라간다**)"
      fi
    fi
    # 🔴 ③ 그때만 돌린다.
    dct run --rm "$SVC" npm run "$CMDN" 2>&1 | sed 's/^/      /'
    RC=${PIPESTATUS[0]}
    say "(종료 코드 ${RC:-?} — 기대 0)"
    if [ "$RC" = "0" ]; then ok "$NAME 의 새 도구가 $CMDN 를 **끝까지 돌았다**"
    else
      bad "$NAME $CMDN 실패 (종료 코드 $RC)"
      say "      🔴 **Cannot find module 이 보이면** 도구 이미지에 담긴 것이 모자랍니다"
      say "         (**A/S 도구는 vendor/ 를 담습니다** — 84-build.sh 의 COPYRULES 가 값으로 가립니다)."
      say "      🔴 **No such file or directory 로 drizzle 을 못 찾으면 볼륨이 안 붙은 것**입니다 —"
      say "         A/S 도구 이미지 안에는 .sql 이 ${AS_IMG_SQL_WANT}장이라, 볼륨이 빠지면 읽을 것이 없습니다."
      say "      🔴 **db:migrate 는 오류를 삼키고 exit 1 만 남기는 성질이 있습니다** —"
      say "         위 글에 까닭이 안 보일 수 있습니다. 아래 수 세기로 어디까지 갔는지 봅니다."
      say "      🔴🔴 **drizzle 는 밀린 것을 한 트랜잭션에 넣습니다** — 이번 판은 한 장뿐이라"
      say "         **들어가거나 안 들어가거나 둘 중 하나**입니다. 반쪽만 들어간 꼴은 없습니다."
      say "      🔵 덤프: $BKDB · compose 사본: $BK"
      stop "앱은 한 줄도 안 건드렸습니다."
    fi
    # 🔴🔴 **수를 다시 센다** — 「종료 코드 0」만으로 끝내지 않는다.
    v=$(mig_count "$BOX" "$DB")
    if [ "${v:-x}" = "$AFT" ]; then ok "$NAME 가 **${AFT} 가 됐다** (🔴 한 장이 올라갔다)"; MIG_RAN=$((MIG_RAN+1))
    else
      bad "$NAME 가 ${v:-?} 다 — $AFT 를 기대했다. 🔴🔴 **적용이 안 됐습니다**"
      say "      🔴 **${BEF} 그대로면 0건으로 조용히 끝난 것**입니다 — **볼륨이 옛 판**이거나"
      say "         **안 붙었을** 확률이 높습니다(6-ㅁ 이 ✓ 였는지 다시 보세요)."
      doubt
      stop "덤프: $BKDB · 앱은 한 줄도 안 건드렸습니다."
    fi
  done <<ENDMIGRUN
$(rows_of "$MIGS")
ENDMIGRUN
  printf '\n  돌린 집 %s / %s (본 줄 %s)\n' "$MIG_RAN" "$MIGS_WANT" "$MIG_SEEN2"
  [ "$MIG_SEEN2" = "$MIGS_WANT" ] && ok "집 ${MIGS_WANT}곳을 다 돌았다 (표본이 비지 않았다)" \
    || bad "집을 ${MIG_SEEN2}곳만 돌았다 — MIGS 표가 깨졌다"
  if [ "$MIG_RAN" != "$MIGS_WANT" ]; then stop "다 못 올렸습니다. 덤프: $BKDB"; fi

  say ""
  say "── 6-ㅅ. 🔴🔴 **값으로 확인한다** — enum 값 ${ENUM_VALUE} 가 **생겼는가**"
  say "🔴 **수가 늘었다고 값이 생긴 것이 아닙니다** — 그 둘은 다른 질문입니다."
  say "🔵 **같은 줄에서 반대쪽도 셉니다** — ${ENUM_BEFORE} 는 늘 1 · 값 수는 ${ENUM_LABELS_WAS} → $ENUM_LABELS_WANT ·"
  say "   check 제약이 섰는가 · **공수시간 ${ENUM_SEED_ROWS}줄이 ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 으로 못 박혔는가** ·"
  say "   **옛 견적서의 출하 제외가 조사 제외와 같은 수가 됐는가.**"
  ph=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_HAS_SQL")
  pb=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_BEFORE_SQL")
  pc=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_COUNT_SQL")
  po2=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_ORDER_SQL")
  ps=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_SQL")
  printf '      [%s] 가 있나 %s (기대 1) · [%s] 가 있나 %s (기대 1)\n' \
    "$ENUM_VALUE" "${ph:-?}" "$ENUM_BEFORE" "${pb:-?}"
  printf '      enum %s 의 값 수 %s (기대 %s) · check 제약 %s (기대 1) · 공수시간 줄 %s (기대 %s)\n' \
    "$ENUM_NAME" "${pc:-?}" "$ENUM_LABELS_WANT" "${po2:-?}" "${ps:-?}" "$ENUM_SEED_ROWS"
  if [ "${ph:-x}" = "1" ] && [ "${pb:-x}" = "1" ] && [ "${pc:-x}" = "$ENUM_LABELS_WANT" ]; then
    ok "**enum 값 ${ENUM_VALUE} 가 생겼다** (값 ${ENUM_LABELS_WANT}개 — 0136 이 더한 그대로다)"
  else
    bad "[$ENUM_VALUE] ${ph:-?} · [$ENUM_BEFORE] ${pb:-?} · 값 수 ${pc:-?} 다 — 1 · 1 · $ENUM_LABELS_WANT 을 기대했다"
    say "      🔴🔴 **수는 늘었는데 값이 없으면 엉뚱한 .sql 이 돈 것**입니다. 멈추고 알릴 것."
    say "      🔵 값 수가 ${ENUM_LABELS_WAS} 그대로면 **ADD VALUE 가 안 돈 것**입니다."
    doubt
  fi
  if [ "${po2:-x}" = "1" ]; then
    ok "check 제약(repair_labor_settings_outgoing_inspection_hours_positive)이 섰다 (0시간짜리가 안 들어간다)"
  else
    bad "check 제약이 ${po2:-?} 다 — 1 을 기대했다. 🔴 **울타리 없이 칸만 생겼습니다**"
    doubt
  fi
  # 🔴🔴 **첫째 UPDATE 가 닿았는가** — 줄 수만 세면 「안 바뀜」과 못 가른다.
  #    🔵 0136 의 UPDATE ① 은 **조건이 없다**(장비 종류가 셋뿐이라 조건 없는 UPDATE 가
  #       곧 「세 장비 모두」다). 그래서 적용 뒤에는 **${ENUM_SEED_ROWS}줄 전부**가 ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 이어야 한다.
  pa=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_ALIVE_SQL")
  printf '      공수시간 줄 %s (기대 %s) · 그중 인수 %s·출하 %s 인 줄 %s (기대 %s)\n' \
    "${ps:-?}" "$ENUM_SEED_ROWS" "$AS_INV_HOURS_WANT" "$AS_OUT_HOURS_WANT" "${pa:-?}" "$ENUM_SEED_ROWS"
  if [ "${ps:-x}" = "$ENUM_SEED_ROWS" ] && [ "${pa:-x}" = "$ENUM_SEED_ROWS" ]; then
    ok "공수시간 **${ENUM_SEED_ROWS}줄이 다 ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 으로 못 박혔다** (0136 의 UPDATE ① 이 돌았다)"
    pgrows "$ENUM_BOX" "$ENUM_DB" "$AS_LABOR_SQL_AFTER" | sed 's/^/        /'
  else
    bad "공수시간 줄 ${ps:-?} · 못 박힌 줄 ${pa:-?} 다 — ${ENUM_SEED_ROWS} · ${ENUM_SEED_ROWS} 을 기대했다"
    say "      🔴 **줄 수는 맞는데 못 박힌 줄이 모자라면 UPDATE ① 이 안 돈 것**입니다 —"
    say "         설정 화면의 출하 검사 칸이 **비어 보입니다**(NULL 은 「없음」입니다)."
    say "      🔵 줄 수 자체가 ${ENUM_SEED_ROWS} 이 아니면 장비 종류가 늘거나 줄어든 것입니다 —"
    say "         그때는 이 기대값이 틀린 것이니 **멈추고 사람이 보세요.**"
    doubt
  fi
  # 🔴🔴 **둘째 UPDATE 가 닿았는가** — 운영 자료를 덮어쓰는 쪽이라 **수로 못 박는다.**
  #    🔵 UPDATE ② 의 조건이 곧 investigation_excluded = true 이므로, 적용 뒤에는
  #       두 수가 **같아야** 한다. 🔴 「0 이면 통과」가 되지 않도록 **둘을 맞댄다.**
  qi=$(pgn "$ENUM_BOX" "$ENUM_DB" "$AS_QUOTES_SQL")
  qo=$(pgn "$ENUM_BOX" "$ENUM_DB" "$AS_QUOTES_OUT_SQL")
  qa=$(pgn "$ENUM_BOX" "$ENUM_DB" "$AS_QUOTES_ALL_SQL")
  printf '      조사 제외 %s장 · 출하 제외 %s장 (🔴 **같아야 한다**) · 견적서 전체 %s장\n' \
    "${qi:-?}" "${qo:-?}" "${qa:-?}"
  if [ -n "${qi:-}" ] && [ "${qo:-x}" = "${qi:-y}" ]; then
    ok "옛 견적서 **${qi}장이 출하 검사도 함께 빠졌다** (0136 의 UPDATE ② 가 돌았다)"
    if [ "${qi:-0}" = "0" ]; then
      say "      🔵 **운영에 대상이 0장이었습니다** — 그러면 이 줄은 「안 바뀐 것이 맞다」는 뜻입니다."
      say "         🔴 적용 전 --check 가 보여 준 수와 **맞는지 보세요**(개발 DB 기준은 2장이었습니다)."
    fi
  else
    bad "조사 제외 ${qi:-?}장 · 출하 제외 ${qo:-?}장 — **같기를 기대했다**"
    say "      🔴🔴 **이미 보낸 견적서의 근거가 소리 없이 달라지는 자리**입니다(0136 주석)."
    say "      🔵 출하 제외가 0 이면 UPDATE ② 가 안 돈 것이고, 조사 제외보다 **많으면**"
    say "         이 배포와 무관한 손질이 섞인 것입니다. 멈추고 사람이 보세요."
    doubt
  fi
  # 🔴 **잣대가 살아 있는가** — 없는 enum 값을 물어 0 이 나오는지 본다.
  n=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_PROBE_SQL")
  printf '      없는 enum 값을 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "enum 값을 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 값을 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

  say ""
  say "── 6-ㅇ. 🔴🔴 **이번 판이 만드는 칸 둘이 생겼는가** · 전부터 있던 칸 둘은 그대로인가"
  say "🔴 **「있는가」만 보지 않습니다** — 자료형과 NULL 허용까지 봅니다."
  PNC_SEEN=0; PNC_HAVE=0; PNC_SHAPE=0
  while IFS='|' read -r BOX DB T C TY NU MSG; do
    [ -n "${BOX:-}" ] || continue
    PNC_SEEN=$((PNC_SEEN+1))
    n=$(has_column "$BOX" "$DB" "$T" "$C")
    ty=""; nu=""
    if [ "${n:-0}" = "1" ]; then
      ty=$(col_type "$BOX" "$DB" "$T" "$C"); nu=$(col_null "$BOX" "$DB" "$T" "$C")
      PNC_HAVE=$((PNC_HAVE+1))
      TYC=$(printf '%s' "$TY" | tr -d ' ')
      [ "${ty:-x}" = "$TYC" ] && [ "${nu:-x}" = "$NU" ] && PNC_SHAPE=$((PNC_SHAPE+1))
    fi
    printf '      %-30s.%-26s 있나 %-3s · 자료형 %-20s (기대 %s) · NULL %s (기대 %s)\n' \
      "$T" "$C" "${n:-?}" "${ty:-–}" "$TY" "${nu:-–}" "$NU"
  done <<ENDPNC
$(rows_of "$NEWCOLS")
ENDPNC
  printf '      본 칸 %s · 있는 칸 %s · 꼴까지 맞는 칸 %s (기대 %s)\n' "$PNC_SEEN" "$PNC_HAVE" "$PNC_SHAPE" "$NEWCOLS_WANT"
  if [ "$PNC_SEEN" != "$NEWCOLS_WANT" ]; then
    bad "칸을 ${PNC_SEEN}개만 봤다 — ${NEWCOLS_WANT}개를 기대했다. NEWCOLS 표가 깨졌다"
  elif [ "$PNC_HAVE" != "$NEWCOLS_WANT" ] || [ "$PNC_SHAPE" != "$NEWCOLS_WANT" ]; then
    bad "칸이 ${PNC_HAVE}/${NEWCOLS_WANT} 개(꼴까지 맞는 것 ${PNC_SHAPE})다 — 🔴 **${AS_VOL_LAST} 이 안 돌았습니다.** 멈추고 알릴 것"
    doubt
  else
    ok "이번 판의 칸 둘이 **적어 둔 꼴 그대로 생겼다** (${AS_VOL_LAST} 이 적은 그대로다)"
  fi
  # 🔴 **반대쪽도 같은 자리에서** — 전부터 있던 칸 둘은 늘 있어야 한다.
  PKC_SEEN=0; PKC_HAVE=0
  while IFS='|' read -r BOX DB T C TY NU MSG; do
    [ -n "${BOX:-}" ] || continue
    PKC_SEEN=$((PKC_SEEN+1))
    n=$(has_column "$BOX" "$DB" "$T" "$C")
    printf '      %-30s.%-26s 있나 %-3s (늘 1 — %s)\n' "$T" "$C" "${n:-?}" "$MSG"
    [ "${n:-0}" = "1" ] && PKC_HAVE=$((PKC_HAVE+1))
  done <<ENDPKC
$(rows_of "$KEEPCOLS")
ENDPKC
  [ "$PKC_SEEN" = "$KEEPCOLS_WANT" ] && [ "$PKC_HAVE" = "$KEEPCOLS_WANT" ] \
    && ok "전부터 있던 칸 둘도 그대로다 (db:migrate 가 그것을 안 건드렸다)" \
    || { bad "본 것 ${PKC_SEEN} · 있는 것 ${PKC_HAVE} 다 — ${KEEPCOLS_WANT} 을 기대했다"; doubt; }

  say ""
  say "── 6-ㅈ. 🔴 **안 바뀌어야 하는 여섯 집** — 다시 센다"
  say "🔴 이 모드는 **MIGS 의 한 집에만** 썼습니다. 나머지 여섯이 그대로인지 값으로 보입니다."
  POSTK_SEEN=0; POSTK_OK=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    BOX=$(field "$r" 2); DB=$(field "$r" 3); WANT=$(field "$r" 4); NAME=$(field "$r" 5)
    POSTK_SEEN=$((POSTK_SEEN+1))
    v=$(mig_count "$BOX" "$DB")
    printf '      %-14s %-16s 지금 %-5s (기대 %s)\n' "$NAME" "$DB" "${v:-못 읽음}" "$WANT"
    if [ "${v:-x}" = "$WANT" ]; then POSTK_OK=$((POSTK_OK+1))
    else bad "$NAME 가 ${v:-?} 다 — $WANT 를 기대했다. **멈추고 알릴 것**"; fi
  done <<ENDPOSTK
$(rows_of "$MIGS_KEEP")
ENDPOSTK
  [ "$POSTK_SEEN" = "$MIGS_KEEP_WANT" ] && [ "$POSTK_OK" = "$MIGS_KEEP_WANT" ] \
    && ok "안 바뀌는 여섯 집의 마이그레이션 수가 **그대로다** (옆으로 안 샜다)" \
    || bad "본 집 ${POSTK_SEEN} · 같은 집 ${POSTK_OK} 다 — ${MIGS_KEEP_WANT} 을 기대했다"

  # 🔴 DB 가 안 멈췄는가 — 켜진 때를 앞뒤로 맞댄다.
  a=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-app 2>/dev/null)
  b=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-auth 2>/dev/null)
  [ "${a:-x}" = "${DBSTART_BEFORE:-y}" ] && ok "dss-pg-app 이 **안 멈췄다**" \
    || bad "dss-pg-app 의 켜진 때가 달라졌다 — DB 가 다시 떴다"
  [ "${b:-x}" = "${DBSTART_BEFORE2:-y}" ] && ok "dss-pg-auth 가 **안 멈췄다**" \
    || bad "dss-pg-auth 의 켜진 때가 달라졌다 — DB 가 다시 떴다"

  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '\n%s\n' "✅ **A/S DB 가 ${AS_DB_MIGS_WAS} → ${AS_DB_MIGS_WANT} 가 됐고** enum 값 $ENUM_VALUE 와 칸 둘이 생겼습니다."
  printf '%s\n' "   🔵 **나머지 여섯 집의 DB 는 한 글자도 안 바뀌었습니다.**"
  printf '%s\n' "   🔵 **볼륨($MIGDIR)이 ${AS_VOL_SQL_WANT}장**이 됐습니다 — 다음 판의 밑자락입니다."
  printf '%s\n' "   🔵 **도구 ${TOOLS_WANT}개가 새 판을 가리킵니다.** 앱은 아직 옛 판입니다 —"
  printf '%s\n' "      직원이 보는 화면은 그대로입니다(profiles: [tools] 라 도구는 평소에 안 뜹니다)."
  printf '%s\n' "   🔴🔴 **지금 상태가 가장 어중간합니다** — DB 에는 새 칸이 있고 앱은 옛 판입니다."
  printf '%s\n' "      🔵 **옛 앱은 그 칸을 안 읽으므로 깨지지 않습니다**(칸은 더하기만 했습니다)."
  printf '%s\n' "   🔴🔴 **다만 값은 이미 바뀌었습니다** — 옛 앱이 보여 주는 **기본 작업비가 지금 달라져"
  printf '%s\n' "      있습니다**(T/C 는 조사 22h → 인수 10h, 출하 몫은 옛 앱이 못 읽습니다)."
  printf '%s\n' "      🔴 그래서 **여기서 오래 머물면 안 됩니다** — 바로 --go 로 가세요."
  printf '%s\n' "   다음: --go  ⏱ 앱 **하나**가 다시 뜹니다 (정지 창 **40~60초**)"
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 앱을 갈아 끼우고 다시 띄우는 길 (--go · --rollback 이 함께 쓴다) ══
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **--no-deps 를 쓴다.**
#     [실측 2026-11-18 · NAS] --go 가 끝나고 「dss-pg-app 의 켜진 때가 달라졌다」가
#     ✗ 로 났다. 자료는 멀쩡했지만 **모든 연결이 끊겼다 붙었다.**
#     까닭은 compose 의 app-as 에 **depends_on: db-app (condition: service_healthy)**
#     가 걸려 있어서다 — 「compose up -d app-as」 가 **의존 서비스까지 손댄다.**
#   🔴 --no-deps 는 「DB 가 떠 있다」를 compose 에게 맡기지 않겠다는 뜻이다.
#      그래서 **아래 go_gate() 가 그것을 직접 값으로 잰다** — 도는가 + **답하는가.**
#      🔴🔴 **이번 판은 상자 하나를 보고 DB 이름 둘을 따로 묻는다**(dss_as ·
#         dss_inventory). 71번은 **상자가 둘**이었고(dss-pg-app · dss-pg-auth),
#         72번은 **하나**였다. 🔴 **「상자 하나니 한 번만 물으면 되지」가 틀린다** —
#         상자가 살아 있어도 그 안의 DB 하나가 없어지거나 권한이 닫히면 **재고 앱만**
#         죽고, 상자만 보면 그것을 못 가른다.
#      🔴 **dss-pg-auth 의 「켜진 때 맞대기」는 final_checks 에 그대로 있다** —
#         그것은 「안 건드렸다」를 재는 자리라 집이 올라가든 말든 남는다.
up_one() { # 1 서비스 2 컨테이너 3 포트 4 이름 5 기대 태그
  local s c i n rc
  printf '    다시 띄우는 중 %s … (🔴 --no-deps — 의존 서비스는 안 건드린다)\n' "$4"
  # 🔴 **파이프의 종료 코드를 sed 에서 받지 않는다** — sed 는 거의 늘 성공해서
  #    「띄우기 실패」가 조용히 통과한다. PIPESTATUS 로 앞의 것을 받는다.
  dcu up -d --no-deps "$1" 2>&1 | sed 's/^/      /'
  rc=${PIPESTATUS[0]}
  if [ "${rc:-1}" != "0" ]; then
    bad "$4 를 못 띄웠다 (종료 코드 $rc)"
    say "      🔵 --no-deps 때문이라면 로그에 **의존 서비스를 못 찾았다**가 보입니다."
    say "         그때는 그 집의 DB 가 도는지부터 보세요."
    return 1
  fi
  n=0
  while [ "$n" -lt 30 ]; do
    c=$(http_code "$3")
    http_ok "${c:-}" && break
    n=$((n+1)); sleep 2
  done
  s=$("$DOCKER" inspect -f '{{.State.Status}}' "$2" 2>/dev/null)
  i=$("$DOCKER" inspect -f '{{.Config.Image}}' "$2" 2>/dev/null)
  c=$(http_code "$3")
  printf '      상자 %-10s 도는 이미지 %-24s 127.0.0.1:%s → %s (기다린 시간 %s초)\n' \
    "${s:-없음}" "${i:-}" "$3" "${c:-못 읽음}" "$((n * 2))"
  if [ "${s:-}" != running ]; then bad "$4 상자가 ${s:-없음} 다"; return 1; fi
  if [ "${i:-}" != "$5" ]; then
    bad "$4 가 ${i:-?} 로 돈다 — $5 를 기대했다 (**compose 를 안 읽고 옛 상자가 살아 있다**)"
    return 1
  fi
  if http_ok "${c:-}"; then ok "$4 가 $5 로 서고 $c 를 돌려준다"; return 0; fi
  bad "$4 가 $c 를 돌려준다 — 200 이나 3xx 를 기대했다"
  say "      → 로그: $DOCKER logs --tail 50 $2"
  return 1
}

# 🔴 **--no-deps 를 쓰는 대신 세우는 관문**
#   compose 에게 맡기지 않는 그 조건을 **이 파일이 직접 값으로 잰다.**
#   🔴 「도는가」만 보면 **안에서 죽은 DB** 를 못 가른다 — select 를 던져 수를 받는다.
#   🔴🔴 **이번 판은 상자 둘에 DB 일곱을 묻는다** — dss-pg-app 안의 여섯(dss_leave ·
#      dss_as · dss_inventory · dss_board · dss_improvements · dss_meters)과
#      dss-pg-auth 안의 하나(dss_auth).
#      🔴 **상자가 살아 있어도 그 안의 DB 하나가 없어지거나 권한이 닫히면 그 집만
#         죽는다** — 상자만 보면 그것을 못 가른다. 그래서 **DB 이름마다 따로** 묻는다.
#   🔴🔴 **기대 수를 부르는 쪽이 넘긴다**(첫 인자는 **dss_as** 의 기대 수) —
#      🔵 66번은 여기에 수가 박혀 있었고 그래서 --go 가 영영 못 지나갔다.
#      🔴🔴 **이 판에서는 그 인자가 실제로 일한다** — dss_as 는 적용 전 ${AS_DB_MIGS_WAS} ·
#         뒤 ${AS_DB_MIGS_WANT} 로 **값이 갈린다**(82번은 전 = 후 라 아무것도 안 갈랐다).
#         🔵 --go 는 **후(${AS_DB_MIGS_WANT})** 를 넘기고, --rollback 은 **지금 값**을 그대로 넘긴다
#         (되돌리기는 적용 전에도 뒤에도 올 수 있다).
#      🔵 나머지 여섯의 기대 수는 **표에서 꺼낸다** — 여기 숫자를 박으면 판이 바뀌는
#         날 조용히 틀린다(65번은 131 이 두 번 박혀 있었다).
#   🔵 **승인함은 DB 가 없어 이 관문에 없다** — 「빠뜨린 것」이 아니다.
go_gate() { # 1 dss_as 의 기대 수 (부르는 쪽이 넘긴다)
  local s v w db nm bx
  say "── 🔴 **--no-deps 관문** — 의존 서비스를 compose 에게 안 맡기므로 직접 잰다"
  GATE_SEEN=0; GATE_OK=0
  # ── ① 상자 **둘**이 도는가
  for bx in dss-pg-app dss-pg-auth; do
    s=$("$DOCKER" inspect -f '{{.State.Status}}' "$bx" 2>/dev/null)
    printf '      %s 상자: %s (기대 running)\n' "$bx" "${s:-없음}"
    if [ "${s:-}" != running ]; then
      bad "$bx 이 ${s:-없음} 다 — **DB 가 안 돌면 앱이 서도 아무것도 못 합니다**"
      say "      🔴 **그 상자 안에 DB 가 여럿 들어 있습니다** — 아래가 **이름마다 따로** 묻습니다."
      return 1
    fi
    ok "$bx 이 돈다"
  done
  # ── ② **움직이는 하나가 답하는가** — 기대 수를 부르는 쪽에서 받는다.
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    GATE_SEEN=$((GATE_SEEN+1))
    bx=$(field "$r" 2); db=$(field "$r" 3); w=$(field "$r" 5); nm=$(field "$r" 8)
    [ "$db" = "dss_as" ] && w=${1:-$AS_DB_MIGS_WANT}
    v=$(mig_count "$bx" "$db")
    printf '      %-14s %-18s 가 **답하는가**: %s (기대 %s)\n' "$nm" "$db" "${v:-못 읽음}" "$w"
    if [ "${v:-x}" = "$w" ]; then GATE_OK=$((GATE_OK+1)); ok "$db 가 **실제로 답한다** (${v})"
    else
      bad "$db 가 답을 안 하거나 수가 다르다 (${v:-못 읽음})"
      say "      🔴 **「도는가」만 보면 안에서 죽은 DB 를 못 가릅니다** — 그래서 값을 받습니다."
      return 1
    fi
  done <<ENDGATE1
$(rows_of "$MIGS")
ENDGATE1
  # ── ③ **안 바뀌는 여섯도 답하는가** — 🔴 **빼지 않았다.**
  #    🔵 그 집들은 이번에 앱이 안 올라가지만, 그 DB 가 죽으면 **그 집 화면이 죽는다.**
  #    🔴 그리고 **dss-pg-app 상자 하나에 여섯이 함께 들어 있다** — 이 배포가 그
  #       상자 안의 dss_as 를 고치므로, **옆의 다섯이 멀쩡한지**를 여기서 본다.
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    GATE_SEEN=$((GATE_SEEN+1))
    bx=$(field "$r" 2); db=$(field "$r" 3); w=$(field "$r" 4); nm=$(field "$r" 5)
    v=$(mig_count "$bx" "$db")
    printf '      %-14s %-18s 가 **답하는가**: %s (기대 %s — 안 바뀐다)\n' "$nm" "$db" "${v:-못 읽음}" "$w"
    if [ "${v:-x}" = "$w" ]; then GATE_OK=$((GATE_OK+1)); ok "$db 가 **실제로 답한다** (${v})"
    else
      bad "$db 가 답을 안 하거나 수가 다르다 (${v:-못 읽음})"
      say "      🔴 **그 DB 는 이번 판에 한 글자도 안 바뀝니다** — 수가 다르면 다른 사고입니다."
      return 1
    fi
  done <<ENDGATE2
$(rows_of "$MIGS_KEEP")
ENDGATE2
  printf '      본 DB %s / %s · 답하는 DB %s (표본이 비지 않았다)\n' \
    "$GATE_SEEN" "$((MIGS_WANT + MIGS_KEEP_WANT))" "$GATE_OK"
  if [ "$GATE_SEEN" = "$((MIGS_WANT + MIGS_KEEP_WANT))" ] && [ "$GATE_OK" = "$GATE_SEEN" ]; then
    return 0
  fi
  bad "DB 를 ${GATE_SEEN}개 보고 ${GATE_OK}개가 답했다 — $((MIGS_WANT + MIGS_KEEP_WANT)) 개를 기대했다"
  return 1
}

swap_apps() { # 1 new|old
  local n seen
  n=0; seen=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    SVC=$(field "$r" 2); NEW=$(field "$r" 4); OLD=$(field "$r" 5); NAME=$(field "$r" 8)
    seen=$((seen+1))
    if [ "$1" = "new" ]; then WANT=$NEW; else WANT=$OLD; fi
    cur=$(svc_image "$SVC")
    if [ "${cur:-}" = "$WANT" ]; then ok "$NAME 가 이미 $WANT 다 (건너뛴다)"; n=$((n+1)); continue; fi
    if ! "$DOCKER" image inspect "$WANT" >/dev/null 2>&1; then
      bad "$NAME — $WANT 가 NAS 에 **없다**"; continue
    fi
    swap_image "$SVC" "$WANT" && n=$((n+1))
  done <<ENDSWAPA
$(rows_of "$SITES")
ENDSWAPA
  printf '  바꾼 앱 줄 %s / %s (본 것 %s)\n' "$n" "$SITES_WANT" "$seen"
  [ "$seen" = "$SITES_WANT" ] || { bad "앱을 ${seen}곳만 봤다 — SITES 표가 깨졌다"; return 1; }
  [ "$n" = "$SITES_WANT" ] || return 1
  return 0
}

final_checks() {
  say ""
  say "── 🔴 옆으로 안 샜는가 — **안 건드리는 ${KEEP_BOXES_WANT}곳을 1절의 값과 맞댄다**"
  say "🔴 **도는가만** 보지 않습니다 — **이미지와 켜진 때까지** 맞댑니다."
  say "🔵 **아홉이 남았습니다**(83번도 아홉이었고 **목록의 한 자리만 바뀌었습니다**) —"
  say "   휴가 · 재고 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털 · PO · RF이슈관리."
  say "   🔴 **그 아홉 중 하나라도 여기서 달라지면 이 배포가 옆으로 샌 것**입니다."
  say "🔵 **올라가는 dss-as 는 이 목록에 없습니다** — 1절에서 뺐고, 거기 있으면 이"
  say "   맞대기가 **가짜 ✗** 를 냅니다(이미지와 켜진 때가 당연히 달라지므로)."
  say "   🔴 **83번에서 빠져 있던 dss-leave 가 이 목록에 들어왔습니다** — 그 집은 이번에"
  say "      한 글자도 안 바뀌므로 **지켜야 하는 쪽**입니다."
  local seen same
  seen=0; same=0
  while IFS='|' read -r c wi wt; do
    [ -n "${c:-}" ] || continue
    seen=$((seen+1))
    s=$("$DOCKER" inspect -f '{{.State.Status}}' "$c" 2>/dev/null)
    i=$("$DOCKER" inspect -f '{{.Config.Image}}' "$c" 2>/dev/null)
    t=$("$DOCKER" inspect -f '{{.State.StartedAt}}' "$c" 2>/dev/null)
    printf '      %-18s %-10s %-26s 켜진 때 %s\n' "$c" "${s:-없음}" "${i:-}" "${t:-}"
    [ "${s:-}" = running ] || bad "$c 가 안 돈다 — 안 건드렸어야 한다"
    if [ "${i:-없음}" = "$wi" ] && [ "${t:-없음}" = "$wt" ]; then
      same=$((same+1))
    else
      bad "$c 가 달라졌다 — 이미지 [${i:-없음}] (전 [$wi]) · 켜진 때 [${t:-없음}] (전 [$wt])"
      say "      🔴 **이 배포는 이 집을 건드리면 안 됩니다.** --no-deps 가 안 들었거나"
      say "         compose 의 의존 관계가 바뀐 것입니다. 사람이 보세요."
    fi
  done <<ENDFIN
$(rows_of "$KEEP_SNAP")
ENDFIN
  printf '  본 것 %s / %s · 1절과 같은 것 %s\n' "$seen" "$KEEP_BOXES_WANT" "$same"
  [ "$seen" = "$KEEP_BOXES_WANT" ] && [ "$same" = "$KEEP_BOXES_WANT" ] \
    && ok "안 건드리는 ${KEEP_BOXES_WANT}곳이 **이미지도 켜진 때도 그대로다** (A/S · 재고 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털 · PO · RF이슈관리)" \
    || bad "본 것 ${seen} · 같은 것 ${same} 다 — ${KEEP_BOXES_WANT} 을 기대했다"
  say ""
  say "── 🔴 DB 둘이 안 멈췄는가 — **--no-deps 가 들었는지 재는 자리다**"
  a=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-app 2>/dev/null)
  b=$("$DOCKER" inspect -f '{{.State.StartedAt}}' dss-pg-auth 2>/dev/null)
  printf '      dss-pg-app  전 [%s] → 후 [%s]\n' "${DBSTART_BEFORE:-없음}" "${a:-없음}"
  printf '      dss-pg-auth 전 [%s] → 후 [%s]\n' "${DBSTART_BEFORE2:-없음}" "${b:-없음}"
  if [ "${a:-x}" = "${DBSTART_BEFORE:-y}" ]; then ok "dss-pg-app 이 **안 멈췄다** (🔴 2026-11-18 에 여기가 ✗ 였다)"
  else
    bad "dss-pg-app 의 켜진 때가 달라졌다 — **DB 가 다시 떴다**"
    say "      🔴 --no-deps 가 안 들었습니다. **compose 의 depends_on 을 보세요.**"
    say "      🔵 자료는 멀쩡합니다. 끊겼다 붙은 연결만 다시 섭니다."
  fi
  if [ "${b:-x}" = "${DBSTART_BEFORE2:-y}" ]; then ok "dss-pg-auth 가 **안 멈췄다**"
  else
    bad "dss-pg-auth 의 켜진 때가 달라졌다 — **DB 가 다시 떴다**"
    say "      🔴 **이번 판은 포털을 아예 안 건드립니다** — 그 상자 안의 DB 도 마찬가지입니다."
    say "         다시 떴다면 **--no-deps 가 안 든 것**입니다. compose 의 depends_on 을 보세요."
  fi
  say ""
  say "── 🔴 compose 의 image: 줄을 **통째로** 찍는다 (사람이 눈으로 본다)"
  grep -n '^ *image:' "$CF" | sed 's/^/        /'
}

# ══════════════════════════════════════════════════════════════════════
# ── 7. --go : 앱 **하나**를 갈아 끼운다 ──────────────────────────────
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--go" ]; then
  step "7. --go — 앱 **하나**를 갈아 끼운다 ⏱ 정지 창 (40~60초)"
  say "🔵 **집이 하나라 차례가 뜻을 안 갖습니다** — 82번은 여덟을 **포털이 맨 마지막**이"
  say "   되도록 줄을 세워야 했습니다(그 집이 내려가면 일곱 사이트의 로그인이 멈춥니다)."
  say "🔵 **정지 창이 짧습니다** — 앱이 하나라 **40~60초**입니다(82번은 5~8분)."
  say "🔴 **안 서면 거기서 멈춥니다** — 그때는 --rollback 으로 되돌리세요."
  say "   🔴🔴 **되돌려도 DB 는 안 되돌아갑니다** — enum 값도 칸도 남습니다."
  say "      🔵 **남아도 옛 앱은 안 깨집니다**(그 값도 칸도 안 읽습니다)."
  say "      🔴🔴 **다만 ${AS_VOL_LAST} 의 UPDATE 둘은 자리로 되돌아가지 않습니다** — 공수시간이"
  say "         ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 으로 덮였고 옛 견적서의 제외 표시도 켜졌습니다. 옛 앱으로 돌아가면"
  say "         **기본 작업비가 전과 다르게 보입니다**(T/C 가 가장 크게 달라집니다)."
  say "      🔴 정말 없애야 하는 날 쓸 것은 **--migrate 가 뜬 덤프**입니다."

  # 🔴🔴 관문 ① — **DB 가 올라갔는가**(DBPHASE = DONE)
  #    🔴🔴 **82번은 전 = 후 라 이 관문이 늘 통과했다** — 이 판에서는 **실제로 막는다.**
  if [ "$DBPHASE" != "DONE" ]; then
    bad "DB 단계가 $DBPHASE 다 — DONE 이어야 한다 (dss_as 가 $AS_DB_MIGS_WANT 여야 한다)"
    say "      🔴 **먼저 --migrate 를 돌리세요.** 지금 앱을 갈면 새 코드가 **없는 칸**을"
    say "         읽어 견적서·공수시간 화면이 통째로 죽습니다(42703)."
    stop "**아무것도 안 바꿨습니다.** 먼저 --migrate 를 돌리세요."
  fi
  ok "A/S DB 가 $AS_DB_MIGS_WANT 다 (--migrate 가 돌았다)"
  # 🔵 관문 ①-2 — **enum 값이 실제로 있는가.** 수만 믿지 않는다.
  GEH=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_HAS_SQL")
  GEB=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_BEFORE_SQL")
  GEC=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_COUNT_SQL")
  GES=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_SEED_SQL")
  printf '  [%s] 가 있나 %s (기대 1) · [%s] 가 있나 %s (기대 1) · enum 값 수 %s (기대 %s) · 공수시간 줄 %s (기대 %s)\n' \
    "$ENUM_VALUE" "${GEH:-?}" "$ENUM_BEFORE" "${GEB:-?}" "${GEC:-?}" "$ENUM_LABELS_WANT" "${GES:-?}" "$ENUM_SEED_ROWS"
  if [ "${GEH:-x}" != "1" ] || [ "${GEB:-x}" != "1" ] || [ "${GEC:-x}" != "$ENUM_LABELS_WANT" ]; then
    bad "enum 이 기대와 다르다 — [$ENUM_VALUE] ${GEH:-?} · [$ENUM_BEFORE] ${GEB:-?} · 값 수 ${GEC:-?}"
    say "      🔴 **수가 늘었다고 값이 생긴 것이 아닙니다.** 멈추고 사람이 보세요."
    stop "**아무것도 안 바꿨습니다.**"
  fi
  ok "enum 값 ${ENUM_VALUE} 가 실제로 있다 (새 앱이 쓸 값을 DB 가 안다)"
  if [ "${GES:-x}" = "$ENUM_SEED_ROWS" ]; then
    ok "공수시간이 ${ENUM_SEED_ROWS}줄 있다 (설정 화면이 비지 않는다)"
  else
    hm "공수시간이 ${GES:-?}줄입니다 — ${ENUM_SEED_ROWS}줄을 기대했습니다"
    say "      🔵 **장비 종류가 늘거나 줄었으면 정상**입니다 — ✗ 는 안 냅니다."
    say "      🔴 **0 이면 설정 화면이 텅 빕니다** — 그때는 멈추고 사람이 보세요."
  fi
  # 🔴 관문 ①-3 — **이번 판의 칸 둘이 실제로 있는가.**
  #    🔴 **그 칸이 없으면 새 앱의 견적서·공수시간 화면이 42703 으로 터진다.**
  GNC=0; GNC_SEEN=0
  while IFS='|' read -r BOX DB T C TY NU MSG; do
    [ -n "${BOX:-}" ] || continue
    GNC_SEEN=$((GNC_SEEN+1))
    n=$(has_column "$BOX" "$DB" "$T" "$C")
    [ "${n:-0}" = "1" ] && GNC=$((GNC+1)) || printf '      🔴 없는 칸: %s.%s\n' "$T" "$C"
  done <<ENDGNC
$(rows_of "$NEWCOLS")
ENDGNC
  printf '  본 칸 %s / %s · 있는 칸 %s\n' "$GNC_SEEN" "$NEWCOLS_WANT" "$GNC"
  if [ "$GNC_SEEN" != "$NEWCOLS_WANT" ] || [ "$GNC" != "$NEWCOLS_WANT" ]; then
    bad "칸이 ${GNC}/${NEWCOLS_WANT} 개다 — 🔴 **${AS_VOL_LAST} 이 안 돌았습니다**"
    say "      🔴 **수가 맞는다고 칸이 있는 것이 아닙니다.** 멈추고 사람이 보세요."
    stop "**아무것도 안 바꿨습니다.**"
  fi
  ok "이번 판의 칸 둘이 다 있다 (새 앱이 읽을 칸을 DB 가 안다)"
  # 🔴 관문 ①-4 — **안 바뀌어야 하는 여섯 집**이 그대로인가
  if [ "$DBKEEP" != "KEEP" ]; then
    bad "안 바뀌는 집의 상태가 $DBKEEP 다 — KEEP 이어야 한다"
    say "      🔴 이 배포본은 **A/S 말고는 어느 집에도 .sql 을 안 올립니다.**"
    stop "**아무것도 안 바꿨습니다.** 사람이 보세요."
  fi
  ok "안 바뀌는 여섯 집이 전과 같다"

  # 🔴 관문 ② — 도구가 새 판인가(--migrate 가 돌았는가)
  if [ "$PHASE_TOOL_NEW" != "$TOOLS_WANT" ]; then
    bad "도구가 ${PHASE_TOOL_NEW}/${TOOLS_WANT} 만 새 판이다 — --migrate 가 안 돌았다"
    say "      🔴 --migrate 가 **덤프를 뜨고** · **묶음을 볼륨에 풀고** · **도구 태그를 갈고**"
    say "         · **db:migrate 로 한 장을 올립니다.** 그 넷을 건너뛰지 마세요."
    stop "먼저 --migrate 를 돌리세요. **아무것도 안 바꿨습니다.**"
  fi
  ok "도구가 새 판이다 (--migrate 가 돌았다)"

  # 🔴 관문 ③ — **--no-deps 를 쓰므로 DB 를 직접 잰다**
  say ""
  if ! go_gate "$AS_DB_MIGS_WANT"; then stop "**아무것도 안 바꿨습니다.** DB 부터 보세요."; fi

  say ""
  say "── 7-ㄱ. compose 사본"
  backup_compose

  say ""
  say "── 7-ㄴ. 🔴 image: 줄 **하나**를 바꾼다 (아직 안 띄운다)"
  BEFORE_LINES=$(grep -c '^ *image:' "$CF" || true)
  if ! swap_apps new; then
    bad "앱 줄을 다 못 바꿨다 — 되돌립니다"
    cp -a "$BK" "$CF" && say "compose 를 사본으로 되돌렸습니다: $BK"
    stop "**컨테이너는 하나도 안 건드렸습니다.**"
  fi
  AFTER_LINES=$(grep -c '^ *image:' "$CF" || true)
  printf '  image: 줄 수 — 전 %s · 후 %s (같아야 한다)\n' "${BEFORE_LINES:-?}" "${AFTER_LINES:-?}"
  [ "${BEFORE_LINES:-x}" = "${AFTER_LINES:-y}" ] && ok "image: 줄 수가 그대로다 (줄을 더하거나 지우지 않았다)" \
    || bad "image: 줄 수가 달라졌다 — 사람이 보세요"
  if dcu config >/dev/null 2>&1; then ok "compose 가 아직 읽힌다"
  else
    bad "compose 가 **안 읽힌다** — 되돌립니다"
    cp -a "$BK" "$CF" && say "compose 를 사본으로 되돌렸습니다: $BK"
    stop "**컨테이너는 하나도 안 건드렸습니다.**"
  fi

  say ""
  say "── 7-ㄷ. ⏱ **여기서부터 정지 창** — 앱 **하나**를 띄운다 (40~60초)"
  T0=$(date +%s)
  UP_N=0; UP_SEEN=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    SVC=$(field "$r" 2); CN=$(field "$r" 3); NEW=$(field "$r" 4)
    PORT=$(field "$r" 7); NAME=$(field "$r" 8)
    UP_SEEN=$((UP_SEEN+1))
    printf '\n    ── %s/%s  %s\n' "$UP_SEEN" "$SITES_WANT" "$NAME"
    if up_one "$SVC" "$CN" "$PORT" "$NAME" "$NEW"; then
      UP_N=$((UP_N+1))
    else
      bad "$NAME 가 안 섰다 — **여기서 멈춥니다**"
      say "      🔴 되돌리려면: bash $0 --rollback  (앱 **하나**를 되돌립니다)"
      say "      🔴🔴 **DB 는 안 되돌아갑니다** — enum 값과 칸이 남고 **UPDATE 둘도 남습니다.**"
      say "         🔵 옛 앱은 **새 칸을 안 읽어** 깨지지는 않습니다."
      say "         🔴 다만 공수시간이 ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 으로 덮인 뒤라 **기본 작업비가 달라 보입니다.**"
      say "      🔵 **나머지 아홉 집은 이번에 안 건드립니다** — 그대로입니다."
      stop "compose 사본: $BK · 덤프: $BKDB"
    fi
  done <<ENDUP
$(rows_of "$SITES")
ENDUP
  T1=$(date +%s)
  printf '\n  ⏱ 정지 창 약 %s초 (앱 %s곳 · 본 것 %s)\n' "$((T1 - T0))" "$UP_N" "$UP_SEEN"
  [ "$UP_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 띄웠다 (표본이 비지 않았다)" \
    || bad "앱을 ${UP_SEEN}곳만 띄웠다"

  final_checks
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '\n%s\n' "══════════════════════════════════════════════════════════════"
  printf '%s\n' "🔴 **배포 뒤에 눈으로 볼 곳 — A/S 관리 한 집** (갈래 일곱)"
  printf '%s\n' "══════════════════════════════════════════════════════════════"
  printf '%s\n' "  🔵 **다른 여덟 사이트는 한 글자도 안 달라집니다** — 이번 판은 A/S 관리만"
  printf '%s\n' "     올립니다. 🔴 **거기서 뭔가 달라졌으면 이 배포가 옆으로 샌 것**입니다."
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄱ) 공수시간 — 「조사」가 인수 검사 · 출하 검사로 갈렸다**"
  printf '%s\n' "  ① 관리자로 **설정 → 수리 공수시간**을 여세요."
  printf '%s\n' "     **인수 검사 · 출하 검사**가 **따로** 보여야 하고, 장비 셋 모두"
  printf '%s\n' "     **인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT}** 으로 들어가 있어야 합니다(${AS_VOL_LAST} 의 UPDATE ① 이 못 박았습니다)."
  printf '%s\n' "     🔴 **출하 검사 칸이 비어 있으면 그 UPDATE 가 안 돈 것**입니다 — --count 로 보세요."
  printf '%s\n' "  ② 🔴🔴 **총액이 전과 달라진 장비가 있습니다** — T/C 는 통전·서류가 「없음」이라"
  printf '%s\n' "     ${AS_INV_HOURS_WANT}+${AS_OUT_HOURS_WANT}=13h 가 됩니다(전 22h). **의도한 변화**입니다(2026-12-10 결정)."
  printf '%s\n' "  ③ **출하 검사 작업 목록은 비어 있는 것이 맞습니다** — 사람이 화면에서 채웁니다"
  printf '%s\n' "     (같은 트랜잭션에서 새 enum 값을 못 써 씨앗 줄을 안 넣었습니다 — ${AS_VOL_LAST} 주석)."
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄴ) 견적서 — 인수/출하를 따로 뺄 수 있다**"
  printf '%s\n' "  ④ 견적서를 열어 **인수 검사 제외 · 출하 검사 제외**가 **따로** 있는지 보세요."
  printf '%s\n' "  ⑤ 🔴 **옛 견적서 중 「조사 제외」가 켜져 있던 장은 출하 제외도 함께 켜져 있어야**"
  printf '%s\n' "     합니다(${AS_VOL_LAST} 의 UPDATE ② — 휴지통에 든 장도 함께 켰습니다)."
  printf '%s\n' "  ⑥ **수리 작업을 하나도 안 고른 견적서**를 인쇄 미리보기로 열면"
  printf '%s\n' "     **「2) 수리작업」 구역이 통째로 안 보여야** 합니다."
  printf '%s\n' ""
  printf '%s\n' "  🔵 **ㄷ) 수리건 첨부 — 갈래 다섯이 빠졌다**"
  printf '%s\n' "  ⑦ 수리건 상세의 **첨부 갈래 드롭다운**에서 걷어낸 다섯이 **안 보여야** 합니다."
  printf '%s\n' "     🔴 **이미 그 갈래로 올라간 파일은 그대로 보여야** 합니다 — 안 보이면"
  printf '%s\n' "        걷어내기가 **읽는 쪽까지 막은 것**이니 멈추고 알리세요."
  printf '%s\n' ""
  printf '%s\n' "  🔵 **ㄹ) 파일 — 줄여받기와 연락서 저장**"
  printf '%s\n' "  ⑧ 줄여받기 창에 **「원본 용량으로」**가 있고, 목표 용량 기본값이"
  printf '%s\n' "     **한 장당 40KB** 로 떠야 합니다."
  printf '%s\n' "  ⑨ **[DATA에 저장]이 [연락서에 저장]으로** 바뀌었고, 누르면 **줄여받기 창을 거쳐**"
  printf '%s\n' "     **폴더 고르기 창**이 떠야 합니다."
  printf '%s\n' "  ⑩ 폴더 고르기 창에서 **탐색기처럼 들어갔다 나올 수 있고** · **새 폴더를 만들 수**"
  printf '%s\n' "     있고 · **여러 장을 한 번에** 넣을 수 있어야 합니다."
  printf '%s\n' "  ⑪ 🔴 **올린 파일이 공유폴더로 바로 가지 않습니다** — 올리기만 하면 공유폴더에"
  printf '%s\n' "     안 생기는 것이 **이번 판에서는 맞습니다**(⑨ 를 눌러야 갑니다)."
  printf '%s\n' "     🔴🔴 **경로 예산이 218자에 꽉 차 있습니다** — 깊은 폴더에 긴 이름으로"
  printf '%s\n' "        넣어 보고 **실제로 파일이 생기는지** 한 번 확인하세요."
  printf '%s\n' ""
  printf '%s\n' "  🔵 ⑫ **지난 판들이 그대로 있는지도 보세요**(뒷걸음 눈 확인) —"
  printf '%s\n' "     ㄱ) 🔴 **메뉴바와 종이 보이는지.** 안 보이면 **먼저 다시 로그인해 보세요** —"
  printf '%s\n' "        서버를 껐다 켜면 쿠키가 안 맞습니다."
  printf '%s\n' "        🔵 공용 묶음(vendor/dss-ui)은 **이번에 안 움직였습니다.**"
  printf '%s\n' "        🔴🔴 **vendor/dss-core 는 움직였습니다**(dadb200b → 9843b655) — 새 칸 둘과"
  printf '%s\n' "           enum 값이 거기서 옵니다. 🔵 그래서 도구 태그를 먼저 갈았습니다."
  printf '%s\n' "     ㄴ) **알림을 눌렀을 때 그 화면으로 가는지**(일흔여덟째가 올린 것)."
  printf '%s\n' "     ㄷ) **수리건 목록 · 내자 납기요청일 줄**이 평소대로 뜨는지."
  printf '%s\n' ""
  printf '%s\n' "🔴 **다음에 할 일 둘**"
  printf '%s\n' "  ㄱ) 🔵 **README 의 기준 SHA 표를 27ff51d 로 올리세요** — 다음 판이 그것을 봅니다."
  printf '%s\n' "     🔵 그리고 **구운 tar 둘의 바이트**도 적어 두세요(다음 판의 크기 견주기가 씁니다)."
  printf '%s\n' "     🔴 **묶음(as-migrations.tar.gz)의 바이트와 md5 도** 적어 두세요 — 다음 판의"
  printf '%s\n' "        OLD_MIGTAR_SIZE·OLD_MIGTAR_MD5 가 됩니다(같은 이름이라 그것으로만 가립니다)."
  printf '%s\n' "  ㄴ) 🔴 **PO 가 모르는 것이 여덟**이 됐습니다(머리말). PO 를 다시 여는 날 한 묶음으로"
  printf '%s\n' "     이식하세요 — 🔵 **PO 는 dss_as 스키마를 함께 씁니다**(칸 둘이 그쪽에도 보입니다)."
  printf '%s\n' ""
  printf '%s\n' "🔴 **되돌리기**: bash $0 --rollback  (앱 **하나**를 옛 태그로 되돌립니다)"
  printf '%s\n' "   🔵 도구 **하나**는 새 판 그대로 둡니다."
  printf '%s\n' "   🔴🔴 **이번 판은 되돌리기가 깨끗하지 않습니다** — **DB 가 바뀌었습니다.**"
  printf '%s\n' "      🔵 78~82번은 다섯 판 연속 0건이라 「앱만 되돌리면 끝」이었습니다."
  printf '%s\n' "      🔴 이 판은 되돌려도 **enum 값 ${ENUM_VALUE} 와 칸 둘이 DB 에 남습니다.**"
  printf '%s\n' "      🔵 **남아도 옛 앱은 안 깨집니다** — 그 값도 칸도 안 읽습니다."
  printf '%s\n' "      🔴🔴 **그러나 UPDATE 둘은 자리로 안 돌아갑니다** — 83번까지와 다른 점입니다."
  printf '%s\n' "         공수시간이 ${AS_INV_HOURS_WANT}·${AS_OUT_HOURS_WANT} 으로 덮였고, 옛 견적서의 제외 표시도 켜졌습니다."
  printf '%s\n' "         🔴 **옛 앱으로 돌아가면 기본 작업비가 전과 다르게 보입니다.**"
  printf '%s\n' "      🔴 정말 없애야 하는 날 쓸 것은 **덤프**입니다: $BKDB"
  printf '%s\n' "   🔵 **나머지 아홉 집은 되돌리기에도 안 들어갑니다**(이번에 안 건드렸습니다)."
  printf '%s\n' "   🔵 덤프: $BKDB · compose 사본: $BK"
  printf '%s\n' "  다음: bash $0 --count  ← 올린 뒤 수를 재어 앞의 수와 맞대세요"
  printf '%s\n' "        🔵 **달라지는 자리는 둘**입니다 — ⑤ 출하 검사가 빠진 견적서(0 → ④ 와 같은 수)와"
  printf '%s\n' "           ② 걷어낸 다섯 갈래의 첨부(🔴 **안 줄어드는 것이 맞습니다** — 읽기는 살려 뒀습니다)."
  printf '%s\n' "        🔴 **그 밖이 달라졌으면 사람이 보세요.**"
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi

# ── 8. --rollback : 앱 **하나**를 되돌린다 ───────────────────────────
#   🔵 82번은 집이 여덟이라 **차례가 뜻을 가졌다**(포털이 가장 늦게 되돌아갔다).
#      🔵 이 판은 하나라 그 걱정이 없다.
#   🔴🔴 **이 판은 되돌리기가 깨끗하지 않다** — DB 가 바뀐다. 아래 글에 적어 두었다.
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--rollback" ]; then
  step "8. --rollback — 앱 **하나**를 옛 태그로 되돌린다"
  say "🔵 **도구는 새 판 그대로 둡니다**(39·41~82번과 같은 판단) — profiles: [tools]"
  say "   라 평소에 뜨지 않고, 옛 앱이 도구를 부르는 일도 없습니다."
  say "🔴🔴 **이번 판은 되돌리기가 깨끗하지 않습니다 — DB 가 바뀌었습니다.**"
  say "   🔵 78~82번은 **다섯 판 연속** 0건이라 「앱만 되돌리면 그 전 상태」였습니다."
  say "   🔴 이 판은 되돌려도 **enum 값 ${ENUM_VALUE} 와 칸 둘(repair_labor_settings.**"
  say "      **outgoing_inspection_hours · quotes.outgoing_inspection_excluded)이 남습니다.**"
  say "   🔵 **남아도 옛 앱은 안 깨집니다** — 옛 코드는 그 값도 칸도 **안 읽습니다.**"
  say "   🔴🔴 **그러나 ${AS_VOL_LAST} 의 UPDATE 둘은 자리로 안 돌아갑니다** — 83번까지와 다릅니다."
  say "      ① 공수시간이 **인수 ${AS_INV_HOURS_WANT} · 출하 ${AS_OUT_HOURS_WANT}** 으로 덮였습니다. 🔴 옛 앱은 출하 몫을"
  say "         못 읽으므로 **기본 작업비가 전보다 줄어 보입니다**(T/C 가 가장 큽니다)."
  say "      ② 옛 견적서의 **출하 검사 제외**가 켜졌습니다. 🔵 옛 앱은 그 칸을 안 읽어"
  say "         화면은 그대로지만, **값은 켜진 채 남습니다.**"
  say "   🔴 **정말 없애야 하는 날 쓸 것은 --migrate 가 뜬 덤프**입니다: $BKDB"
  say "🔴 **되돌리면 이 판의 갈래 일곱이 통째로 사라집니다** — 전부 코드에 있습니다:"
  say "   인수/출하 가르기 · 견적서의 제외 둘 · 첨부 갈래 다섯 걷어내기 · 원본 용량으로 ·"
  say "   올린 파일이 공유폴더로 바로 안 감 · 연락서에 저장 · 폴더 탐색기 고르기 ·"
  say "   수리작업 없는 견적서의 2) 구역 빼기."
  say "   🔴🔴 **칸은 남는데 그것을 쓰는 코드만 사라집니다** — 출하 검사 몫이"
  say "      **옛 앱에서는 안 읽힙니다.** 🔵 자료가 깨지는 것은 아니고 다시 올리면 읽힙니다."
  say "🔵 **나머지 아홉 집은 되돌리기에도 안 들어갑니다**(이번에 안 건드렸습니다)."
  say "🔴 **--no-deps 로 띄웁니다** — 되돌릴 때도 DB 를 Recreate 하면 안 됩니다."
  say ""
  # 🔴 **기대값을 지금 값으로 넘긴다** — --rollback 은 적용 전에도 뒤에도 올 수 있다.
  #    여기서 재는 것은 「수가 맞는가」가 아니라 **「DB 가 실제로 답하는가」**다.
  RBWANT=$(mig_count dss-pg-app dss_as)
  if [ -z "${RBWANT:-}" ]; then
    bad "dss-pg-app 에서 dss_as 마이그레이션 수를 못 읽었다"
    stop "**아무것도 안 바꿨습니다.** DB 부터 보세요."
  fi
  say "지금 dss_as 는 ${RBWANT} 입니다 (🔴 **적용 전 ${AS_DB_MIGS_WAS} · 뒤 ${AS_DB_MIGS_WANT}** — 이 판은 값이 갈립니다)"
  if [ "${RBWANT}" = "$AS_DB_MIGS_WANT" ]; then
    say "   🔵 **${AS_DB_MIGS_WANT} 입니다 — --migrate 가 이미 돌았습니다.** 되돌려도 그 수는 그대로입니다."
  fi
  if ! go_gate "$RBWANT"; then stop "**아무것도 안 바꿨습니다.** DB 부터 보세요."; fi
  say ""
  backup_compose
  if ! swap_apps old; then
    bad "앱 줄을 다 못 되돌렸다"
    stop "compose 사본: $BK — 사람이 보세요"
  fi
  if dcu config >/dev/null 2>&1; then ok "compose 가 아직 읽힌다"
  else
    cp -a "$BK" "$CF"; stop "compose 가 깨져 사본으로 되돌렸습니다: $BK"
  fi
  T0=$(date +%s); RB_N=0; RB_SEEN=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    SVC=$(field "$r" 2); CN=$(field "$r" 3); OLD=$(field "$r" 5)
    PORT=$(field "$r" 7); NAME=$(field "$r" 8)
    RB_SEEN=$((RB_SEEN+1))
    printf '\n    ── %s\n' "$NAME"
    up_one "$SVC" "$CN" "$PORT" "$NAME" "$OLD" && RB_N=$((RB_N+1))
  done <<ENDRB
$(rows_of "$SITES")
ENDRB
  T1=$(date +%s)
  printf '\n  ⏱ 약 %s초 · 되돌린 집 %s / %s (본 것 %s)\n' "$((T1 - T0))" "$RB_N" "$SITES_WANT" "$RB_SEEN"
  [ "$RB_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 봤다" \
    || bad "앱을 ${RB_SEEN}곳만 봤다 — SITES 표가 깨졌다"
  final_checks
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '%s\n' "🔵 앱 **하나**를 옛 판으로 되돌렸습니다. 도구 **하나**는 새 판 그대로입니다."
  printf '%s\n' "   🔵 옛 태그: $(field "$(row_by_key "$SITES" as)" 5)"
  printf '%s\n' "   🔴 **되돌린 뒤 1절은 「단계 MID · DB DONE」으로 보입니다** — 그것은"
  printf '%s\n' "      **--migrate 만 돌린 상태와 똑같은 모양**입니다(앱 옛 판 · 도구 새 판)."
  printf '%s\n' "      🔵 **DB 로는 둘을 못 가립니다** — 가르는 길은 **로그 파일 이름**입니다:"
  printf '%s\n' "      deploy84-go-… 뒤에 deploy84-rollback-… 이 있으면 **되돌린 것**입니다."
  printf '%s\n' "   🔴🔴 **DB 는 안 되돌아갔습니다** — dss_as 는 ${AS_DB_MIGS_WANT} 그대로이고"
  printf '%s\n' "      enum 값 ${ENUM_VALUE} 와 칸 둘도 남아 있습니다."
  printf '%s\n' "      🔵 **옛 앱은 그것들을 안 읽어 깨지지 않습니다.**"
  printf '%s\n' "      🔴🔴 **다만 공수시간과 옛 견적서의 제외 표시는 덮인 채입니다** — 83번까지와"
  printf '%s\n' "         다른 점입니다(그 판들은 더하기만 했습니다)."
  printf '%s\n' "      🔴 정말 없애야 하면 덤프로 되돌리세요: $BKDB"
  printf '%s\n' "         🔴 **그것은 DB 를 통째로 덮는 일입니다** — 되돌리는 동안 쌓인 수리건·견적서가"
  printf '%s\n' "            있으면 **그것도 함께 사라집니다.** 사람이 정하세요."
  printf '%s\n' "   🔴 **도구 태그는 안 되돌아갑니다** — 새 판이 맞습니다(공용 스키마가 그 안에 있고"
  printf '%s\n' "      DB 는 이미 ${AS_DB_MIGS_WANT} 입니다)."
  printf '%s\n' "   🔵 **볼륨($MIGDIR)도 안 되돌립니다** — ${AS_VOL_SQL_WANT}장 그대로가 맞습니다"
  printf '%s\n' "      (옛 볼륨 사본은 place_migs 가 치워 둔 자리에 있습니다)."
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi
