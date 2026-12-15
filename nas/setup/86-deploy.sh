#!/bin/bash
# dss-deploy/nas/setup/86-deploy.sh — 여든두째 배포 (2026-12-14)
#
# 🔴 **NAS 에서 돈다.** DSM 터미널에서 sudo -i 뒤에 부른다.
#     bash /volume1/dss/setup/86-deploy.sh            ← --check (기본 · 아무것도 안 바꾼다)
#     bash /volume1/dss/setup/86-deploy.sh --count
#     bash /volume1/dss/setup/86-deploy.sh --preload
#     bash /volume1/dss/setup/86-deploy.sh --migrate  🔵 **DB 는 안 바뀐다**(.sql **0건**) ·
#                                                     🔴 **도구 태그가 간다**
#     bash /volume1/dss/setup/86-deploy.sh --go
#     bash /volume1/dss/setup/86-deploy.sh --rollback
#
#   🔴 **DSM 터미널은 긴 명령을 잘라 먹는다.** 그래서 NAS 것은 **스크립트 파일로
#      올리고 md5 를 맞댄다** — 이 파일은 돌 때 **제 md5 를 스스로 찍는다.**
#      개발 PC 에서 「Get-FileHash -Algorithm MD5 86-deploy.sh」 로 찍은 값과
#      **눈으로 맞대고** 나서 모드를 쓰기 시작하라. 다르면 **올리다 잘린 것**이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **맨 먼저 — 어느 판을 왜 베꼈는가**
# ══════════════════════════════════════════════════════════════════════
#   이 파일은 **85-deploy.sh(여든한째 · 2026-12-14)를 복사해 값을 고친 것**이다
#   (2026-11-19 결정 — 「배포본은 복사하고 값만 고친다. 검사는 하나도 안 뺀다.
#   diff 가 곧 검수다」).
#   🔴 **검수하는 길은 「diff 85-deploy.sh 86-deploy.sh」 하나다.**
#
#   ── 🔵 **85번을 베낀 까닭 — 집도 꼴도 같다** ─────────────────────────
#   85번은 **이번과 같은 집**(A/S 하나)이고 **같은 모양**이다: 앱 1 + 도구 1 ·
#   .sql 이 **볼륨**에서 돈다 · db:preflight 를 부른다 ·
#   안 건드리는 집 아홉 · 안 바뀌는 DB 여섯. 🔵 그래서 **고친 줄이 적다.**
#   🔴 **83번(휴가)에서 베끼지 마라** — 그 판은 .sql 이 **이미지 안**에서 돌고
#      묶음도 db:preflight 도 없다. 그 꼴을 A/S 에 들이대면 **가짜 ✗** 가 난다.
#   🔵 **다만 「마이그레이션 0건」의 꼴은 82-deploy.sh 가 본보기다** — 그 판이
#      전 = 후 인 DBPHASE 와 「묶음을 안 푸는」 --migrate 를 겪었다. 2·3·6절의
#      뒤집힌 자리는 **그 판의 뜻**으로 되돌렸다.
#
#   ── 🔴 85번과 **다른 것 여덟** ───────────────────────────────────────
#        | 85번(여든한째)          | 86번(이번)
#     집  | 하나(A/S 관리 · dss-as) | 🔵 **하나**(A/S 관리 · dss-as)
#     도구 | 하나(A/S 도구)          | 🔵 **하나**(A/S 도구)
#     tar  | 둘 + 묶음 하나          | 🔴 **둘** — 🔵 **묶음 없음**
#     DB   | 1건(.sql 137 → 138)     | 🔵🔵 **0건**(.sql **138 그대로**)
#     DBPHASE| TODO → DONE 으로 갈렸다 | 🔵 **늘 DONE** (전 = 후)
#     서브모듈| dss-core 가 세 번 움직임 | 🔵 **안 움직임** — 검사의 뜻이 **뒷걸음**으로
#     2-ㄱ-3/4| 「적용 전 없고 뒤에 생긴다」 | 🔵 **「늘 있어야 한다」**(85번이 만든 표·칸)
#     --migrate| 묶음 풀기 + 도구 태그   | 🔵 **도구 태그만**(묶음은 안 푼다)
#
#   ── 🔵 **이 판이 85번보다 가벼운 자리 — DB 가 한 글자도 안 바뀐다** ──
#   85번은 표 `customer_portal_form_settings` 를 하나 만들었다(CREATE TABLE 1).
#   🔵 **이 판은 .sql 이 0장**이다 — 올릴 문장 자체가 없다.
#   🔴 **DBPHASE 는 늘 DONE 이다**(138 = 138). 🔴 **TODO 가 나오면 그것이 결함이다** —
#      2-ㄱ 이 그 가지를 ⚠️ 로 찍고 사람에게 넘긴다(82-deploy.sh 의 꼴).
#   🔵 **되돌리기가 깨끗하다** — --rollback 은 앱만 되돌리고 **DB 자국이 없다.**
#      🔴 다만 **「조인 고침」도 함께 되돌아간다**(아래 갈래 ㄴ) — 그 값을 재 보라.
#
#   ── 🔵🔵 **85번의 검사 하나가 「뒷걸음」으로 뜻이 뒤집혔다** ──────────
#   🔵 **vendor/dss-core 가 이번에는 한 칸도 안 움직인다**(b0fd9e0d 그대로 ·
#      범위의 vendor/ 변경 0줄)[실측 2026-12-14 · git ls-tree].
#   🔴 **그래도 그 검사를 지우지 않았다** — 되감기면 85번이 올린 **견적서 목록 화면**이
#      통째로 사라지는데 **오류가 한 줄도 안 난다.**
#   🔵 그래서 **--preload 가 구운 결과에서 재는 자리 둘**을 그대로 들고 있고,
#      뜻만 「**새 핀이 구워졌는가**」 → 「**아직 있는가**」로 바뀐다:
#     ㄱ) **앱 번들** — CORE_BUNDLE_MARK(검색칸 placeholder 전문). 옛 핀(9843b655)의
#        그 글자는 「… 품명」에서 끝난다 — 되감긴 핀을 구우면 **0** 이 된다.
#        🔴 **APPMARKS 에 안 넣었다** — 85-build.sh·86-build.sh 의 5-ㅂ 이 그 표를
#           **src/ 만** 훑어서 vendor/ 의 글자는 기준도 지금도 0 이 되기 때문이다.
#           🔵 그래서 **판정에 쓰는 표식 수(MARKS_JUDGE)에도 안 들어간다.**
#     ㄴ) **도구 이미지** — AS_KEY_FILES 의 **vendor/dss-core/src/ui/quotes/**
#        **quote-list-sort.ts**. 옛 핀에 **아예 없는 파일**이라, 되감긴 핀을 구우면
#        그 줄이 **먼저 no 로** 떨어진다.
#   🔴🔴 **그 둘이 ✓ 라고 「이번 판이 뭔가 올렸다」로 읽지 마라** — **어제 것이 그대로
#      있다**는 뜻이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **「왜 없는가」를 적어 두는 절 다섯**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **휴가 · 포털 · 개선요청 · 게시판 · 재고 · 계측기 · 승인함이 올라가지 않는다.**
#      일곱 집은 **이번 범위에 한 줄도 없다**[실측 2026-12-14].
#      🔵 **그 집들은 「안 건드리는 집」으로 내려가 있다** — KEEP_BOXES 가 아홉이고
#         MIGS_KEEP 이 여섯이다. 🔴 **안 재는 것이 아니라 「안 달라졌는가」를 잰다.**
#      🔴 다시 올리는 판에서는 **82-deploy.sh 에서 통째로 되살려라** — SITES·TOOLS·
#         TARS·tar2tag 네 자리와 집마다 다른 자리 다섯(drizzle 도는 자리 · vendor ·
#         scripts · public · 도구 스테이지 유무)을 함께 옮겨야 한다.
#   ⓪ 🔴🔴 **묶음(as-migrations.tar.gz)을 안 보낸다 — 이 판에서 멈춘 것이다.**
#      이번 범위의 drizzle/ 변경이 **0줄**이고 새 .sql 이 **0장**이다[실측 2026-12-14].
#      볼륨은 이미 **138장**이라 풀 것이 없다.
#      🔴🔴 **절은 하나도 안 지웠다** — MIGDIR·MIGTAR 변수 · place_migs() ·
#         3-ㄴ 의 묶음 절 · --migrate 의 6-ㄷ 가 **한 벌**로 남아 있고,
#         **AS_VOL_NEW_WANT 가 0 이면 돌아서는 관문**이 그 앞을 막는다.
#         🔵 **82-deploy.sh 가 똑같이 했다.** 1건이 생기는 날 **AS_VOL_NEW 와
#            AS_VOL_NEW_WANT · MIGTAR_SIZE · MIGTAR_MD5** 만 채우면 넷이 다시 돈다.
#      🔴 **그래서 3-ㄴ 의 뜻이 85번과 뒤집힌다** — 85번은 「묶음 지문이 맞는가」를
#         보았고, 이 판은 **「묶음을 안 보냈는가」**를 본다.
#      🔴🔴 **그래도 --migrate 를 건너뛰지 마라** — 그 단계가 **덤프 · compose 사본 ·
#         도구 태그 갈기 · db:preflight · 볼륨/ DB 수 다시 세기**를 한다.
#   ② 🔵 **마이그레이션 묶음 절이 그대로 있다**(84·85번이 83번에게서 되살린 것).
#      **MIGDIR·MIGTAR 변수 · place_migs() · 3-ㄴ 의 묶음 절 · --migrate 의 6-ㄷ** 가
#      **한 벌**이다. 🔴 **하나만 지우면 묶음을 풀고도 볼륨을 한 번도 안 세게 된다.**
#      🔵 **이 판에서는 place_migs() 가 「안 푼다」로 돌아선다**(위 ⓪).
#   ③ 🔴 **db:preflight 를 부른다.** 그 명령은 **A/S 에만 있다**(npm 명령 39개 중 하나 ·
#      package.json:12). 🔵 83번은 그것을 **안 불렀다**(휴가에 없는 명령이라 부르면
#      **Missing script** 로 멈춘다 — 41번의 그 실패).
#      🔴 **다른 집 도구에 이 줄을 베끼지 마라.**
#      🔵 **이 판에서는 그 명령이 「밀린 것이 0건」을 말한다** — 올릴 .sql 이 없으므로
#         **종료 코드 0** 이 맞다.
#         🔴 84번에서는 그 0 이 **안전 신호가 아니었다**(그 판은 UPDATE 가 둘이었고
#         그 잣대는 UPDATE 를 안 본다 — migration-safety.ts:28~32).
#         🔴 **그래도 이 줄로 막지 않는다** — 막는 것은 볼륨·DB 수 관문이다.
#   ④ 🔵 **--count 가 세는 자리가 이 판의 것으로 바뀌었다.** 85번의 ①~⑧ 은 **고객 안내
#      현황 · 양식 설정 표 · 견적서**였다. 🔵 이 판은 **납기요청일 회차의 확정 ·
#      수리 건의 사내 목표 완료일 · 분할 발주 줄**을 센다(이번 갈래 둘이 닿는 자리).
#      🔴 **잣대 검사(없는 값으로 물어 0 이 나오는가)는 하나도 안 뺐다.**
#      🔴 양식 설정 쪽이 다시 바뀌는 판에서는 85-deploy.sh 의 effect_counts 를 가져와라.
#   ⑤ 🔴🔴 **8절(운영에서 달라질 것을 SELECT 로 재는 절)이 없다 — 85번에서 뺀 자리다.**
#      84번이 그 절을 만든 까닭은 **0136 이 운영 자료를 덮어쓰는 UPDATE 를 둘** 들고
#      있어서였다(공수시간 세 줄 · 옛 견적서의 체크). 사람이 `--migrate` 로 갈지를
#      **그 숫자를 보고** 정해야 했다.
#      🔵 **이 판은 .sql 이 0장이다** — 올릴 문장 자체가 없으니 「달라질 값」을 미리
#         잴 것도 없다(85번은 0137 한 장이 **표를 더하기만** 해서 뺐다 — 이 판은
#         한 걸음 더 멀다). [실측 2026-12-14 · 86-build.sh 의 4-ㄴ·4-ㄷ 이 못 박는다]
#      🔴🔴 **같이 뺀 것들**: AS_LABOR_COL_SQL · AS_LABOR_SQL_BEFORE/AFTER ·
#         AS_LABOR_ROWS_WANT · AS_INV_HOURS_WANT · AS_OUT_HOURS_WANT ·
#         AS_HOURLY_RATE_NOTE · AS_QUOTES_*(넷) · AS_DB_PROBE_SQL ·
#         그리고 --migrate 의 **6-ㅅ 안에 있던 UPDATE ①·② 확인 블록**.
#      🔴🔴 **자료를 덮어쓰는 판이 다시 오면 84-deploy.sh 에서 그 전부를 한 벌로
#         되살려라** — 하나만 되살리면 **아무것도 안 재는 ✓** 가 된다.
#      🔵 **4절은 그대로 뒀다**(연락서 폴더 · 양식 폴더 · PO 의 쓰기 권한 · 발주서 폴더) —
#         「한 번 빼면 다시 넣는 사람이 없다」가 이 저장소의 규율이고, 그 넷은 읽기만 한다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 배포가 올리는 것 — 집 하나 · 갈래 둘**
#    🔵🔵 **DB 는 한 글자도 안 바뀐다**(마이그레이션 **0건** · .sql **138장 그대로**)
# ══════════════════════════════════════════════════════════════════════
#   ㄱ) 🔴 **내자 정리에서 [납기일 확정]을 누르면 수리 건의 `사내 목표 완료일`도**
#      **그 날짜가 된다.**
#      · 규칙은 새 도메인 파일 하나가 가진다(domain/confirmed-due-date-target-link.ts).
#      · 쓰는 칸은 **이미 있던** `repair_cases.internal_target_shipment_date` 다 —
#        🔵 **스키마가 한 칸도 안 는다.**
#      · 🔴 **이미 적힌 값을 덮는다** — 선례 둘(출하 완료 전이 · 회차 완료)과 **일부러
#        다른 자리**다. 근거는 **운영 실측 18건**(확정된 수리 건이 전부 이미 차 있었다).
#      · 🔴 못 맞췄을 때는 **읽어야 닫히는 알림**으로 올라간다(확정이 여럿일 때 ·
#        확정 날짜가 인수일보다 이를 때).
#      · 🔴 **[확정 해제]는 그 칸을 안 지운다** — 「확정은 풀렸는데 목표 완료일은
#        남은」 건이 생기는 것이 **정한 것**이다.
#   ㄴ) 🔴🔴 **다른 줄을 세던 질의 둘이 늘 0 이었다 — 조인으로 고친다.**
#      · mutations/domestic-orders.ts 의 applyRepairCaseDueDateLink 와
#        applyRepairCaseShipmentLink.
#      · drizzle 이 **표가 하나뿐인** 질의에서 칼럼을 표 이름 없이 구워, 상관 서브질의
#        안의 `"id"` 가 **서브질의 제 표의 id** 로 풀려 **오류 없이 언제나 0건**이었다.
#      · 🔴 그 탓에 **분할 발주 건에서 다른 줄의 납품 기록이 안 보였고**, 모호로 걸려야
#        할 저장이 **수리 건의 실제 출하일을 말없이 덮었다.**
#      · 🔴🔴 **이 갈래는 화면 글자가 한 글자도 안 바뀐다** — 번들 표식이 없고
#        **도구 이미지의 표식 둘**이 유일한 검사다(86-build.sh 의 5-ㅅ).
#        🔵 운영에서 확인하려면 --count 의 ⑦⑧ 을 보라(분할 발주 줄의 수).
#
# ── 🔴 알고도 안 고친 것 — PO 가 모르는 것이 **아홉으로 늘었다** ──────
#   ① PO 는 납기요청일 회차(domestic_order_due_dates)를 모른다.
#   ② PO 는 납품일 칸(delivered_date·delivered_by)을 모른다.
#   ③ PO 는 회차 승인(due_date_row_order)을 모른 채 같은 표를 고친다.
#   ④ PO 의 vendor/dss-core 핀이 8730c94 라 portal_approval_delegations 를 모른다.
#   ⑤ PO 는 domestic_order_due_dates 의 confirmed_at·confirmed_by 를 모른다.
#   ⑥ PO 에서 PO발행일을 적으면 작업 상태가 안 옮겨진다(예순여덟째 · 2026-11-26 결정).
#   ⑦ PO 의 vendor/dss-core 는 attachment_category 의 DATA 와 표
#      domestic_order_quotes 를 모른다.
#   ⑧ PO 의 vendor/dss-core 는 repair_labor_scope 의 OUTGOING_INSPECTION 과 칸 둘을
#      모른다(여든째가 더한 것).
#   ⑨ 🔴 **여든한째가 더한 것** — PO 의 vendor/dss-core 는 표
#      **customer_portal_form_settings** 와 **견적서 목록 화면의 새 꼴**(인수번호 검색 ·
#      수정시간 정렬)을 모른다.
#      🔵 **PO 는 dss_as 를 함께 쓴다** — 그래서 DB 쪽은 그 집에도 그 표가 보인다.
#      🔵 **그래도 PO 는 안 깨진다** — 더하기만 한 표이고 옛 코드는 그것을 안 읽는다.
#   ⑩ 🔴🔴 **이번 판이 하나를 더한다 — 그런데 이번 것은 vendor 가 아니라 「같은 표」다.**
#      PO 는 **domestic_order_due_dates 를 제 코드로 고친다**(위 ①③⑤). 🔴 그 집은
#      이번에 고친 **applyRepairCaseDueDateLink · applyRepairCaseShipmentLink 를 모르고**,
#      **[납기일 확정] → 사내 목표 완료일** 묶기도 모른다.
#      🔴 **그래서 PO 로 같은 줄을 고치면 수리 건이 안 따라간다** — 오류도 알림도 없다.
#      🔵 **DB 쪽에는 자국이 없다**(이 판은 스키마를 한 칸도 안 건드린다).
#   🔵 **지금은 안전하다** — 운영에서 직원의 PO 접근 권한을 모두 빼 두었다
#      (2026-11-08). 🔴 **PO 를 다시 여는 날 열을 한 묶음으로 이식해야 한다.**
# ══════════════════════════════════════════════════════════════════════
set -uo pipefail
export PATH=/usr/syno/sbin:/usr/syno/bin:/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin

D=/volume1/dss
DOCKER=/usr/local/bin/docker
STAMP=$(date +%Y%m%d-%H%M%S)
CF=$D/deploy/docker-compose.nas.yml
IMGD=$D/images
BK=$D/backups/docker-compose.nas.yml.v82-$STAMP
BKDB=$D/backups/db
# 🔴 **BK 와 같은 v 번호여야 한다** — 59번(쉰다섯째)이 여기를 안 고쳐 v54 로 남긴
#    적이 있다. 아래 1-ㄱ-0 절이 값으로 확인한다.
# 🔵 **85번이 v81 이었다.** 이 판은 **v82** 다(여든두째).
#    🔴 **판정에는 안 쓰이는 값이다**(백업 파일 이름뿐) — 다만 둘이 어긋나면 1-ㄱ-0 이 ✗ 다.
DUMP_VER=v82
INCOMING=$D/setup/incoming
IMG_MIGDIR=/app/drizzle
TPLDIR=$D/as-templates
# 🔴🔴 **MIGDIR · MIGTAR 는 그대로 있다 — 묶음은 A/S 전용이고 이번 판이 그 집이다.**
#    🔵 83번에는 이 둘이 없었다(휴가에는 그 개념이 없다).
#    🔴 **하나만 지우면 묶음을 풀고도 볼륨을 한 번도 안 세게 된다** — place_migs() ·
#       3-ㄴ 의 묶음 절 · 6-ㄷ 가 **한 벌**로 함께 있어야 한다(82-deploy.sh 에서 가져왔다).
#    🔵🔵 **이번 판은 묶음을 안 보낸다**(0건) — 🔴 **그래도 변수를 안 지웠다.**
#       3-ㄴ 이 「**incoming 에 새 묶음이 없는가**」를 이 값으로 보고, place_migs() 가
#       **안 풀고 돌아서는** 자리도 이 값을 쓴다(머리말 「왜 없는가」 ⓪).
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
as|app-as|dss-as|dss-as:7.5|dss-as:7.4|dss-as-7.5.tar|13000|A/S관리
'
SITES_WANT=1

# ══ 🔴 도구 **하나** — **--migrate 가 이 줄을 간다** ═══════════════════
#   열쇠|서비스|새 태그|옛 태그|tar|이름|무엇 때문에 가는가
#   🔵🔵 **이 판에서는 「도구를 가는 것」 하나만 전제다** — 올릴 .sql 이 **0건**이라
#      묶음을 안 푼다. 🔴 **그래도 도구를 꼭 간다** — 바뀐 src/ 11장 안에 도구가
#      **그대로 읽는 mutation(domestic-orders.ts)**과 새 도메인 파일이 있다.
#      안 갈면 운영의 도구가 **옛 몸통**으로 돈다.
#   🔴 1건이 생기는 판에서는 「묶음을 푸는 것」이 함께 전제가 된다 — 안 풀면
#      db:migrate 가 **0건으로 조용히 끝나고** 겉으로는 성공으로 보인다(31·39번).
TOOLS='
astools|tools-as|dss-as-tools:42|dss-as-tools:41|dss-as-tools-42.tar|A/S도구|🔴 **src 11장**(확정→목표 완료일 묶기 · 조인 고침 둘) · 🔵 vendor 는 안 움직임 · 🔵 npm 명령 39→39 · 🔵 .sql 은 0건
'
TOOLS_WANT=1

# ══ 🔴 안 건드리는 **아홉** — 「옆으로 안 샜다」는 증거로 센다 ═════════
#   🔴 상자 이름이다(서비스 이름이 아니다) — 저장소의 compose 사본이 운영보다
#      뒤처져 있어 서비스 이름을 믿을 수 없다(PO 머리말 ⑦).
#   🔵 **아홉 그대로다** — 🔵 **84번과 목록이 글자 하나도 안 다르다**(같은 집이 올라간다).
#      🔴 83번은 **dss-as** 가 들어 있었고 **dss-leave** 가 빠져 있었다 — 거기서 베끼지 마라.
#   🔴 **올라가는 집(dss-as)이 이 목록에 있으면** final_checks 의 맞대기가
#      **가짜 ✗** 를 낸다 — 이미지와 켜진 때가 당연히 달라지므로.
#   🔵 **dss-po 는 그대로 둔다** — 그 집은 dss_as 를 함께 쓰지만 **제 상자**이고
#      이 배포가 그 이미지를 한 글자도 안 건드린다.
KEEP_BOXES="dss-leave dss-inventory dss-board dss-improvements dss-meters dss-approvals dss-auth dss-po dss-rf-trouble"
KEEP_BOXES_WANT=9
KEEP_DB="dss-pg-app dss-pg-auth"
KEEP_DB_WANT=2

# ══ 🔵🔵 DB ① — **움직이는 집 하나** (🔵 전 138 = 후 138 · **안 바뀐다**) ══
#   열쇠|DB상자|DB이름|전(적용 전)|후(적용 뒤)|migrate 명령|도는 자리|이름|도구 이미지 안 .sql
#   🔵🔵 **82번과 같은 꼴로 돌아왔다** — 거기는 여섯 집이 전부 **전 = 후** 였다.
#      🔴 **그래서 DBPHASE 가 늘 DONE 이다** — TODO 가 나오면 그것이 결함이고,
#      2-ㄱ 이 그 가지를 ⚠️ 로 찍는다(82-deploy.sh 의 꼴).
#      🔵 85번은 **137 → 138** 이라 단계가 실제로 갈렸다.
#   🔴 **「전 = 후」라고 이 표를 지우지 않았다** — 「움직이는 집」 자리를 비우면
#      1건이 생기는 날 아무도 그 수를 안 보게 된다.
#   🔴🔴 **아홉째 칸은 「새 도구 이미지 안 .sql 수」다** — 🔴 **A/S 는 0 이다.**
#      그 집만 **볼륨**이 정본이라 이미지 안이 비어 있다. 🔵 83번은 그 칸이 **7**
#      이었다(그 집은 이미지가 정본). 🔴 **그대로 베끼면 멀쩡한 이미지가 ✗** 다.
#      🔵 그래서 A/S 의 db:migrate 는 **그 짝 맞추기를 건너뛰고 볼륨 수로 판정한다**
#         (82-deploy.sh 의 그 가지를 그대로 가져왔다).
#   🔴 **일곱째 칸(도는 자리)이 volume 이다** — img_sql_want() 가 그 칸 하나만 본다.
#   🔴 **운영 A/S DB 는 dss-pg-app 상자 안의 dss_as 다**(개발 PC 도 같은 이름이다).
MIGS='
as|dss-pg-app|dss_as|138|138|db:migrate|volume|A/S관리|0
'
MIGS_WANT=1

# ══ 🔴 DB ② — **안 바뀌어야 하는 집 여섯** ════════════════════════════
#   열쇠|DB상자|DB이름|지금도 뒤에도 이 수여야 한다|사람이 부르는 이름
#   🔴 **어긋나면 이 배포와 무관한 다른 사고다.** 그 자리에서 멈춘다.
#   🔵 **여섯 그대로다** — 🔵 **85·84번과 목록도 수도 글자 하나 안 다르다.**
#      🔴 83번은 **A/S** 가 여기 있었고 **휴가**가 빠져 있었다 — 거기서 베끼지 마라.
#   🔴🔴 **휴가는 7 이다 — 5 가 아니다.** 83번이 2026-12-09 에 0005·0006 을 올렸다.
#      🔴 5 를 적으면 **멀쩡한 운영이 ✗** 가 난다.
#   🔵 수의 출처는 **84번의 운영 실측**이다(2026-12-11 · README 의 「운영 수(뒤)」) —
#      85번이 그대로 통과시켰고 이 배포도 그 여섯 집을 한 글자도 안 건드린다.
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
#   🔵🔵 **customer_portal_form_settings 를 여기 안 넣는 까닭이 바뀌었다.**
#      85번에서는 「적용 전에는 **없는 것이 맞아서**」 안 넣었다. 🔵 이 판에서는
#      **늘 있어야 하는 표**가 맞지만, **2-ㄱ-4 가 그 표를 더 깊게 본다**(칸 수 ·
#      unique 인덱스 · 줄 수까지). 🔴 **두 자리에 같은 질의를 두면 한쪽이 죽어도
#      안 드러난다** — 그래서 **거기 한 자리로 모았고**, 뜻만 **뒷걸음**으로 뒤집었다.
#   🔵 **이 판이 고치는 두 표(domestic_order_due_dates · repair_cases)를 안 넣었다** —
#      그 둘은 **이 배포가 읽고 쓰는 표**라 「사라졌는가」가 아니라 **값이 달라지는가**가
#      과녁이고, 그것은 --count 의 ①~⑧ 이 센다.
KEEP_TABLES='
dss-pg-app|dss_as|repair_case_customer_status|A/S — 고객 안내 상태·비고(🔵 여든한째가 읽기만 하던 표)
dss-pg-app|dss_as|customer_status_options|A/S — 상태 글자의 출처(네 상태 판정의 재료)
dss-pg-app|dss_as|quotes|A/S — 견적서(여든째가 칸 하나를 더한 표)
dss-pg-app|dss_as|domestic_order_quotes|A/S — 일흔셋째가 만든 표
'
KEEP_TABLES_WANT=4

# ══ 🔵🔵 **여든한째가 만든 칸 둘 — 이 판에서는 「늘 있어야」 한다** ═════
#   DB상자|DB이름|표|칸|자료형|NULL 허용|사람이 읽을 말
#   🔴🔴 **85번과 뜻이 뒤집힌 표다.** 거기서는 **적용 전 0 · 뒤 2** 였다.
#      🔵 **이 판에서는 82번처럼 「늘 있어야」 ✓** 다 — DBPHASE 가 늘 DONE 이라
#      아래 고리가 **DONE 가지로만** 돌고, 그 가지가 바로 「둘 다 있어야 한다」다.
#   🔴 **표도 값도 한 글자 안 바꿨다** — 바꾼 것은 **뜻을 적은 글**뿐이다.
#      🔴 **지우지 마라** — 지우면 여든한째의 적용이 되감긴 날 아무도 못 잡는다.
#   🔴 **「있는가」만 보지 않는다** — 자료형과 NULL 허용까지 본다. 같은 이름으로 다른
#      꼴을 만든 것은 「있는가」로 안 갈린다(2026-11-07 에 배운 것).
#   🔴🔴 **둘의 NULL 허용이 다르다** — 🔵 **그래서 이 둘을 골랐다**(섞어 적으면
#      「있는가」로는 안 갈린다):
#      · customer_portal_form_settings.shows_internal_target_date — boolean · **NO**(DEFAULT true)
#      · customer_portal_form_settings.updated_by — uuid · **YES**(비어 있을 수 있다)
#   🔴 **이 판은 칸을 하나도 안 만든다** — 1건이 생기는 판에서는 이 표를 **그 판의**
#      **새 칸**으로 갈아 끼우고, 지금 줄 둘은 KEEPCOLS 쪽으로 내려 보내라.
NEWCOLS='
dss-pg-app|dss_as|customer_portal_form_settings|shows_internal_target_date|boolean|NO|목표 완료일을 내보내는가 (0137 · DEFAULT true)
dss-pg-app|dss_as|customer_portal_form_settings|updated_by|uuid|YES|마지막으로 바꾼 사람 (0137 · 비어 있을 수 있다)
'
NEWCOLS_WANT=2
# ══ 🔴 **전부터 있던 칸 둘** — 뒷걸음 방지 (「없다」만 재지 않는다) ════
#   🔴🔴 **위 표와 이 표가 이 판에서는 같은 뜻이 됐다** — 둘 다 「늘 있어야 한다」다.
#      🔵 **그래도 두 벌을 안 합쳤다** — 위 둘은 **여든한째가 만든 칸**(한 표 안),
#      아래 둘은 **여든째가 만든 칸**(서로 다른 두 표)이다. 🔴 **서로 다른 판·다른 표를**
#      **보는 것이 이 두 표의 값**이다 — 합치면 「엉뚱한 표를 보고 있다」를 못 가른다.
#   🔴🔴 **여든째가 만든 칸 둘을 골랐다** — 그러면 이 줄이 **두 판 전까지 거슬러**
#      뒷걸음을 잰다(84번의 적용이 되감겼으면 여기서 먼저 걸린다).
#   🔵 [실측 2026-12-14 · 개발 DB] customer_portal_form_settings 의 칸은 **5개**다 —
#      2-ㄱ-3 끝이 그 수도 함께 센다. 🔵 이 판에서는 **전에도 뒤에도 5** 다.
#   🔵 **둘을 서로 다른 표에서 고른다** — 한 표만 보면 「엉뚱한 표를 보고 있다」를 못 가른다.
KEEPCOLS='
dss-pg-app|dss_as|repair_labor_settings|outgoing_inspection_hours|integer|YES|출하 검사 공수시간(🔴 여든째가 만든 칸 — 되감기면 여기서 걸린다)
dss-pg-app|dss_as|quotes|outgoing_inspection_excluded|boolean|NO|출하 검사 제외(🔴 여든째가 만든 칸)
'
KEEPCOLS_WANT=2

# ══ 🔵🔵 **여든한째가 만든 표 — 이 판에서는 「아직 있는가」다** ══════
#   🔴🔴 **변수 이름은 TBL_* 그대로다**(85번이 ENUM_* 에서 바꿨다) — 과녁이 **표**다.
#   🔴🔴 **83번에서는 이 자리가 「표(pg_class)」였고 84번은 pg_enum 이었다** —
#      🔵 **85번이 다시 「표」로 되돌렸고 이 판도 그대로다.**
#   🔴🔴 **뜻이 85번과 뒤집혔다** — 거기서는 **적용 전 0 · 뒤 1** 이었고, 여기서는
#      **늘 1** 이다(DBPHASE 가 늘 DONE 이라 DONE 가지로만 돈다).
#      🔴 **그래서 TBL_COLS_WAS 를 0 에서 5 로 올렸다** — 그 값은 TODO 가지가 쓰는데,
#      이 판에서 TODO 가 나오면 그것은 **결함**이고 그때도 기대값은 「5 그대로」다.
#      🔴 0 을 남겨 두면 **그 가지가 거짓을 말한다.**
#   🔵 **같은 줄에서 반대쪽도 센다** — 전부터 있던 표(repair_case_customer_status)는 **늘 1**.
#   🔴 **칸 수도 센다** — 🔵 **전에도 뒤에도 5**. 「있는가」만 재면 **같은 이름으로**
#      **다시 만든 표** 를 못 가른다(2026-11-28 에 배운 것).
#   🔵 **unique 인덱스까지 본다** — 0137 이 넣은 울타리(양식 하나에 줄 하나)다.
TBL_BOX=dss-pg-app
TBL_DB=dss_as
TBL_NAME=customer_portal_form_settings
TBL_BEFORE=repair_case_customer_status
TBL_COLS_WAS=5
TBL_COLS_WANT=5
# 🔴 **그 표가 있는가** — information_schema 를 본다(84번은 pg_enum 이었다 — 과녁이 달랐다).
TBL_HAS_SQL="select count(*) from information_schema.tables where table_schema = 'public' and table_name = '$TBL_NAME'"
# 🔵 전부터 있던 표는 **늘 1** — 반대쪽을 같은 줄에서 센다.
TBL_BEFORE_SQL="select count(*) from information_schema.tables where table_schema = 'public' and table_name = '$TBL_BEFORE'"
# 🔴 **칸 수** — 적용 전 0 · 뒤 5. 모양으로 갈라야 한다.
TBL_COUNT_SQL="select count(*) from information_schema.columns where table_schema = 'public' and table_name = '$TBL_NAME'"
# 🔵 **unique 인덱스가 있는가** — 0137 이 넣는 울타리(form_id 에 줄 하나). 있으면 1.
TBL_INDEX_SQL="select count(*) from pg_indexes where schemaname = 'public' and tablename = '$TBL_NAME' and indexname = 'customer_portal_form_settings_form_id_unique'"
# 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
TBL_PROBE_SQL="select count(*) from information_schema.tables where table_schema = 'public' and table_name = '__dss_probe_no_such_table__'"
# 🔴🔴 **이 판에도 「씨앗 줄」이 없다** — 이 배포는 그 표에 한 줄도 안 넣는다.
#    🔵 83번은 그 자리에서 0005 의 규정 열 줄을 셌고, 84번은 「공수시간이 못 박혔는가」로
#       바꿔 썼다(그 판은 UPDATE 가 둘이었다).
#    🔴🔴 **이 판은 셋 다 아니다** — 표는 **비어 있는 것이 기본**이다. 까닭:
#       「행이 없으면 켬」이 규칙이라, 미리 넣으면 그 기본값 길이 **한 번도 안 돌아**
#       양식이 늘어난 날 처음 돌다가 틀린다(0137 의 머리말 · domain 파일).
#    🔴 **그래서 이 셋은 「줄 수를 찍고 울타리 안인지만」 본다** — ✗ 로 막지 않는다.
#       🔵 사람이 화면에서 끄면 **줄이 는다**(양식이 셋이라 최대 3). 그것은 정상이다.
#    🔵🔵 **여든한째가 어제 올라갔으니 이번에는 0 이 아닐 수 있다** — 그동안 누가
#       화면에서 껐으면 1~3 이다. 🔴 **그것을 결함으로 읽지 마라**(⚠️ 로만 센다).
TBL_ROWS_AFTER=0
TBL_ROWS_MAX=3
TBL_ROWS_SQL="select count(*) from $TBL_NAME"

# ══ 🔴 마이그레이션 안전 잣대 — 62·66·71·81·82번에서 글자 그대로 가져왔다 ══
#   🔴 **잣대가 죽어 있으면 「지우는 문장 0줄」이 아무것도 안 재는 ✓ 가 된다.**
#      🔵🔵 **이번 판은 잴 .sql 이 0장이다** — 묶음을 안 보내므로 3-ㄴ 의 그 고리가
#      **0바퀴**를 돈다. 🔴 **그래도 잣대를 지우지 않았다** — 1건이 생기는 날
#      AS_VOL_NEW 만 채우면 그대로 돈다(82-deploy.sh 가 그 꼴이었다).
#      🔵 **잣대 자신을 재는 표본은 86-build.sh 의 4-ㄱ 에 여덟 개** 있다 — 이 파일은
#         그 잣대를 **쓰기만** 한다.
#      🔴 **UPDATE 는 이 잣대가 안 센다** — 그 수(이 판은 잴 장이 없어 **0**)는
#         86-build.sh 의 4-ㄷ 이 합으로 못 박았다.
DESTRUCTIVE_RE='DROP[[:space:]]+(TABLE|COLUMN|SCHEMA)|TRUNCATE|DELETE[[:space:]]+FROM'
SQL_COMMENT_RE='^[[:space:]]*--'

# ══ 🔴🔴 A/S 마이그레이션 — **볼륨에서 돈다** (휴가와 정반대) ═════════
#   🔴 **83번과 정반대다.** 휴가 도구 이미지는 제 장 수가 들어 있어야 했지만
#      **A/S 도구 이미지는 0장**이어야 한다 — 볼륨이 정본이다.
#   🔴🔴 **그래서 2-ㄷ 의 뜻이 바뀐다** — 83번은 「도구 이미지 안이 몇 장인가」를
#      쟀고, 이 판은 **볼륨이 몇 장인가**를 잰다(82·81-deploy.sh 의 그 절이다).
#   🔵 DB 쪽 수(전 138 · 후 138)는 MIGS 표의 넷째·다섯째 칸이 들고, 아래 둘은
#      그 **스칼라 사본**이다 — 2-ㄱ 이 두 자리를 맞대어 어긋남을 잡는다.
#   🔵🔵 **둘이 같은 수다** — 그래서 DBPHASE 가 **늘 DONE** 이다.
#      🔴 **두 값을 하나로 줄이지 않았다** — 1건이 생기는 날 WANT 만 올리면 된다.
AS_DB_MIGS_WAS=138
AS_DB_MIGS_WANT=138
# ══ 🔵🔵 **볼륨** — 138 그대로 (이번 판은 아무것도 안 푼다) ═══════════
#   🔵 82·81번도 0건이라 **전에도 뒤에도 같은 수**였다. 🔴 84·85번은 실제로 늘었다.
AS_VOL_SQL_WAS=138
AS_VOL_SQL_WANT=138
# 🔵🔵 **이번 판이 올리는 번호가 없다** — 고리가 **0바퀴**를 돈다.
#    🔴 **고리와 표를 지우지 않았다** — 1건이 생기는 날 이 두 줄만 채우면
#       place_migs() · 3-ㄴ 의 묶음 절 · 6-ㄷ 가 **한꺼번에** 다시 돈다.
AS_VOL_NEW=''
AS_VOL_NEW_WANT=0
# 🔴 **「생기면 안 되는 것」은 다음 번호 0138 이다** — 누가 .sql 을 한 장 더 넣었으면
#    여기서 걸린다. 🔴 **「없는가」만 재면 번호가 빗나가도 통과한다** — 반대쪽
#    「있는가」(0137)를 같은 줄에서 함께 센다(70번의 그 규율).
#    🔴🔴 **0137 은 「이번에 푸는 것」이 아니라 「어제 풀린 것」이다** — 그래서 그
#       번호의 뜻이 이 판에서는 **「아직 볼륨에 있는가」**로 바뀐다.
AS_VOL_NEXT=0138
AS_VOL_LAST=0137
# 🔴🔴 **도구 이미지 안은 0장이다** — A/S 만 그렇다(볼륨이 정본).
#    🔵 83번에는 이 값이 없고 AS_DB_MIGS_* 가 그 자리를 겸했다 — 🔴 이 판은
#       **DB 수와 이미지 수가 다르므로** 따로 둔다.
AS_IMG_SQL_WANT=0
# ══ 🔵 **지금 incoming 에 있는 묶음의 지문** — 이번 판은 안 건드린다 ══
#   🔴 [실측] **여든한째가 2026-12-14 에 보낸 138장**짜리가 그대로 있다
#      (85-deploy.sh:391-392 의 MIGTAR_SIZE·MIGTAR_MD5 값이다).
#      🔵 **값이 한 판 밀렸다** — 85번은 여기에 여든째의 137장짜리를 적었다.
#   🔴🔴 **이번 판은 묶음을 안 보낸다** — 그래서 3-ㄴ 의 뜻이 뒤집힌다:
#      **incoming 에 새 묶음이 들어오면 ✗** 다(이름이 같아 사람이 헷갈린다).
#      🔵 **아래 md5 와 같은 것이 남아 있는 것은 맞다** — 어제 풀린 그것이다.
#      🔴 **지우지도 다시 풀지도 마라** — 다시 풀면 아무 일도 안 일어나지만
#         「이번 판이 묶음을 보냈다」는 거짓 기록이 남는다.
OLD_MIGTAR_SIZE=2802229
OLD_MIGTAR_MD5=c3d93311c087a3ae9d8e2054a6b43fec
# 🔵🔵 **이번 묶음의 지문 — 빈 값 그대로 둔다**(이 판은 묶음을 안 만든다).
#    🔴 **채우지 마라** — 채우면 3-ㄴ 이 「새 묶음이 와야 한다」로 돌아서고,
#       place_migs() 가 **어제 것을 다시 푸는** 꼴이 된다.
#    🔴 1건이 생기는 판에서는 [배포본] 86-build.sh --go 의 꼬리말 값을 그대로 옮기고
#       **AS_VOL_NEW · AS_VOL_NEW_WANT 도 함께** 채워라(넷이 한 벌이다).
#    🔴 **NAS 에서 재서 채우지 마라** — 자기가 잰 값으로 자기를 재면 영영 통과한다.
MIGTAR_SIZE=
MIGTAR_MD5=

# ══ 🔴 tar **둘**의 지문 — [배포본] 85-build.sh 가 굽고 **바로 잰 값** ══
#   tar 이름|바이트|md5|Config 지문
#   🔴 **아직 비어 있다 — 굽기 전에 쓴 파일이다.** 86-build.sh --go 가 꼬리말에
#      찍는 **두 줄**로 아래를 통째로 갈아 끼운 **뒤에** scp 하세요.
#   🔴 **이 값을 NAS 에서 재서 채우지 마라.** 그러면 「옮기다 깨졌는가」를 자기가
#      잰 값으로 자기를 재는 꼴이 되어 **영영 통과한다.** 반드시 **구운 쪽**에서 잰다.
#   🔴 비어 있으면 3절이 **--check·--count·--rollback 에서는 ? · --preload·
#      --migrate·--go 에서는 ✗** 로 센다. 🔵 막는 것은 **✗ 뿐이다.**
#      🔴 **쉰세째에는 빈 표가 그대로 NAS 로 올라갔고 --preload 가 ✗ 둘로 멈췄다.**
#   🔵 **지난 판 바이트**(86-build.sh 의 ①번 크기 견주기가 쓰는 값):
#      dss-as-7.4 139982336 · dss-as-tools-41 227719168  (85-deploy.sh:409-412 의 TARS)
#   🔵 **이름만 적고 값 칸은 비워 둔다** — 그래야 3절이 「표가 깨졌다」가 아니라
#      「지문이 비어 있다」로 센다.
#   🔵🔵 **이 판에는 채울 묶음 지문이 없다**(MIGTAR_SIZE·MIGTAR_MD5 는 빈 값 그대로) —
#      🔴 **TARS 두 줄만** 채운다. 🔴 1건이 생기는 판에서는 **묶음 지문 둘도 함께**
#      채워야 한다 — 85번까지는 **TARS 만 채우고 묶음을 빠뜨리면 3-ㄴ 이 ✗** 였다.
TARS='
dss-as-7.5.tar|140006912|bfd61a0a50233299e0ccfb1ecf5ad29f|sha256:a05b2a2bcdb25af889a6c07d2e0e594a38d9cd6f15ffde3f8920ec84caed4d90
dss-as-tools-42.tar|227744256|4c7d35fc1951028178d90a2f39ca62ee|sha256:ab64661f4970ffd2f13dba44e847a8dbe23507338aaa3baad4aa495b82dcef39
'
TARS_WANT=2

# ══ 🔴 tar 이름 → 태그 ════════════════════════════════════════════════
#   🔴🔴 **78번과 80번이 두 판 연속 이 함수를 빠뜨려 --preload 가 멈췄다.**
#      SITES·TOOLS·TARS 는 다 고치고 **여기만 옛 태그로 남아 있었다.**
#      🔴 **경고 주석으로는 안 막힌다**는 것이 두 번 증명됐다 — 3-ㄱ-0 이 **값으로** 잰다.
tar2tag() {
  case "$1" in
    dss-as-7.5.tar)          printf 'dss-as:7.5' ;;
    dss-as-tools-42.tar)     printf 'dss-as-tools:42' ;;
  esac
}

# ══ 🔴🔴 이미지 안에서 쓸 표식 — **기능 셋이 전부 한글** ════════════
#   열쇠|갈래(feature|keep|side)|글자|사람이 읽을 말
#   🔴 **공백이 든 표식이 있고 한글이 여럿이다.**
#      그래서 이 표는 tr -d ' ' 로 읽지 않고 **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴 **전부 리터럴이어야 한다** — 코드 줄에서 따오면 minify 가 지우고, 웹팩이
#      production 에서 **export 이름까지 줄인다**(mangleExports).
#      🔵 71번이 part.drawingNo 로, 82번이 모듈 경로 [kr-holidays] 로 데었다.
#   🔵 **이 판의 셋은 전부 한글 문자열 리터럴**이다 — 못 맞췄을 때 사람에게 보여 주는
#      **안내 문장 둘**과 그 둘의 **첫 머리** 하나.
#      🔴🔴 **ASCII 기능 표식이 하나도 없다**(85번은 둘이었다) — 그래서 1-ㅂ 이 ✗ 면
#      **기능 갈래가 통째로 0** 이 된다. 🔵 대조는 **뒷걸음 쪽 ASCII** 가 맡는다.
#      🔴🔴 **셋이 전부 같은 파일에서 온다**(domain/confirmed-due-date-target-link.ts).
#   🔴🔴 **86-build.sh 의 같은 표와 값이 같아야 한다** — 두 파일 다 **제 APPMARKS 로**
#      **세는 대조 절**을 갖고 있다(여기 3-ㄱ-1 · 거기 5-ㅂ 끝). 🔴 **한쪽 값을 다른**
#      **쪽에 베끼지 마라** — 그 절이 베끼기를 잡는다.
#      🔵 82번에서는 A/S 가 **일부러 달랐다**(build 30 · deploy 31). 이 판은 같은 45 다.
#   🔴🔴 **85번의 기능 일곱이 통째로 뒷걸음으로 내려왔다** —
#      customer_portal_form_settings · preview-excel · 엑셀 비고에 함께 나감 ·
#      설정을 바꾸지 못했습니다 · 새로 올릴 수 없는 칸입니다 · 분류에서 고르기 ·
#      저장 뒤 PDF 도 … 나갑니다. 🔴 **지우지 않았다** — 지우면 그 기능이
#      사라진 날 아무도 못 잡는다. 🔵 85번이 84번의 여섯을 그렇게 내린 것과 같은 일이다.
#   🔵 **이번에도 뺀 것이 하나도 없다** — 84번은 [폴더 이름 (선택)] 을 빼야 했다
#      (주석에만 남아 번들에서 0 이 되는 글자였다).
#   🔴🔴 **갈래 ㄴ(조인 고침)에는 이 표에 올릴 글자가 없다** — 화면 글자가 한 자도
#      안 바뀐다. 🔴 그 갈래는 **도구 표식 둘**이 유일하게 가린다(TOOLMARKS 의 끝 둘).
#   🔴🔴 **공용 묶음(vendor/dss-core)의 글자는 이 표에 없다** — 86-build.sh 의 5-ㅂ 이
#      그 표를 **src/ 만** 훑어서 기준도 지금도 0 이 되기 때문이다. 🔵 그 자리는
#      아래 **CORE_BUNDLE_MARK** 가 맡고 preload_inside 가 **따로** 센다.
#   🔴 feature = 기준 0 → 지금 1 이상 · keep = 둘 다 1 이상 · side = 판정에 안 쓴다
APPMARKS='
as|feature|이 수리 건에는 납기일을 확정한 회차가 여럿입니다.|🔴 **한글 70바이트** · 확정이 여럿일 때 멈추고 말하는 까닭 글
as|feature|사내 목표 완료일에는 반영하지 못했습니다|🔴 **한글 58바이트** · 인수일보다 이른 날짜라 못 넣었을 때의 안내
as|feature|납기일은 확정했습니다|🔴 **한글 31바이트** · 못 맞췄을 때 알림 글의 첫 머리(두 안내가 다 이 말로 시작한다)
as|keep|customer_portal_form_settings|🔵 **ASCII** · 여든한째의 기능 표식이 뒷걸음으로 내려왔다(감사 이력의 targetEntity 값)
as|keep|preview-excel|🔵 **ASCII** · 같은 판의 통로 주소 리터럴
as|keep|엑셀 비고에 함께 나감|🔴 **한글** · 같은 판의 표머리 곁말
as|keep|설정을 바꾸지 못했습니다|🔴 **한글** · 같은 판의 저장 실패 알림
as|keep|새로 올릴 수 없는 칸입니다|🔴 **한글** · 같은 판의 닫힌 칸 안내
as|keep|분류에서 고르기|🔴 **한글** · 같은 판의 드롭다운 이름
as|keep|저장 뒤 PDF 도 엑셀에 저장된 탭 그대로 나갑니다.|🔴 **한글** · 같은 판의 미리보기 안내
as|keep|출하 검사|🔴 **한글** · 여든째의 기능 표식이 뒷걸음으로 내려왔다
as|keep|OUTGOING_INSPECTION|🔵 **ASCII** · 같은 판의 enum 값 리터럴
as|keep|원본 용량으로|🔴 **한글** · 같은 판의 줄여받기 갈래 이름
as|keep|연락서에 저장|🔴 **한글** · 같은 판의 단추 글자
as|keep|이 위치에 저장|🔴 **한글** · 같은 판의 폴더 고르기 단추 글자
as|keep|사내 공유폴더(연락서 폴더)에도|🔴 **한글** · 같은 판의 노란 안내
as|keep|x-rf-service-return-to|🔵 **ASCII** · 일흔여덟째의 머리말 이름
as|keep|sec-fetch-mode|🔵 **ASCII** · 같은 판의 머리말 이름
as|keep|담을 것 없음|🔴 **한글** · 일흔일곱째의 덧말
as|keep|전부 담음|🔴 **한글** · 같은 판의 덧말
as|keep|이 장비의 과거 이력|🔴 **한글** · 같은 판의 과거 이력 상자 제목
as|keep|처음 들어오는 장비입니다|🔴 **한글** · 같은 판의 「이력이 없을 때」 말
as|keep|domestic_order_quotes|🔵 **ASCII** · 일흔셋째가 만든 표 이름 (🔴 src 는 주석뿐 · 리터럴은 vendor/dss-core 에 있다)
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
as|keep|확장자는 원본과 같게 유지됩니다|🔴 **한글** · 일흔한째가 올린 안내 (🔵 84번이 [폴더 이름 (선택)] 대신 세운 자리다)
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
as|side|internalTargetLink|🔵 곁들이 — 🔴 **이 판의 칸 이름**(소스 기준 0 → 지금 5파일). 속성은 minify 가 안 줄이지만 판정에 안 쓴다
as|side|INTERNAL_TARGET_NOT_LINKED_MESSAGE|🔵 곁들이 — 🔴 **export 이름이라 번들에서 사라진다**. 0 이 나오는 것이 오히려 정상이다
as|side|showsInternalTargetDate|🔵 곁들이 — 여든한째의 칸 이름(판정에 안 쓴다)
as|side|UNAUTHENTICATED|🔵 곁들이 — 401 의 code 값(옛 판에도 있다 — 아무것도 안 가린다)
'
# 🔴 **집마다 번들에서 판정에 쓰는 표식 수** (기능 + 뒷걸음. 곁들이는 안 센다)
#    열쇠|그 집에서 판정에 쓰는 표식 수 — 🔵 기능 3 + 뒷걸음 42 = **45**
#    🔵 **CORE_BUNDLE_MARK 는 이 수에 안 들어간다** — APPMARKS 밖의 표식이라
#       preload_inside 가 **따로** 세고 따로 찍는다.
#    🔴🔴 **86-build.sh 의 같은 표와 값이 같아야 한다**(둘 다 45) — 🔴 **한쪽 값을
#       다른 쪽에 베끼지 마라.** 두 파일 다 **제 APPMARKS 로 세는 대조 절**이 있다
#       (여기 3-ㄱ-1 · 거기 5-ㅂ 끝). 🔵 82번에서는 둘이 **일부러 달랐다**(30 · 31).
MARKS_JUDGE='
as|45
'
MARKS_JUDGE_WANT=1

# ══ 🔵🔵 **공용 묶음이 「구운 결과」에 아직 있는가** — 뜻이 85번과 뒤집혔다 ══
#   🔵 **vendor/dss-core 는 이번에 한 칸도 안 움직인다**(b0fd9e0d 그대로).
#      🔴 **그래도 그 안에 여든한째가 올린 견적서 목록 화면이 통째로 들어 있다** —
#      되감긴 채로 구워져도 **오류가 한 줄도 안 나고 화면만 옛날**이다.
#   🔵 **고른 글자는 검색칸 placeholder 전문**이다. [실측 2026-12-14 · 구운 dss-as:7.4 안]
#      옛 핀(9843b655)의 그 글자는 「… 품명」에서 끝난다 — **되감긴 핀을 실으면 0** 이다.
#      🔴 「인수번호」만 세면 안 된다 — 그 낱말은 A/S 소스 여러 곳에 이미 있다.
#   🔴 **APPMARKS 에 안 넣었다**(위 주석) — 넣으면 86-build.sh 의 5-ㅂ 에서 기능 갈래가
#      통째로 ✗ 가 된다. 🔵 두 파일이 **같은 글자를 다른 자리에서** 잰다.
#   🔴🔴 **이 줄이 ✓ 라고 「이번 판이 뭔가 올렸다」로 읽지 마라** — **어제 것이 그대로
#      있다**는 뜻이다. 이번 범위는 vendor/ 를 **0줄** 건드린다.
CORE_BUNDLE_MARK='견적서번호 · 고객사 · 모델명 · L/N · S/N · 신고증상 · 품명 · 인수번호'

# ══ 🔴🔴 **한글 표식 — 판정에 쓰는 것이 서른하나다** (70→…→85 에서 가져왔다) ══
#   🔴 **70-deploy.sh:803-856 이 원본이다.**
#      🔴🔴 **이번 판은 판정에 쓰는 한글이 서른이다**(기능 3 + 뒷걸음 27) — 거기에
#         **CORE_BUNDLE_MARK 도 한글**이라 합이 **서른하나**다.
#         🔵 73번은 여섯, 81번은 여덟, 82번은 열다섯, 83번은 셋, 85번은 스물여덟이었다.
#         🔴🔴 **기능 표식 셋이 전부 한글**이라 경계가 깨지면 **기능 갈래가 통째로 ✗**
#            가 난다(85번에는 ASCII 기능 표식이 둘 있어 그만큼 덜 위험했다).
#         🔵 **대조는 뒷걸음 쪽 ASCII 가 맡는다** — customer_portal_form_settings ·
#            preview-excel · return-candidates · shareDocRelativePath 가 ✓ 인데
#            한글만 0 이면 **검사가 깨진 것**이다.
#   🔵 길은 「보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다」다.
#      🔴 8진 이스케이프로 우회하지 않았다 — 백슬래시 한 겹이 조용히 삼켜지는
#         함정이 적혀 있어 **그 길이 더 위험**하다.
#   🔵 NAS 는 리눅스라 Git Bash 의 인자 번역 함정은 없다. 🔴 그래도 **로케일**은
#      다를 수 있고 DSM 터미널이 긴 명령을 잘라 먹은 적도 있다 — 그래서 잰다.
#   🔵 **표본을 열하나로 골랐다** — 기능 쪽 한글 **셋을 전부** 넣고,
#      🔴🔴 **CORE_BUNDLE_MARK(97바이트 · 이 판에서 가장 긴 글자)**를 넣고,
#      여든한째가 올린 한글 **둘**을 넣고, 뒷걸음 쪽에서 **바이트 길이의 양 끝**을
#      골랐다(13~91바이트). 🔴 잘려 나가는 고장은 **긴 쪽에서 먼저** 드러난다.
#   🔵 [실측 2026-12-14 · 개발 PC] 보낼 바이트: [납기일은 확정했습니다] 31 ·
#      [사내 목표 완료일에는 반영하지 못했습니다] 58 ·
#      [이 수리 건에는 납기일을 확정한 회차가 여럿입니다.] 70 ·
#      [분류에서 고르기] 22 · [엑셀 비고에 함께 나감] 30 ·
#      [반환 요청] 13 · [도번 / 비고] 15 · [담을 것 없음] 17 ·
#      [이 장비의 과거 이력] 27 · [1. 인수 시의 …] 91 · [견적서번호 · … · 인수번호] **97**.
KO_MARKS='
납기일은 확정했습니다
사내 목표 완료일에는 반영하지 못했습니다
이 수리 건에는 납기일을 확정한 회차가 여럿입니다.
분류에서 고르기
엑셀 비고에 함께 나감
반환 요청
도번 / 비고
담을 것 없음
이 장비의 과거 이력
1. 인수 시의 외관과 내부 확인 후 이상이 없는 것을 확인하였습니다.
견적서번호 · 고객사 · 모델명 · L/N · S/N · 신고증상 · 품명 · 인수번호
'
KO_MARKS_WANT=11

# ══ 🔴🔴 도구 이미지에서 쓸 표식 — **여섯 (번들이 못 가리는 갈래 ㄴ 을 통째로 맡는다)** ══
#   열쇠|표식|그 표식이 있어야 하는 파일|기준 줄 수|지금 줄 수
#   🔴 도구 이미지에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탄다.
#   🔴🔴 **이 판에서 이 표의 비중을 올렸다**(85번은 다섯) — 이번 두 갈래 가운데
#      **ㄴ(조인 고침)은 화면 글자를 한 자도 안 바꿔 번들에서 뽑을 표식이 없다.**
#      🔴 **다섯째·여섯째가 그 갈래의 유일한 검사다.**
#   🔴 **여섯 다 기준판에도 있던 파일**이다 — 새로 생긴 파일을 과녁으로 삼으면
#      「기준 0줄」이 **파일이 없어서 0** 인 것이라 아무것도 안 가른다.
#   🔴🔴 **여섯이 서로 다른 자리를 가린다**:
#      · mutations/domestic-orders.ts   applyRepairCaseInternalTargetLink — 쓰는 함수(갈래 ㄱ)
#      · actions/domestic-orders.ts     internalTargetLink — 액션이 나르는가(갈래 ㄱ)
#      · domestic-order-link-notices.ts internalTargetLink — 화면이 모으는가(갈래 ㄱ)
#      · DomesticOrderListScreen.tsx    domesticOrderLinkNoticeText — 단추가 부르는가(갈래 ㄱ)
#      · mutations/domestic-orders.ts   dueDateCountByLine   — 🔴 **납기요청일 조인(갈래 ㄴ)**
#      · mutations/domestic-orders.ts   deliveredCountByLine — 🔴 **납품일 조인(갈래 ㄴ)**
#   🔵 **다섯째·여섯째는 지역 변수 이름**이라 **번들에서는 minify 가 지운다** —
#      🔴 그래서 APPMARKS 에 넣으면 **늘 0 이라 가짜 ✗** 다. 도구에서만 센다.
#   🔴 **vendor/dss-core 의 파일을 여기 넣지 마라** — 86-build.sh 의 5-ㅅ 이 기준판의
#      그 파일을 git show 로 읽는데 **서브모듈 안은 그 길로 못 읽는다.** 🔵 공용 묶음이
#      담겼는지는 **AS_KEY_FILES 의 quote-list-sort.ts** 가 [ -f ] 로 묻는다.
#   🔵 **여섯 다 ASCII 다** — 한글 경계가 깨져도 이 절은 안 죽는다(대조 자리다).
#      🔴🔴 **이 판에서는 그것이 특히 무겁다** — 기능 번들 표식이 **셋 다 한글**이라,
#      한글 경계가 ✗ 일 때 「이미지가 비었나 검사가 깨졌나」를 가르는 자리가 여기다.
TOOLMARKS='
astools|applyRepairCaseInternalTargetLink|src/lib/db/mutations/domestic-orders.ts|0|5
astools|internalTargetLink|src/lib/server/actions/domestic-orders.ts|0|2
astools|internalTargetLink|src/components/domestic-orders/domestic-order-link-notices.ts|0|2
astools|domesticOrderLinkNoticeText|src/components/domestic-orders/DomesticOrderListScreen.tsx|0|2
astools|dueDateCountByLine|src/lib/db/mutations/domestic-orders.ts|0|4
astools|deliveredCountByLine|src/lib/db/mutations/domestic-orders.ts|0|4
'
TOOLMARKS_WANT=6
# 🔴 도구 이미지 **하나가** 몇 개를 돌아야 하는가 — 고리가 한 바퀴만 돌면 잡힌다.
TOOLMARKS_PER='
astools|6
'
TOOLMARKS_PER_WANT=1
PROBE_MISS=src/__dss_probe_no_such_file__.ts
# 🔴 **그 표식이 가리키는 짝 파일** — 이번에 생긴 새 파일이다. 열쇠|파일
#    🔵 **이번 새 파일은 3장이고 전부 src/ 다** — 셋을 다 적었다.
#    🔵 **drizzle/ 은 한 장도 안 늘었다** — 85번은 두 장이 늘었고 그 둘은 이 표에
#       **일부러 안 넣었다**(A/S tools 가 그 폴더를 안 담아 「없다」가 결함인지
#       정상인지 이 표로는 못 가른다). 🔴 그 판단을 그대로 둔다.
#       🔵 83번은 정반대였다(그 판은 .sql 두 장과 스냅샷 두 장이 이 표에 있었다).
#    🔴🔴 **셋 가운데 둘이 시험이다** — 「셋 중 하나만 진짜」로 읽지 마라. 도메인
#       파일 하나가 **갈래 ㄱ 의 규칙 전부**를 들고 있고, 시험 둘이 그 규칙의
#       **「이미 값이 있어도 덮는다」**를 지킨다(그 갈래가 운영에서 도는 전제다).
TOOLMARK_PAIRS='
astools|src/lib/domain/confirmed-due-date-target-link.ts
astools|src/lib/domain/confirmed-due-date-target-link.test.ts
astools|src/lib/db/mutations/confirmed-due-date-target-link.integration.test.ts
'
TOOLMARK_PAIRS_WANT=3
# ══ 🔵 **지운 파일 — 이번 판은 0장이라 표가 비어 있다** ════════════════
#   열쇠|지운 파일|그 자리를 대신한 파일
#   🔵 **이번 판도 지운 파일이 0장이다**[실측 2026-12-14] — 아래 고리가 **0바퀴** 돌고
#      「본 것 0 · 맞는 것 0」이 기대값과 같아 ✓ 가 된다(83·85번도 0장이었다).
#   🔴 **절을 지우지 않았다** — 「있는가」만 재는 검사는 **지우는 판을 못 막는다.**
#      지운 파일이 이미지에 남아 있으면 **옛 소스를 구운 것**이고, 이 자리를 없애면
#      파일을 지우는 판이 다시 올 때 **아무도 안 잰다.**
#   🔵 **줄을 넣는 법**: 지운 파일|그 자리를 대신한 파일 — 🔴 한쪽만 재면
#      「둘 다 없는」 꼴을 통과시킨다(84번이 적어 둔 규율).
TOOLMARK_GONE='
'
TOOLMARK_GONE_WANT=0

# ══ 🔴 **핵심 파일 표본** — 도구 이미지가 담고 있어야 한다 ════════════
#   🔴 **없는 경로 하나를 함께 묻는다** — 「무조건 yes」인 검사인지 가른다.
#   🔴 **끝 둘이 글롭 잣대**다(대괄호 하나 · 괄호 하나) — 목록을 넘기는 길이
#      끊기면 그 둘이 **먼저** no 로 떨어진다.
#      🔴🔴 **이번 범위에는 괄호·대괄호 경로가 0개라 범위 밖에서 끌어왔다** —
#         이번 갈래가 그리는 화면 둘(내자 정리 목록과 그 상세)이다.
#         🔴 그 둘은 「바뀌었는가」를 재는 자리가 **아니다.**
#   🔵 **시험 목록 파일 둘(scripts/test-lists/*.txt)이 들어 있다** — 이번 범위에서
#      바뀐 scripts/ 2장이 바로 그 둘이다. 🔴 없으면 도구 안 시험이 통째로 안 돈다.
#   🔴 **drizzle/ 의 .sql 을 여기 넣지 마라** — A/S tools 는 그 폴더를 안 담는다.
#   🔵🔵 **vendor/dss-core 의 파일이 둘 들어 있고 — 이 판에서는 둘 다 뒷걸음이다.**
#      **quote-list-sort.ts 는 옛 핀(9843b655)에 아예 없는 파일**이다.
#      🔴 되감긴 핀을 실으면 **그 줄이 먼저 no** 다.
#      🔴 **이번 범위가 올린 것이 아니다** — vendor/ 변경 0줄이다.
#   🔵 **86-build.sh 의 AS_KEY_FILES 와 같은 열세 장**이다.
AS_KEY_FILES='
src/lib/domain/confirmed-due-date-target-link.ts
src/lib/domain/confirmed-due-date-target-link.test.ts
src/lib/db/mutations/confirmed-due-date-target-link.integration.test.ts
src/lib/db/mutations/domestic-orders.ts
src/lib/server/actions/domestic-orders.ts
src/components/domestic-orders/domestic-order-link-notices.ts
src/components/domestic-orders/DomesticOrderListScreen.tsx
scripts/test-lists/unit.txt
scripts/test-lists/db.txt
vendor/dss-core/src/schema/customer-portal.ts
vendor/dss-core/src/ui/quotes/quote-list-sort.ts
src/app/(app)/domestic-orders/[id]/page.tsx
src/app/(app)/domestic-orders/page.tsx
'
AS_KEY_FILES_WANT=13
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

# ══ 🔵 --count 가 세는 자리 — **이 판의 갈래로 바꿔 적었다** ══════════
#   🔴🔴 **84번의 ①~⑧ 은 공수시간 · 첨부 분류 · 견적서였다** — 그 갈래는 이번에
#      **한 줄도 안 올라가고**, 그대로 두면 **이 배포와 무관한 수**를 쏟아 낸다.
#   🔴 **공수시간 쪽이 다시 바뀌는 판에서는 84-deploy.sh 의 effect_counts 를 가져와라.**
#      🔴 휴가가 올라가는 판에서는 83-deploy.sh 의 것을 가져와라.
#   🔵 **참고값을 안 적는다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없다(개발 DB 는
#      데모 자료라 수가 아주 다르다 — 「개발 DB 엔 과거 건이 없다」).
#      🔴 **지어낸 수를 적는 것이 안 적는 것보다 나쁘다** — 다음 판이 그것을 실측으로
#         읽는다. 🔵 이 판이 찍는 수가 **다음 판의 참고값**이 된다.
#   🔴 **✗ 를 내는 자리는 잣대 검사뿐이다**(없는 값으로 물어 0 이 나오는가).
#      나머지는 전부 **찍기만** 한다 — 단계로 갈리는 판정은 2절과 6절이 한다.
#   🔵 **자리를 이번 갈래 둘이 닿는 곳으로 골랐다** — 수리 건 · 확정된 회차 ·
#      목표 완료일이 이미 찬 건 · 확정이 여럿인 건 · 인수일보다 이른 확정 ·
#      분할 발주 건 · 납품 기록이 둘 이상인 건 · 내자 견적서(뒷걸음).
#   🔴🔴 **이 수들은 「고쳐졌다」를 안 보인다** — 이 배포는 DB 를 한 글자도 안 바꾼다.
#      🔵 보이는 것은 **기능이 걸리는 모수**이고, 특히 ③ 은 **덮어쓰기를 고른 근거**다.
#   🔴 **표·칸 이름은 전부 공용 스키마에서 확인한 것이다**[실측 2026-12-14 ·
#      vendor/dss-core/src/schema]. 지어내지 않았다.
ASC_BOX=dss-pg-app
ASC_DB=dss_as
# ① 수리 건 — 바탕이 되는 수
ASC_REQ_ALL_SQL="select count(*) from repair_cases"
ASC_REQ_LIVE_SQL="select count(*) from repair_cases where is_deleted = false"
# 🔴 **잣대** — 없는 분류로 물어 0 이 나오는가(「무조건 0」인 질의를 가른다)
#    🔵 84번의 그 질의를 **글자 그대로** 두었다 — 잣대는 갈래가 바뀌어도 그대로 산다.
ASC_REQ_PROBE_SQL="select count(*) from attachments where category::text = '__dss_probe_no_such_category__'"
# ② 🔴 **수리 건마다 확정된 회차가 몇인가** — 🔴 GROUP BY 1 을 쓰지 않는다(62번이
#    그것 때문에 질의 둘을 거절당했다).
#    🔵 **확정이 하나뿐인 건에서만 목표 완료일이 들어간다** — 여럿이면 멈추고 알린다.
#    🔵 확정이 하나도 없는 건은 이 목록에 안 나온다(조인이 걸러 낸다).
ASC_REQ_BY_STATUS_SQL="select n::text || ' | ' || count(*) from (select count(*) as n from domestic_orders o join domestic_order_due_dates d on d.domestic_order_id = o.id where o.is_deleted = false and o.repair_case_id is not null and d.confirmed_at is not null group by o.repair_case_id) t group by n order by n"
# ③ 🔴🔴 **갈래 ㄱ 의 핵심 수** — 확정된 회차가 있는 수리 건 가운데 **사내 목표
#    완료일이 이미 적힌** 건이다.
#    🔴 **이 수가 이 기능의 설계 근거다** — 2026-12-14 운영 실측에서 **확정된 수리 건
#       18건이 전부 차 있었다.** 그래서 「빈 칸에만 쓴다」가 아니라 **덮어쓰기**를 골랐다.
#    🔴 **그 수가 0 에 가깝게 나오면 설계 전제가 흔들린 것**이다 — 멈추고 알릴 것.
ASC_CONDOLENCE_SQL="select count(*) from repair_cases c where c.is_deleted = false and c.internal_target_shipment_date is not null and exists (select 1 from domestic_orders o join domestic_order_due_dates d on d.domestic_order_id = o.id where o.repair_case_id = c.id and o.is_deleted = false and d.confirmed_at is not null)"
# ④ 🔴🔴 **확정된 회차가 여럿인 수리 건** — 그 건에서는 **안 쓰고 알림만 올라간다**
#    (AMBIGUOUS). 🔵 그래서 이 수가 「이 기능이 손을 못 대는 건의 수」다.
#    🔵 **표가 있는지 먼저 묻고 그때만 던진다** — 없는 표에 질의를 던지면 42P01 로
#       거절되고 그 빈 결과가 **진짜 결함처럼** 보인다(85번의 그 규율 그대로다).
#    🔴 **묻는 표를 이 판의 과녁으로 바꿨다** — 85번은 customer_portal_form_settings
#       였고, 이 판은 **domestic_order_due_dates** 다.
ASC_LIMITED_TABLE=domestic_order_due_dates
ASC_LIMITED_SQL="select count(*) from (select o.repair_case_id from domestic_orders o join domestic_order_due_dates d on d.domestic_order_id = o.id where o.is_deleted = false and o.repair_case_id is not null and d.confirmed_at is not null group by o.repair_case_id having count(*) > 1) t"
# ⑤ 🔴 **확정 날짜가 인수일보다 이른 줄** — 수리 건에 **못 넣는** 줄이다
#    (BLOCKED_BY_RECEIVED_AT). 🔵 수리 건 저장이 날짜 넷에 똑같이 거는 잣대라
#    우회하지 않는다 — 확정은 그대로 두고 알림만 올린다.
ASC_EMP_SQL="select count(*) from domestic_orders o join domestic_order_due_dates d on d.domestic_order_id = o.id join repair_cases c on c.id = o.repair_case_id where o.is_deleted = false and c.is_deleted = false and d.confirmed_at is not null and d.due_date < c.received_at"
# ⑥ 🔴🔴 **갈래 ㄴ 의 모수** — 한 수리 건에 **살아 있는 내자 줄이 둘 이상**인 건
#    (분할 발주). 🔵 조인으로 고친 질의 둘이 「다른 줄」을 세는 바로 그 자리다.
ASC_STEPS_SQL="select count(*) from (select o.repair_case_id from domestic_orders o where o.is_deleted = false and o.repair_case_id is not null group by o.repair_case_id having count(*) > 1) t"
# ⑦ 🔴🔴 **갈래 ㄴ 이 실제로 막는 꼴** — 그 가운데 **납품 기록을 가진 줄이 둘 이상**인 건.
#    🔴 고치기 전에는 그 줄들이 **언제나 0 으로 세어져** 모호로 안 걸렸고, 수리 건의
#       실제 출하일을 **말없이 덮었다.** 🔵 그래서 이 수가 **이 고침이 지키는 건의 수**다.
#    🔵 **0 이어도 정상이다** — 아직 그런 건이 없다는 뜻이고, 그때도 고침은 옳다.
ASC_DELEG_SQL="select count(*) from (select o.repair_case_id from domestic_orders o where o.is_deleted = false and o.repair_case_id is not null and exists (select 1 from domestic_order_due_dates d where d.domestic_order_id = o.id and d.delivered_date is not null) group by o.repair_case_id having count(*) > 1) t"
# ⑧ 내자 견적서 표 — 뒷걸음(일흔셋째가 올린 표)
ASC_HOLIDAY_SQL="select count(*) from domestic_order_quotes"

# ══ 🔵 **운영 자료 조회(8절) 값 블록이 없다 — 이 판에서 뺀 자리다** ════
#   🔴 84-deploy.sh 에는 여기에 AS_LABOR_* · AS_QUOTES_*(다섯) · AS_DB_PROBE_SQL 이
#      있었고, 8절과 --migrate 의 6-ㅅ 이 그것을 썼다. 까닭은 0136 이 **운영 자료를
#      덮어쓰는 UPDATE 를 둘** 들고 있어서였다.
#   🔵 **0137 은 표를 하나 더하기만 한다** — UPDATE 0 · INSERT 0 이라 **달라질 값이 없다.**
#   🔴🔴 **자료를 덮어쓰는 판이 다시 오면 84-deploy.sh 에서 한 벌로 되살려라** —
#      값 블록 · step "8." 블록 · 6-ㅅ 의 UPDATE 확인 둘. 🔴 하나만 되살리면
#      **아무것도 안 재는 ✓** 가 된다.
#   🔵 **그때는 84-build.sh 의 8절과 질의를 글자 그대로 맞춰라** — 길이 다르면
#      개발 PC 의 수와 NAS 의 수가 **왜 다른지** 영영 못 가른다.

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
     printf '   🔵🔵 **이번 판은 마이그레이션이 0건이라 --migrate 가 DB 를 안 바꿉니다**\n'
     printf '   (덤프를 뜨고 · 🔵 **묶음은 안 풀고** · **도구 태그를 갈고** ·\n'
     printf '    db:preflight · db:migrate 를 돌린 뒤\n'
     printf '    **수가 138 그대로인지** 다시 세고 ·\n'
     printf '    **여든한째가 만든 표와 칸 둘이 아직 있는지**를 값으로 봅니다).\n'
     printf '   🔴🔴 **그래도 --migrate 를 건너뛰지 마세요** — 그 단계가 **도구 태그를 갑니다.**\n'
     printf '      건너뛰면 운영의 도구가 **옛 몸통**으로 남습니다.\n'
     printf '   🔵 **묶음은 안 보냅니다** — 올릴 .sql 이 0건입니다.\n'
     printf '      🔴 1건이 생기는 판에서는 묶음을 꼭 보내세요 — 안 보내면 적용이\n'
     printf '      **0건으로 조용히 끝납니다**(31·39번).\n'
     printf '   🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다).\n'
     printf '   🔵 **85-deploy.sh 의 이 자리에는 84번의 글(136 → 137 · enum OUTGOING_INSPECTION ·\n'
     printf '      UPDATE 둘)이 그대로 남아 있었습니다** — 이 판에서 고쳤습니다.\n'
     exit 2 ;;
esac

mkdir -p "$D/setup/logs" 2>/dev/null
LOG="$D/setup/logs/deploy86-$(printf '%s' "$MODE" | tr -d '-')-$STAMP.log"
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
printf '%s\n' "  86-deploy.sh — 여든두째 배포 ($MODE)"
printf '%s\n' "   때      : $(date '+%F %T')"
printf '%s\n' "   로그    : $LOG"
printf '%s\n' "   compose : $CF"
printf '%s\n' "   앱 **1** · 도구 **1** · tar **2** · 🔵 **묶음 없음** · 🔵 **마이그레이션 0건 · DB 가 안 바뀐다**"
printf '%s\n' "   (A/S dss_as **${AS_DB_MIGS_WANT} 그대로** · 올리는 .sql 이 한 장도 없다)"
printf '%s\n' "   안 건드리는 집 **${KEEP_BOXES_WANT}** · 안 바뀌는 DB **${MIGS_KEEP_WANT}**"
printf '%s\n' "   🔵🔵 **이 판은 85번보다 가볍습니다 — DB 에 자국이 한 글자도 안 남습니다.**"
printf '%s\n' "      85번은 표 하나를 만들었고(${TBL_NAME}) 84번은 **운영 자료를 덮어썼습니다.**"
printf '%s\n' "      🔵 **그래서 84번의 8절(운영에서 달라질 것을 미리 재는 절)이 없습니다.**"
printf '%s\n' "      🔴 **DBPHASE 는 늘 DONE 입니다**(전 = 후) — TODO 가 나오면 그것이 결함입니다."
printf '%s\n' "   🔴 1-ㄷ 이 **열을 같은 자리에서** 못 박습니다 — 안 건드리는 아홉은 1 ·"
printf '%s\n' "      **올라가는 하나(dss-as)는 0**(목록에 있으면 끝의 맞대기가 가짜 ✗ 를 냅니다)."
printf '%s\n' "   🔴🔴 **기능 표식 셋이 전부 한글입니다**(85번은 일곱 중 둘이 ASCII 였습니다) —"
printf '%s\n' "      1-ㅂ 이 ✗ 면 **기능 갈래가 통째로** 0 이 됩니다."
printf '%s\n' "      🔴 그때는 **이미지가 아니라 검사가 깨진 것**입니다(뒷걸음 ASCII 가 ✓ 인 것이 증거)."
printf '%s\n' "   🔵 **vendor/dss-core 는 이번에 안 움직입니다** — 🔴 그래도 **되감기면** 여든한째의"
printf '%s\n' "      견적서 목록 화면이 **오류 없이 사라집니다.** --preload 가 **구운 결과에서**"
printf '%s\n' "      그것을 둘로 잽니다(번들의 CORE_BUNDLE_MARK · 핵심 파일의 quote-list-sort.ts)."
printf '%s\n' "   🔵 **묶음을 안 보냅니다** — 올릴 .sql 이 0건입니다."
printf '%s\n' "      🔴 **그래도 --migrate 를 건너뛰지 마세요** — 그 단계가 **도구 태그를 갑니다.**"
printf '%s\n' "   🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다)."
printf '%s\n' "══════════════════════════════════════════════════════════════"
# 🔴 **제 md5 를 스스로 찍는다** — DSM 터미널이 긴 명령을 잘라 먹으므로
#    개발 PC 의 Get-FileHash 와 **눈으로 맞댄다.**
printf '  이 파일의 md5: %s\n' "$(md5sum "$0" 2>/dev/null | awk '{print $1}')"
printf '%s\n' "  🔴 **위 값을 개발 PC 의 Get-FileHash -Algorithm MD5 86-deploy.sh 와 맞대세요.**"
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
say "🔵🔵 **이 판에서는 「도구를 가는 것」 하나만 전제입니다** — 올릴 .sql 이 **0건**이라"
say "   묶음을 안 풉니다."
say "   🔴 **그래도 도구를 꼭 갑니다** — 바뀐 src/ 11장 안에 도구가 **그대로 읽는**"
say "      mutation(domestic-orders.ts)과 새 도메인 파일이 있습니다. 안 갈면 운영의"
say "      도구가 **옛 몸통**으로 돕니다."
say "   🔴🔴 **도구 표식 둘이 갈래 ㄴ(조인 고침)의 유일한 검사입니다** — 그 고침은"
say "      화면 글자를 한 자도 안 바꿔 **번들에서는 못 가립니다**(--preload 의 그 자리)."
say "   🔵 **npm 명령은 39 → 39 로 안 늘었습니다** — 41번의 Missing script 는 이번에 안 걸립니다."
say "🔵 **자리는 --migrate 안 그대로 뒀습니다** — 거기서 **도구 태그를 갈고 수를 다시**"
say "   **셉니다.** 자리를 옮기면 그 되세기가 통째로 사라집니다."
say "   🔴 1건이 생기는 판에서는 **그 앞에서 묶음을 풉니다** — 안 풀면 db:migrate 가"
say "      **0건으로 조용히 끝나고** 겉으로는 성공으로 보입니다(31·39번)."
say "🔴🔴 **.sql 이 어디서 도는지가 집마다 세 가지입니다:**"
say "   · 🔵 **A/S 가 여기입니다** — **볼륨**이 정본(/volume1/dss/as-migrations · 이미지 안은 **${AS_IMG_SQL_WANT}장**)"
say "   · 휴가·재고·게시판·개선요청·포털 — **이미지**가 정본(도구 태그가 곧 적용의 전제)"
say "   · 계측기 — 🔴 **도구가 drizzle/ 을 아예 안 담습니다**(0장 · db:migrate 를 못 부릅니다)"
say "   🔴 한 잣대로 뭉뚱그리면 **셋 중 둘이 반드시 가짜 ✗** 입니다(69번의 경고)."
say "🔴🔴 **2-ㄷ 의 뜻이 83번과 바뀌었습니다** — 거기는 「도구 이미지 안이 몇 장인가」를"
say "   쟀고, 이 판은 **볼륨이 몇 장인가**를 잽니다(🔵 **전에도 뒤에도 ${AS_VOL_SQL_WANT}장**)."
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
        say "      🔵 --migrate 가 돌았으면 dss_as 는 **${AS_DB_MIGS_WANT}** 이고 표 ${TBL_NAME} 도 **있습니다.**"
        say "      🔴 다만 **--go 를 돌렸는지 되돌렸는지**는 DB 로 못 가립니다(둘 다 같은 꼴입니다) —"
        say "         **로그 파일 이름**을 보세요: deploy86-go-… 뒤에 deploy86-rollback-… 이 있는지." ;;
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
say "🔵 **아홉 그대로입니다** — 🔵 **84번과 목록이 글자 하나도 안 다릅니다**(같은 집이 올라갑니다)."
say "   🔵 아홉은 휴가 · 재고 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털 · PO · RF이슈관리."
say "   🔴 83번에는 **dss-as** 가 여기 있었고 **dss-leave** 가 빠져 있었습니다 — 거기서 베끼지 마세요."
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

# 1-ㅁ. 🔵🔵 incoming 폴더 — **이번 판은 여기서 아무것도 안 가져간다**
say ""
say "── 1-ㅁ. 🔵🔵 incoming 폴더 — **이번 판은 여기서 아무것도 안 가져갑니다**"
say "🔴 **묶음은 A/S 전용이고 이번 판이 바로 그 집입니다** — 그 집만 도구가 drizzle/ 을"
say "   안 담고 볼륨이 정본이라, 새 .sql 이 **묶음으로만** 갑니다."
say "   🔵 **다만 이번에는 새 .sql 이 0장**이라 풀 것이 없습니다."
say "   🔴 **그래서 뜻이 85번과 뒤집힙니다** — 거기는 「이번 판의 묶음이 와 있는가」였고,"
say "      여기서는 **「어제 것이 그대로 있고 새것이 안 왔는가」**입니다."
say "🔴🔴 **옛 묶음과 새 묶음은 이름이 같습니다** — 그래서 **지문으로** 가릅니다."
say "   🔵 여든한째가 2026-12-14 에 보낸 ${AS_VOL_SQL_WANT}장짜리가 ${OLD_MIGTAR_SIZE}바이트 ·"
say "      md5 ${OLD_MIGTAR_MD5} 입니다 — **그것이 남아 있는 것이 맞습니다**(어제 풀렸습니다)."
say "   🔴 **지우지도 다시 풀지도 마세요** — 다시 풀면 아무 일도 안 일어나지만"
say "      「이번 판이 묶음을 보냈다」는 **거짓 기록**이 남습니다."
mkdir -p "$INCOMING" 2>/dev/null; chmod 777 "$INCOMING" 2>/dev/null
ls -l "$INCOMING" 2>/dev/null | sed 's/^/        /'
if [ -f "$MIGTAR" ]; then
  isz=$(stat -c %s "$MIGTAR" 2>/dev/null)
  im5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  printf '      묶음 — %s바이트 · md5 %s\n' "${isz:-?}" "${im5:-?}"
  printf '      여든한째의 묶음(%s장) — %s바이트 · md5 %s\n' "$AS_VOL_SQL_WANT" "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
  if [ "${im5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    ok "incoming 의 묶음이 **여든한째의 그것이다**(${AS_VOL_SQL_WANT}장 · 어제 풀린 것) — 그대로 두세요"
    say "      🔵 **이번 판은 그것을 안 건드립니다** — place_migs 가 0건이라 돌아섭니다."
  else
    bad "🔴🔴 incoming 에 **처음 보는 묶음**이 있습니다 — ${im5:-?} (기대 $OLD_MIGTAR_MD5)"
    say "      🔴 **이번 판은 묶음을 안 보냅니다.** 누가 다른 판의 것을 올렸을 수 있습니다."
    say "      🔴 **풀지 마세요** — 볼륨(${AS_VOL_SQL_WANT}장)이 엉뚱한 판으로 덮일 수 있습니다."
    doubt
  fi
else
  hm "incoming 에 묶음이 **없습니다** — 🔵 **이번 판에는 그것이 없어도 됩니다**"
  say "      🔵 누가 치웠다는 뜻이고, 볼륨은 이미 ${AS_VOL_SQL_WANT}장이라 쓸 일이 없습니다."
  say "      🔴 1건이 생기는 판에서는 **반드시 있어야** 합니다:"
  say "         scp -O as-migrations.tar.gz dss-nas:$INCOMING/"
fi

# 1-ㅂ. 🔴🔴 **한글이 컨테이너 경계를 글자 그대로 건너가는가**
#   🔴 **70→71→72→73→81→82→83→84→85 로 내려온 절이다**(70-deploy.sh:803-856 이 원본).
#      🔴🔴 **이번 판은 판정에 쓰는 한글이 서른이고 CORE_BUNDLE_MARK 까지 서른하나**다.
#      🔴🔴 **기능 표식 셋이 전부 한글**이라 경계가 깨지면 **기능 갈래가 통째로 ✗** 다
#         (85번에는 ASCII 기능 표식이 둘 있어 그만큼 덜 위험했다).
#   🔵 길은 「보내고 **되돌려 받아** 글자와 **바이트 수**를 맞댄다」다.
#   🔵 NAS 는 리눅스라 Git Bash 의 인자 번역 함정은 없다. 🔴 그래도 **로케일**은
#      다를 수 있고 DSM 터미널이 긴 명령을 잘라 먹은 적도 있다 — 그래서 잰다.
say ""
say "── 1-ㅂ. 🔴🔴 **한글이 컨테이너 안까지 글자 그대로 가는가** (표식 **서른하나**가 한글이다)"
say "🔴 이 줄이 ✗ 면 **이미지가 아니라 검사가 깨진 것**입니다 — 아래 한글 표식의"
say "   0 을 결함으로 읽지 마세요."
say "🔴🔴 **이번 판은 기능 표식 셋이 전부 한글입니다** — 경계가 깨지면 **기능 갈래가**"
say "   **통째로** 0 이 됩니다(85번은 일곱 중 둘이 ASCII 였습니다)."
say "   🔴🔴 **공용 묶음 표식(CORE_BUNDLE_MARK)도 한글이고 97바이트로 가장 깁니다** —"
say "      깨지면 「서브모듈이 되감겼나」를 못 잽니다."
say "   🔵 **대조는 뒷걸음 쪽 ASCII 가 맡습니다**: customer_portal_form_settings ·"
say "      preview-excel · return-candidates · shareDocRelativePath 가 ≥1 인데 **한글만 0**"
say "      이면 그것 자체가 「한글 grep 이 안 되는 것」이라는 증거입니다."
say "      🔴 **되돌리지 마세요.**"
say "🔵 **표본은 열하나**입니다 — 기능 쪽 **셋을 전부** 넣고 **CORE_BUNDLE_MARK(97바이트)**를"
say "   넣고 여든한째의 한글 둘을 넣고 뒷걸음 쪽에서 **바이트 길이의 양 끝**을"
say "   골랐습니다(13~91바이트)."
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
    say "      🔵 [실측 2026-12-14 · 개발 PC] 보낸 바이트: [분류에서 고르기] 22 ·"
    say "         [엑셀 비고에 함께 나감] 30 · [설정을 바꾸지 못했습니다] 35 ·"
    say "         [새로 올릴 수 없는 칸입니다] 37 · [저장 뒤 PDF 도 … 나갑니다.] 66 ·"
    say "         [반환 요청] 13 · [도번 / 비고] 15 · [담을 것 없음] 17 ·"
    say "         [이 장비의 과거 이력] 27 · [1. 인수 시의 …] 91 ·"
    say "         🔴 [견적서번호 · … · 인수번호] **97**(이 판에서 가장 긴 글자)."
    say "         받은 쪽이 그와 같으면 경계가 멀쩡합니다."
  else
    bad "본 것 ${KO_SEEN} · 그대로인 것 ${KO_OK} 다 — ${KO_MARKS_WANT} 를 기대했다"
    say "      🔴 **아래 한글 표식의 ✗ 는 전부 이 줄의 결과입니다.** 되돌리지 마세요."
  fi
fi

# ══════════════════════════════════════════════════════════════════════
# ── 2. 🔵🔵 DB — **0건이다.** 일곱 집이 다 그대로여야 한다
# ══════════════════════════════════════════════════════════════════════
step "2. 🔵 DB — 마이그레이션 **0건** (A/S ${AS_DB_MIGS_WANT} 그대로 · 나머지 여섯도 그대로)"
say "🔴🔴 **85번과 뒤집힌 절입니다** — 거기는 TODO/DONE 이 실제로 갈렸습니다(137 → 138)."
say "   🔵 **이 판은 전 = 후 라 늘 DONE 입니다**(82번의 꼴). 🔴 **TODO 가 나오면 결함**입니다."
say "🔵 아래가 **적용 전 = 뒤**입니다:"
say "     · A/S dss_as  **${AS_DB_MIGS_WANT} 그대로** (MIGS)"
say "     · 표 ${TBL_NAME}  **늘 있음(1)** · 칸 **늘 ${TBL_COLS_WANT}개**"
say "       🔴 **뜻이 뒤집혔습니다** — 여든한째가 만든 표라 이제는 **뒷걸음**을 잽니다."
say "     · 그 표의 unique 인덱스(form_id) 하나 — **늘 있어야** 합니다"
say "     · 🔵 **그 표는 0~${TBL_ROWS_MAX}줄이면 정상**입니다(씨앗 줄은 없고 사람이 끄면 늡니다)"
say "     · 🔵 **나머지 여섯 집도 전에도 뒤에도 같은 수**여야 합니다(MIGS_KEEP)."
say "   🔴 **하나라도 달라지면 이 배포와 무관한 다른 사고입니다.**"
say "🔵 **승인함은 DB 가 아예 없는 집**이라 select 를 한 줄도 안 던집니다 —"
say "   던졌으면 전부 ✗ 가 났을 것입니다."
say "🔴 **빼지 않는 까닭**: 빼면 「운영 DB 가 지금 몇 건인지」를 아무도 안 보게 되고,"
say "   그 수가 어긋나면 **이 배포와 무관한 다른 사고**인데 끝까지 모릅니다."

# 2-ㄱ. 🔵 **움직이는 집 하나** — 전 = 후 (0건이라 단계가 안 갈린다 · 82번의 꼴)
say ""
say "── 2-ㄱ. 🔵 **움직이는 집의 마이그레이션 수** — 전 ${AS_DB_MIGS_WAS} = 후 ${AS_DB_MIGS_WANT}"
say "🔴 **「전 = 후 라 이 절이 필요 없다」로 읽지 마세요** — 여기서 재는 것은 「운영 DB 가"
say "   **지금 몇 건인가**」이고, 그 수가 어긋나면 **이 배포와 무관한 다른 사고**입니다."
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
  TODO) hm "🔴 **TODO 가 나오면 안 되는 판입니다** — 전과 후가 같은 수(${AS_DB_MIGS_WANT})라 늘 DONE 이어야 합니다."
        say "   🔴 이 가지로 떨어졌다는 것은 **두 값이 서로 다르게 적혀 있다**는 뜻입니다 —"
        say "      AS_DB_MIGS_WAS · AS_DB_MIGS_WANT 와 MIGS 표의 넷째·다섯째 칸을 보세요." ;;
  DONE) say "🔵 **0건이라 늘 DONE 입니다** — 아래의 「표 ${TBL_NAME} 가 **아직** 있다」·"
        say "   「칸 둘이 **아직** 있다」·「볼륨 ${AS_VOL_SQL_WANT}장」이 **맞는 값**입니다."
        say "   🔴 **그래도 --migrate 를 건너뛰지 마세요** — 그 단계가 **도구 태그를 갑니다.**" ;;
  *)    hm "단계를 못 가렸습니다 — 아래는 **값만 찍고 판정하지 않습니다.**" ;;
esac

# 2-ㄱ-2. 🔴 **안 바뀌어야 하는 집 여섯**
say ""
say "── 2-ㄱ-2. 🔴 마이그레이션 수 — **이 여섯 집은 전과 같아야 한다**"
say "🔴🔴 **A/S 는 여기 없습니다** — MIGS 표가 들고 있습니다(🔵 이 판에서는 전 = 후)."
say "   🔴 **두 표에 같은 집을 두면 한쪽이 반드시 ✗** 가 됩니다."
say "   🔵 **전 = 후 라고 A/S 를 이 표로 옮기지 마세요** — 「움직이는 집」 자리를 비우면"
say "      1건이 생기는 날 아무도 그 수를 안 보게 됩니다(82번이 그 자리를 지켰습니다)."
say "🔵 **85·84번과 목록도 수도 글자 하나 안 다릅니다** — 84번이 2026-12-11 에 잰 값입니다."
say "   🔴 휴가가 **7** 입니다(83번이 2026-12-09 에 0005·0006 을 올렸습니다) — 5 를 적으면 ✗ 입니다."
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

# 2-ㄱ-3. 🔵🔵 **여든한째가 만든 칸 둘** — 🔴 이 판에서는 **늘 있어야** 한다
say ""
say "── 2-ㄱ-3. 🔵🔵 **여든한째가 만든 칸 둘이 아직 있는가** (늘 2 — 뒷걸음)"
say "🔴🔴 **85번과 뜻이 뒤집혔습니다** — 거기는 **적용 전 0 · 뒤 2** 였습니다."
say "   🔵 **표도 값도 한 글자 안 바꿨습니다** — DBPHASE 가 늘 DONE 이라 아래 고리가"
say "   **DONE 가지로만** 돌고, 그 가지가 바로 「둘 다 있어야 한다」입니다."
say "   🔴 **지우지 마세요** — 지우면 여든한째의 적용이 되감긴 날 아무도 못 잡습니다."
say "🔴 **「있는가」만 보지 않습니다** — 자료형과 NULL 허용까지 봅니다. 같은 이름으로"
say "   다른 꼴을 만든 것은 「있는가」로 안 갈립니다(2026-11-07 에 배운 것)."
say "🔴🔴 **둘의 NULL 허용이 다릅니다** — 🔵 **그래서 이 둘을 골랐습니다**(섞어 적으면"
say "   「있는가」로는 안 갈립니다):"
say "   · ${TBL_NAME}.shows_internal_target_date — boolean · **NO**(DEFAULT true)"
say "   · ${TBL_NAME}.updated_by — uuid · **YES**(비어 있을 수 있다)"
say "   🔵 **둘 다 그 표의 칸입니다** — 🔴 **표가 통째로 사라지면 둘 다 0** 이 되고,"
say "      그것은 「칸만 사라졌다」와 안 갈립니다. 🔵 2-ㄱ-4 가 표 쪽을 따로 봅니다."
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
        ok "그 칸 둘이 **적어 둔 꼴 그대로 있다** (0137 이 적은 그대로다)"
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
# 🔴🔴 **「없다」만 재면 엉뚱한 DB 를 봐도 통과한다** — **다른 표의 원래 칸 둘**을
#    **늘 있어야** 하는 쪽으로 함께 센다. 🔵 그리고 **새 표의 칸 수**도 센다(0 → 5).
#    🔵 **여든째가 만든 칸 둘을 골랐다** — 그러면 이 줄이 **뒷걸음까지 함께** 잰다.
say ""
say "   🔴 **반대쪽도 같은 자리에서 셉니다** — 여든째가 만든 칸 둘은 **늘 있어야** 합니다."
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
  ok "여든째가 만든 칸 둘이 **그대로 있다** (보고 있는 DB 가 맞고 되감기지 않았다)"
else
  bad "본 것 ${KC_SEEN} · 있는 것 ${KC_HAVE} · 꼴 ${KC_SHAPE} 다 — ${KEEPCOLS_WANT} 을 기대했다"
  say "      🔴 **이것이 ✗ 면 위의 「칸이 없다」도 못 믿습니다** — 엉뚱한 DB 를 보고 있거나"
  say "         **여든째의 적용이 되감긴 것**입니다."
  doubt
fi
# 🔴 **새 표의 칸 수도 센다** — 적용 전 0 · 뒤 5. 「있는가」만 재면 모양을 못 가른다.
#    🔵 84번은 repair_labor_settings 의 9 → 10 이었고 83번은 web_leave_requests 의
#       20 → 22 였다 — 집도 표도 수도 다 다르다.
ncol=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_COUNT_SQL")
printf '      %s 의 칸 수: %s (적용 전 %s · 뒤 %s)\n' "$TBL_NAME" "${ncol:-?}" "$TBL_COLS_WAS" "$TBL_COLS_WANT"
case "$DBPHASE" in
  TODO) [ "${ncol:-x}" = "$TBL_COLS_WAS" ] && ok "칸이 ${TBL_COLS_WAS}개다 (표가 아직 없으니 맞다)" \
          || hm "칸이 ${ncol:-?}개입니다 — 적용 전이면 ${TBL_COLS_WAS} 을 기대했습니다. 사람이 보세요" ;;
  DONE) [ "${ncol:-x}" = "$TBL_COLS_WANT" ] && ok "칸이 ${TBL_COLS_WANT}개다 (0137 이 만든 그대로다)" \
          || { bad "칸이 ${ncol:-?}개다 — ${TBL_COLS_WANT} 을 기대했다"; doubt; } ;;
  *)    say "(단계를 못 가려 판정하지 않습니다)" ;;
esac
# 🔴 **잣대가 살아 있는가** — 없는 칸을 물어 0 이 나오는지 본다.
#    🔵 **늘 있는 표**(quotes)에 묻는다 — 없는 표에 물으면 「표가 없어서 0」인지
#       「칸이 없어서 0」인지 안 갈린다.
#    🔴 **이 판에서도 quotes 에 묻는다** — 과녁 표(customer_portal_form_settings)에
#       물으면 **그 표가 사라진 날 잣대와 과녁이 함께 0** 이 되어 아무것도 안 가른다.
NCP=$(has_column dss-pg-app dss_as quotes "__dss_probe_no_such_column__")
printf '      없는 칸을 물었을 때: %s (기대 0)\n' "${NCP:-?}"
[ "${NCP:-x}" = "0" ] && ok "칸을 묻는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
  || bad "없는 칸을 물었는데 ${NCP:-?} 가 나왔다 — **「무조건 있다」인 검사다.** 위 값도 못 믿는다"

# 2-ㄱ-4. 🔵🔵 **여든한째가 만든 표** — 🔴 이 판에서는 **늘 있어야** 한다
say ""
say "── 2-ㄱ-4. 🔵🔵 **표 ${TBL_NAME} 가 아직 있는가** — 늘 1 (뒷걸음)"
say "🔴🔴 **85번과 뜻이 뒤집혔습니다** — 거기는 **적용 전 0 · 뒤 1** 이었습니다."
say "   🔵 DBPHASE 가 늘 DONE 이라 아래가 **DONE 가지로만** 돌고, 그 가지가 바로"
say "   「표가 있고 칸이 ${TBL_COLS_WANT}개다」입니다."
say "🔴🔴 **84번에서는 이 절이 pg_enum 을 보았습니다** — 그 판의 과녁이 enum 값이었기"
say "   때문입니다. 🔵 **85번이 information_schema 로 되돌렸고 이 판도 그대로입니다.**"
say "   🔴 pg_enum 꼴을 그대로 두면 **없는 enum 을 영영 0 으로 재고 통과합니다.**"
say "🔵 **같은 줄에서 반대쪽도 셉니다** — ${TBL_BEFORE} 는 **늘 1**(그 표가 사라지면 다른 사고입니다)."
say "🔴 **칸 수도 셉니다**(🔵 전에도 뒤에도 ${TBL_COLS_WANT}) — 「있는가」만 재면 **같은 이름으로"
say "   다시 만든 표** 를 못 가릅니다(2026-11-28 에 배운 것)."
say "🔵 **그 표의 줄 수도 찍습니다** — 🔴 **${TBL_ROWS_AFTER}~${TBL_ROWS_MAX}줄이면 정상**입니다"
say "   (「행이 없으면 켬」이 규칙이라 씨앗 줄이 없고, **사람이 화면에서 끄면 늡니다**)."
say "   🔵 **어제 올라간 기능이라 이미 1 이상일 수 있습니다** — 그것은 정상이라"
say "      **✗ 로 막지 않고 ⚠️ 로만** 셉니다."
eh=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_HAS_SQL")
eb=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_BEFORE_SQL")
printf '      [%s] 가 있나: %s · [%s] 가 있나: %s (기대 1)\n' \
  "$TBL_NAME" "${eh:-?}" "$TBL_BEFORE" "${eb:-?}"
if [ -z "${eh:-}" ] || [ -z "${eb:-}" ]; then
  unk "표가 있는가" "못 쟀다 — $TBL_BOX 가 도는지, $TBL_DB 가 있는지 보세요"
else
  if [ "${eb}" != "1" ]; then
    bad "[$TBL_BEFORE] 가 ${eb} 다 — 1 을 기대했다. 🔴 **엉뚱한 DB 를 보고 있다**"
    doubt
  else
    ok "[$TBL_BEFORE] 가 그대로 있다 (보고 있는 DB 가 맞다)"
  fi
  case "$DBPHASE" in
    TODO)
      hm "🔴 **TODO 가 나오면 안 되는 판입니다** — 전 = 후(${AS_DB_MIGS_WANT})라 늘 DONE 이어야 합니다"
      printf '      [%s] 가 있나: %s (🔴 이 판에서는 **늘 1** 이어야 한다)\n' "$TBL_NAME" "${eh:-?}"
      say "      🔴 2-ㄱ 의 단계 판정부터 보세요 — 그 표가 **여든한째가 만든 것**입니다." ;;
    DONE)
      ec=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_COUNT_SQL")
      eo=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_INDEX_SQL")
      es=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_ROWS_SQL")
      printf '      칸 수 %s (기대 %s) · unique 인덱스 %s (기대 1) · 그 표의 줄 수 %s (기본 %s · 최대 %s)\n' \
        "${ec:-?}" "$TBL_COLS_WANT" "${eo:-?}" "${es:-?}" "$TBL_ROWS_AFTER" "$TBL_ROWS_MAX"
      if [ "${eh}" = "1" ] && [ "${ec:-x}" = "$TBL_COLS_WANT" ]; then
        ok "[$TBL_NAME] 가 **그대로 있고** 칸이 ${TBL_COLS_WANT}개다 (여든한째의 적용이 살아 있다)"
      else
        bad "[$TBL_NAME] 가 ${eh} 이고 칸이 ${ec:-?}개다 — 1 · $TBL_COLS_WANT 을 기대했다"
        say "      🔴 **여든한째의 적용이 되감겼거나 같은 이름으로 다시 만든 표**일 수 있습니다"
        say "         — 칸 수가 갈라 줍니다."
        doubt
      fi
      if [ "${eo:-x}" = "1" ]; then
        ok "unique 인덱스(customer_portal_form_settings_form_id_unique)가 서 있다 (양식 하나에 줄 하나)"
      else
        bad "unique 인덱스가 ${eo:-?} 다 — 1 을 기대했다. 🔴 **울타리 없이 표만 생겼습니다**"
        doubt
      fi
      # 🔵 **줄 수는 찍기만 한다** — 0 이 기본이지만 사람이 끄면 는다(울타리 안인지만 본다).
      #    🔵 **어제 올라간 기능이라 이미 1 이상일 수 있다** — 그것도 정상이다.
      if [ "${es:-x}" = "$TBL_ROWS_AFTER" ]; then
        ok "그 표가 **${TBL_ROWS_AFTER}줄이다** (기본 모양 그대로 — 아무도 아직 안 껐다)"
      elif isnum "${es:-}" && [ "${es:-0}" -le "$TBL_ROWS_MAX" ] 2>/dev/null; then
        hm "그 표가 ${es}줄입니다 — 🔵 **사람이 화면에서 껐다 켰으면 정상**입니다(최대 ${TBL_ROWS_MAX})"
        say "      🔵 **행이 없으면 켬**이라 0줄도 ${TBL_ROWS_MAX}줄도 다 올바른 상태입니다."
      else
        bad "그 표가 ${es:-?}줄이다 — ${TBL_ROWS_MAX} 이하를 기대했다. 🔴 **등록부에 없는 양식 id 가 들었다**"
        doubt
      fi ;;
    *) say "(단계를 못 가려 판정하지 않습니다 — 값만 찍습니다)" ;;
  esac
fi
# 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
n=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_PROBE_SQL")
printf '      없는 표를 물었을 때: %s (기대 0)\n' "${n:-?}"
[ "${n:-x}" = "0" ] && ok "표를 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
  || bad "없는 표를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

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
say "   🔵 **${TBL_NAME} 는 2-ㄴ 에 없습니다** — 🔴 **2-ㄱ-4 가 더 깊게 봅니다**"
say "      (칸 수 · unique 인덱스 · 줄 수까지). 🔴 두 자리에 같은 질의를 두면"
say "      **한쪽이 죽어도 안 드러납니다** — 그래서 거기 한 자리로 모았습니다."
say "   🔵 **이 판이 고치는 두 표(domestic_order_due_dates · repair_cases)도 여기 없습니다** —"
say "      그 둘은 「사라졌는가」가 아니라 **값이 달라지는가**가 과녁이고, --count 가 셉니다."
# 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
n=$(has_table dss-pg-app dss_as "__dss_probe_no_such_table__")
printf '      없는 표를 물었을 때: %s (기대 0)\n' "${n:-?}"
[ "${n:-x}" = "0" ] && ok "표를 묻는 잣대가 **살아 있다**" \
  || bad "없는 표를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다**"

# 2-ㄷ. 🔴🔴 A/S 마이그레이션은 **볼륨**에서 돈다 (휴가와 정반대)
#   🔴🔴 **83번의 2-ㄷ 은 「도구 이미지 안이 몇 장인가」였다** — 그 집은 이미지가
#      정본이었다. 🔴 **A/S 는 볼륨이 정본**이라 그 자리를 **82·81-deploy.sh 의**
#      **볼륨 절**로 바꿔 썼다.
#   🔵 **이 판은 수가 단계로 안 갈린다**(138 = 138) — 82·81번과 같은 꼴이다.
#      🔴 85번은 137 → 138 로 갈렸다.
#   🔵 **도구 이미지 안이 0장인 것도 같은 자리에서 함께 센다** — 한쪽만 재면
#      「볼륨은 맞는데 이미지에도 들어 있는」 꼴을 못 가른다.
say ""
say "── 2-ㄷ. 🔴🔴 **A/S 마이그레이션은 볼륨에서 돈다** (휴가와 **정반대**)"
say "🔴 **A/S 도구 이미지의 $IMG_MIGDIR 은 비어 있습니다**(${AS_IMG_SQL_WANT}장) — 운영에서 그 자리에"
say "   **$MIGDIR 볼륨**이 붙습니다. 🔵 이 판의 기대값은 **볼륨 ${AS_VOL_SQL_WANT}장 그대로**입니다."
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
    ok "볼륨이 **${AS_VOL_SQL_WANT}장 그대로**이고 목록도 ${AS_VOL_SQL_WANT}개다 (🔵 이번 판은 풀 것이 없다)"
    [ "${vlt:-0}" = "1" ] && ok "마지막이 $AS_VOL_LAST 이다 (여든한째가 푼 장이 **아직 있다**)" \
      || { bad "볼륨에 $AS_VOL_LAST 이 ${vlt:-?}개다 — 1 을 기대했다. 🔴 **번호 잣대가 빗나가 있다**"; doubt; }
  elif [ "${vs:-x}" = "$AS_VOL_SQL_WAS" ] && [ "${vj:-x}" = "$AS_VOL_SQL_WAS" ]; then
    VOLPHASE=TODO
    ok "볼륨이 **${AS_VOL_SQL_WAS}장**이다 (🔵 이 판은 전 = 후 라 위 가지와 같은 수다)"
  else
    bad "볼륨이 .sql ${vs:-?} · idx ${vj:-?} 다 — ${AS_VOL_SQL_WANT} 을 기대했다"
    say "      🔴 **.sql 과 idx 가 다르면** 목록에 없는 파일이 있다는 뜻이고,"
    say "         drizzle 이 그것을 **아예 모릅니다**(적용이 0건으로 조용히 끝납니다)."
    say "      🔴 **누가 옛 판의 묶음을 풀었을 수 있습니다**(128·129·131·132·134·136·137장짜리)."
    say "      🔴🔴 **이번 판은 묶음을 안 풉니다** — 수가 달라졌다면 **이 배포 바깥의 일**입니다."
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
      && ok "**이번 판이 올릴 ${AS_VOL_NEW_WANT}장을 다 봤다** (🔵 0장이라 고리가 0바퀴 돈 것이 맞다)" \
      || { bad "본 장 ${NSEEN} · 짝으로 있는 장 ${NS} 다 — ${AS_VOL_NEW_WANT} 을 기대했다"; doubt; }
    say "      🔴 **고리를 지우지 않았습니다** — 1건이 생기는 날 AS_VOL_NEW 만 채우면 그대로 돕니다."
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
  hm "🔴 **이 판에서는 나올 수 없는 꼴입니다** — 전 = 후(${AS_VOL_SQL_WANT})라 둘 다 DONE 이어야 합니다"
  say "      🔴 두 값이 서로 다르게 적혀 있다는 뜻입니다 — AS_DB_MIGS_* 와 AS_VOL_SQL_* 를 보세요."
  say "      🔵 1건이 생기는 판에서는 **이 가지가 맞는 꼴**입니다(묶음을 푼 직후·적용 전)."
else
  bad "DB 는 $DBPHASE 인데 볼륨은 $VOLPHASE 다 — 🔴 **DB 가 앞서 있다.** 멈추고 사람이 보세요"
  say "      🔴 볼륨에 없는 .sql 이 DB 에 적용돼 있다는 뜻입니다 — 누가 다른 길로 올렸습니다."
  doubt
fi
# ══════════════════════════════════════════════════════════════════════
# ── 3. 들여올 tar **둘** (🔵 묶음은 안 보낸다) ─────────────────
# ══════════════════════════════════════════════════════════════════════
step "3. 들여올 tar **둘** — **옮기다 깨졌는가** (🔵 이 판은 묶음이 없다)"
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
  say "   86-build.sh --go 가 꼬리말에 찍어 주는 **두 줄**을 이 파일의 TARS 에 그대로"
  say "   붙여 넣은 **뒤에** scp 하세요. 쉰세째에는 빈 표가 그대로 올라가 --preload 가"
  say "   ✗ 둘로 멈췄습니다."
  say "   🔵 **묶음 값 둘(MIGTAR_SIZE·MIGTAR_MD5)은 이 판에서 빈 값 그대로 둡니다** —"
  say "      올릴 .sql 이 0건이라 묶음을 안 만듭니다. 🔴 **채우지 마세요.**"
  say "      🔴 1건이 생기는 판에서는 **그 둘도 함께** 채워야 합니다(83번에는 아예 없었습니다)."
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
say "── 3-ㄴ. 🔵🔵 **마이그레이션 묶음** — 🔵 **이번 판은 안 보냅니다**(.sql 0건)"
say "🔴 **83번에는 이 절이 통째로 없었습니다**(휴가는 .sql 이 이미지 안에서 돕니다)."
say "🔴🔴 **85번과 뜻이 뒤집힙니다** — 거기는 「이번 판의 묶음이 와 있고 지문이 맞는가」"
say "   였고, 여기서는 **「새 묶음이 안 왔는가」**입니다."
say "   🔴 **절을 지우지 않았습니다** — 1건이 생기는 날 AS_VOL_NEW · AS_VOL_NEW_WANT ·"
say "      MIGTAR_SIZE · MIGTAR_MD5 넷만 채우면 아래가 그대로 돕니다(82-deploy.sh 의 꼴)."
say "🔴 1건이 생기는 판에서 **묶음을 안 보내면 --migrate 가 0건으로 조용히 끝납니다**(31·39번)."
if [ "${AS_VOL_NEW_WANT:-0}" = "0" ]; then
  say "🔵 **올릴 .sql 이 0건이라 묶음을 안 봅니다** — 볼륨은 이미 ${AS_VOL_SQL_WANT}장입니다."
  if [ ! -f "$MIGTAR" ]; then
    ok "incoming 에 묶음이 **없다** (🔵 이번 판은 없어도 된다)"
  else
    msz=$(stat -c %s "$MIGTAR" 2>/dev/null)
    mm5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
    printf '      묶음 — %s바이트 · md5 %s\n' "${msz:-?}" "${mm5:-?}"
    printf '      여든한째의 묶음(%s장) — %s바이트 · md5 %s\n' "$AS_VOL_SQL_WANT" "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
    if [ "${mm5:-x}" = "$OLD_MIGTAR_MD5" ]; then
      ok "그 묶음은 **여든한째의 것이다**(어제 풀린 것) — 🔵 그대로 두세요"
      say "      🔴 **place_migs 는 이 판에서 아무것도 안 풉니다** — 0건이라 돌아섭니다."
    else
      bad "🔴🔴 incoming 에 **처음 보는 묶음**이 있다 — ${mm5:-?} (기대 $OLD_MIGTAR_MD5)"
      say "      🔴 **이번 판은 묶음을 안 보냅니다.** 누가 다른 판의 것을 올렸습니다."
      say "      🔴 **풀지 마세요** — 볼륨(${AS_VOL_SQL_WANT}장)이 엉뚱한 판으로 덮일 수 있습니다."
      doubt
    fi
  fi
elif [ ! -f "$MIGTAR" ]; then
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
      *) bad "묶음의 지문이 **비어 있다** — 86-build.sh --go 꼬리말의 두 줄을 채우세요" ;;
    esac
  elif [ "${mm5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    bad "🔴🔴 **그것은 여든한째의 묶음이다**(${AS_VOL_SQL_WAS}장) — 풀면 볼륨이 ${AS_VOL_SQL_WAS}장 그대로다"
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
  # 🔴🔴 **그 장의 생김새** — 지우는 문장 0 · UPDATE **0** · ADD VALUE **0**.
  #    🔴 **UPDATE 는 주석과 'ON UPDATE' 를 걷고 센다** — 0137 의 외래키 줄에
  #       ON UPDATE no action 이 있어 **날것으로 세면 1** 이 나온다[실측 2026-12-14].
  #       🔴 그 거르개를 지우면 **멀쩡한 묶음이 ✗** 다.
  for t in $AS_VOL_NEW; do
    NM=$(tar -tzf "$MIGTAR" 2>/dev/null | grep -E "^drizzle/${t}_.*[.]sql" | head -1)
    if [ -z "${NM:-}" ]; then bad "묶음 안의 $t 을 못 읽었다"; continue; fi
    TB=$(tar -xzOf "$MIGTAR" "$NM" 2>/dev/null)
    traw=$(printf '%s\n' "$TB" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tnet=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -ciE "$DESTRUCTIVE_RE" || true)
    tupdraw=$(printf '%s\n' "$TB" | grep -c 'UPDATE ' || true)
    tupd=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -v 'ON UPDATE' | grep -c 'UPDATE ' || true)
    tav=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'ADD VALUE' || true)
    tct=$(printf '%s\n' "$TB" | grep -v "$SQL_COMMENT_RE" | grep -c 'CREATE TABLE' || true)
    tev=$(printf '%s\n' "$TB" | grep -cF "$TBL_NAME" || true)
    printf '      %s — 지우는 문장 날것 %s/걷은뒤 %s(기대 0) · 🔵 UPDATE 날것 %s/걷은뒤 %s(기대 0) · ADD VALUE %s(기대 0) · CREATE TABLE %s(기대 1) · [%s] %s줄\n' \
      "$t" "${traw:-?}" "${tnet:-?}" "${tupdraw:-?}" "${tupd:-?}" "${tav:-?}" "${tct:-?}" "$TBL_NAME" "${tev:-?}"
    if [ "${tnet:-x}" = "0" ] && [ "${tupd:-x}" = "0" ] && [ "${tav:-x}" = "0" ] \
       && [ "${tct:-x}" = "1" ] && [ "${tev:-0}" -ge 1 ] 2>/dev/null; then
      ok "$t 이 **지우는 문장 0 · UPDATE 0 · ADD VALUE 0 · CREATE TABLE 1** 이다 (86-build.sh 의 4-ㄷ 과 같은 값이다)"
      say "      🔵 **기존 줄을 한 줄도 안 건드립니다** — 84번의 8절을 뺀 까닭입니다."
      say "      🔵 날것 ${tupdraw:-?} / 걷은뒤 ${tupd:-?} 가 **맞는 모양**입니다(외래키의 ON UPDATE no action 한 줄)."
    else
      bad "$t 이 지우는 문장 ${tnet:-?} · UPDATE ${tupd:-?} · ADD VALUE ${tav:-?} · CREATE TABLE ${tct:-?} · 표식 ${tev:-?} 다"
      say "      🔴 **86-build.sh 의 4-ㄷ 과 다른 수**라면 보낸 묶음이 저장소와 어긋납니다."
      say "      🔴🔴 **UPDATE 가 0 이 아니면 멈추세요** — 이 판은 「바뀌는 줄이 없다」가 전제이고"
      say "         그것이 깨지면 **84-deploy.sh 의 8절을 되살려야** 합니다(머리말 ⑤)."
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
say "── 4-ㄱ. 연락서 폴더 — 🔵 **이번 판과는 무관하지만 안 뺀다**"
say "🔵 **83번과 같은 뜻으로 돌아왔습니다** — 85번에서는 그 판의 갈래 넷이 이 폴더를"
say "   건드려 **제 뜻으로** 돌았습니다. 🔵 **이번 갈래 둘은 공유폴더를 안 건드립니다.**"
say "   🔴 **그래도 안 뺐습니다** — 「한 번 빼면 다시 넣는 사람이 없다」가 규율이고,"
say "      이 줄은 **읽기만** 합니다(ls)."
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
say "🔴🔴 **이번 판은 PO 가 모르는 것을 하나 늘립니다 — 아홉에서 열이 됩니다**(머리말 ⑩)."
say "   🔵 **이 배포는 DB 를 한 글자도 안 바꿉니다** — 스키마도 공용 묶음도 그대로입니다."
say "   🔴🔴 **그런데도 늘어나는 까닭은 「같은 표를 고치는 코드」입니다** —"
say "      PO 는 **domestic_order_due_dates 를 제 코드로 고칩니다.** 그 집은 이번에 고친"
say "      **조인 두 자리**도, **[납기일 확정] → 사내 목표 완료일** 묶기도 모릅니다."
say "      🔴 **PO 로 같은 줄을 고치면 수리 건이 안 따라갑니다** — 오류도 알림도 없습니다."
say "   🔵 **지금은 안전합니다** — 2026-11-08 에 직원의 PO 접근 권한을 다 뺐습니다."
say "   🔴 이 절은 PO 가 repair_cases 에 **여전히 쓸 수 있는가**를 봅니다(뒷걸음 자리)."
say "   🔴 **PO 를 다시 여는 날 열을 한 묶음으로 이식하세요.**"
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
# ── 🔵 **8절이 없다 — 84번에서 뺀 자리다** ────────────────────────────
# ══════════════════════════════════════════════════════════════════════
#   🔴 84-deploy.sh 의 8절은 **운영에서 달라질 것**(공수시간 세 줄과 바뀔 견적서
#      장수)을 SELECT 로 미리 재어 보여 주었다. 0136 이 **운영 자료를 덮어쓰는
#      UPDATE 를 둘** 들고 있어서, 사람이 --migrate 로 갈지를 **그 숫자를 보고**
#      정해야 했기 때문이다.
#   🔵 **이 판은 .sql 이 0장이다** — 올릴 문장 자체가 없으니 「달라질 값」을 미리 잴
#      것도 없다(86-build.sh 의 4-ㄴ·4-ㄷ 이 값으로 못 박는다).
#      🔵 85번은 0137 한 장이 **표를 더하기만** 해서 뺐다 — 이 판은 한 걸음 더 멀다.
#   🔴🔴 **같이 뺀 것들**: AS_LABOR_*(넷) · AS_INV_HOURS_WANT · AS_OUT_HOURS_WANT ·
#      AS_HOURLY_RATE_NOTE · AS_QUOTES_*(다섯) · AS_DB_PROBE_SQL ·
#      그리고 --migrate 의 **6-ㅅ 안에 있던 UPDATE ①·② 확인 블록**.
#   🔴🔴 **자료를 덮어쓰는 판이 다시 오면 84-deploy.sh 에서 그 전부를 한 벌로
#      되살려라** — 하나만 되살리면 **아무것도 안 재는 ✓** 가 된다.
#   🔵 **그때는 84-build.sh 의 8절과 질의를 글자 그대로 맞춰라** — 길이 다르면
#      개발 PC 의 수와 NAS 의 수가 **왜 다른지** 영영 못 가른다.
#   🔵 **--count 는 그대로 있다** — 그쪽은 「달라질 값」이 아니라 「지금 몇인가」를
#      세는 자리라, 바뀌는 줄이 없는 판에서도 **전후 맞대기**로 쓸모가 있다.

# ══════════════════════════════════════════════════════════════════════
# ── --count : 🔴 **이 배포가 보여 주는 것이 달라지는 자리를 센다** ────
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **82번의 ⓪~㉑ 은 A/S 와 재고의 자리였다** — 내자 줄 · 고장 개소 태그 ·
#      권한 행 · 견적 결재 · 납기 확정 · [수리 대기] 단계 · 반환 신청 · 첨부 분류 ….
#      🔴 **재고가 다시 올라가는 판에서는 82-deploy.sh 의 effect_counts 를
#         통째로 가져와라** — 그 안에 ⓪~㉑ 과 잣대 검사 여덟이 **한 벌**로 들어 있다.
#   🔵 **이 판도 A/S 의 자리 여덟(①~⑧)을 센다** — 🔴 **85번과 과녁이 다르다.**
#      85번은 **고객 안내 현황 · 양식 설정 표 · 견적서**를 셌고, 이 판은
#      **납기요청일 회차의 확정 · 수리 건의 사내 목표 완료일 · 분할 발주 줄**을
#      센다(이번 갈래 둘이 닿는 자리).
#      🔴 양식 설정 쪽이 다시 바뀌는 판에서는 85-deploy.sh 의 것을 가져와라.
#      🔴 공수시간 쪽이 다시 바뀌는 판에서는 84-deploy.sh 의 것을 가져와라.
#      🔴 휴가가 다시 올라가는 판에서는 83-deploy.sh 의 것을 가져와라.
#   🔴🔴 **참고값을 한 줄도 안 적었다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없다.
#      🔵 개발 DB 는 **데모 자료**라 수가 아주 다르다(「개발 DB 엔 과거 건이 없다」 —
#         연락서 469장이 개발에서는 3장이었다).
#      🔴 **지어낸 수를 적는 것이 안 적는 것보다 나쁘다** — 다음 판이 그것을 실측으로
#         읽는다. 🔵 **이 판이 찍는 수가 다음 판의 참고값**이 된다.
#   🔴 **✗ 를 내는 자리는 잣대 검사뿐이다**(없는 값으로 물어 0 이 나오는가).
#      단계로 갈리는 판정은 **2절과 6절**이 한다 — 여기는 **세기만** 한다.
#      🔵 **8절이 없어져서 「2절과 6절」이 됐다**(84번은 셋이었다 — 머리말 ⑤).
#   🔴 **GROUP BY 1 을 쓰지 않는다.** 62번이 그것 때문에 질의 둘이 통째로 거절돼
#      **✓ 를 띄운 채 속이 비어** 있었다. 🔵 ② 는 **group by n** 으로 적었다.
#   🔴 표·칸 이름은 전부 **공용 스키마에서 확인한 것**이다
#      [실측 2026-12-14 · vendor/dss-core/src/schema]. 지어내지 않았다.
#      🔵 쓰는 표 셋: repair_cases(is_deleted · internal_target_shipment_date ·
#         received_at) · domestic_orders(is_deleted · repair_case_id) ·
#         domestic_order_due_dates(domestic_order_id · confirmed_at · delivered_date ·
#         due_date). 🔴 **domestic_order_due_dates 에는 is_deleted 가 없다**(하드 삭제).
effect_counts() {
  step "🔢 이 배포가 **보여 주는 것**이 달라지는 자리 — 세기만 한다 (전부 select)"
  say "🔵🔵 **이 배포는 DB 를 한 글자도 안 바꿉니다**(.sql 0건 · 85번과 다릅니다)."
  say "   🔵 **①~⑧ 이 전부 전에도 뒤에도 같아야** 합니다 — 이 배포는 **파일도 줄도**"
  say "      **하나도 지우거나 고치지 않습니다.**"
  say "   🔴🔴 **그러면 무엇을 보는 자리인가** — **기능이 걸리는 모수**입니다:"
  say "      · **③** 갈래 ㄱ 의 설계 근거(목표 완료일이 이미 찬 건 — 실측 18건)"
  say "      · **④⑤** 갈래 ㄱ 이 **손을 못 대는** 건(확정 여럿 · 인수일보다 이른 날짜)"
  say "      · **⑥⑦** 갈래 ㄴ 이 지키는 건(분할 발주 · 납품 기록이 둘 이상인 건)"
  say "      🔵 **달라지는 것은 사람이 [납기일 확정]을 누른 뒤**입니다 — 이 배포 자체가"
  say "         아니라 **그 뒤의 조작**이 값을 바꿉니다."
  say "🔴🔴 **갈래 ㄴ(조인 고침)은 이 수들로 「고쳐졌다」를 못 보입니다** — 그 고침은"
  say "   **DB 에 아무 자국도 안 남깁니다.** ⑥⑦ 은 「그 고침이 지키는 건이 몇인가」일"
  say "   뿐입니다. 🔵 **담겼는지는 도구 이미지의 표식 둘**이 봅니다(--preload)."
  say "🔴 **참고값을 안 적었습니다** — 운영 A/S DB 를 개발 PC 에서 잰 적이 없습니다."
  say "   🔵 **올리기 전에 한 번, 올린 뒤에 한 번** 돌려 **두 로그를 맞대세요.**"
  say "   🔵 이 판이 찍는 수가 **다음 판의 참고값**이 됩니다."
  say "🔴 **✗ 를 내는 것은 잣대 검사뿐입니다**(없는 값으로 물어 0 이 나오는가)."

  local a b c d e f g h n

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
  #    🔵 84번의 그 질의를 글자 그대로 두었다 — 잣대는 갈래가 바뀌어도 그대로 산다.
  n=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_REQ_PROBE_SQL")
  printf '      없는 분류로 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "DB 에 묻는 잣대가 **살아 있다** (아래 수를 믿을 수 있다)" \
    || bad "없는 분류를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 아래 수도 못 믿는다"

  # ── ② 수리 건마다 확정된 회차가 몇인가 — 🔴 group by n (GROUP BY 1 을 쓰지 않는다)
  say ""
  say "── ② **수리 건마다 확정된 회차가 몇인가** (🔴 갈래 ㄱ 의 판정이 이 수를 봅니다)"
  pgrows "$ASC_BOX" "$ASC_DB" "$ASC_REQ_BY_STATUS_SQL" | sed 's/^/        /'
  say "      🔵 **왼쪽이 「확정된 회차 수」 · 오른쪽이 「그런 수리 건이 몇인가」**입니다."
  say "      🔴🔴 **1 인 건에서만 목표 완료일이 들어갑니다** — 2 이상이면 **어느 날짜인지**"
  say "         **사람만 알기 때문에** 안 쓰고 읽어야 닫히는 알림만 올립니다."
  say "      🔵 **이 목록은 전후로 같아야** 합니다 — 이 배포는 확정을 하나도 안 만듭니다."
  say "      🔵 **확정이 하나도 없는 건은 이 목록에 안 나옵니다**(조인이 걸러 냅니다)."

  # ── ③ 🔴 갈래 ㄱ 의 핵심 수 — 설계 근거가 된 그 수
  say ""
  say "── ③ 🔴🔴 **확정된 회차가 있는 수리 건 가운데 사내 목표 완료일이 이미 적힌 건**"
  c=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_CONDOLENCE_SQL")
  printf '      그 건 %s개\n' "${c:-?}"
  if [ -z "${c:-}" ]; then
    unk "목표 완료일이 이미 찬 건" "못 쟀다 — 사람이 보세요"
  else
    ok "목표 완료일이 이미 찬 건을 값으로 쟀다 (${c}개)"
    say "      🔴🔴 **이 수가 이 기능의 설계 근거입니다** — 2026-12-14 실측에서 **18건이**"
    say "         **전부 차 있었습니다.** 그래서 「빈 칸에만 쓴다」가 아니라 **덮어쓰기**를"
    say "         골랐습니다(안 그러면 이 단추가 **한 건에서도 안 돕니다**)."
    say "      🔴 **0 에 가깝게 나오면 그 전제가 흔들린 것**입니다 — 멈추고 알리세요."
    say "      🔵 **이 수는 전후로 같아야** 합니다 — 이 배포 자체는 아무 값도 안 씁니다."
    say "         🔴 **달라지는 것은 사람이 [납기일 확정]을 누른 뒤**입니다."
  fi

  # ── ④ 🔴🔴 확정이 여럿인 건 — 표가 있을 때만 묻는다
  say ""
  say "── ④ 🔴🔴 **확정된 회차가 여럿인 수리 건** — 그 건에서는 **안 쓰고 알림만** 올라간다"
  say "🔴 **표가 있는지 먼저 묻습니다** — 없는데 질의를 던지면 42P01(표 없음)로"
  say "   거절되고, 그 빈 결과가 **진짜 결함처럼** 보입니다."
  say "   🔵 **묻는 표를 이 판의 과녁으로 바꿨습니다**(85번은 양식 설정 표였습니다)."
  n=$(has_table "$ASC_BOX" "$ASC_DB" "$ASC_LIMITED_TABLE")
  printf '      %s 표가 있나: %s (기대 1)\n' "$ASC_LIMITED_TABLE" "${n:-?}"
  if [ -z "${n:-}" ]; then
    unk "그 표" "못 쟀다 — $ASC_BOX 가 도는지 보세요"
  elif [ "$n" = "0" ]; then
    bad "$ASC_LIMITED_TABLE 가 **없다** — 🔴 납기요청일 회차 표가 사라졌다. 멈추고 알릴 것"
  else
    d=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_LIMITED_SQL")
    printf '      확정이 여럿인 건 %s개\n' "${d:-?}"
    if [ -z "${d:-}" ]; then
      hm "표는 있는데 수를 못 쟀습니다 — 사람이 보세요"
    else
      ok "확정이 여럿인 건을 값으로 쟀다 (${d}개)"
      say "      🔵 **0 이면 이 기능이 모든 건에 손을 댈 수 있다는 뜻**입니다."
      say "      🔴 **0 이 아니면 그만큼은 사람이 수리 건 상세에서 직접 맞춰야** 합니다 —"
      say "         그 건에서는 「납기일은 확정했습니다. 다만 …」 알림이 뜹니다."
      say "      🔵 ② 의 목록에서 **왼쪽이 2 이상인 줄의 합**과 같아야 합니다."
    fi
  fi

  # ── ⑤ 🔴 인수일보다 이른 확정 — 못 넣는 줄
  say ""
  say "── ⑤ 🔴 **확정 날짜가 인수일보다 이른 줄** (수리 건에 **못 넣는** 줄)"
  e=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_EMP_SQL")
  printf '      그 줄 %s개\n' "${e:-?}"
  if [ -z "${e:-}" ]; then unk "인수일보다 이른 확정" "못 쟀다"
  else
    ok "인수일보다 이른 확정을 값으로 쟀다 (${e}개)"
    say "      🔵 **수리 건 저장이 날짜 넷에 똑같이 거는 잣대**입니다 — 우회하지 않습니다."
    say "         우회하면 **사람이 화면에서는 적을 수 없는 날짜**가 이 단추로 들어갑니다."
    say "      🔴 **그 줄에서는 확정만 되고 목표 완료일은 안 바뀝니다** — 알림이 뜹니다."
    say "      🔵 **0 이어도 정상**입니다(늦게 접수한 건·과거 건을 옮겨 적은 줄에서 납니다)."
  fi

  # ── ⑥ 🔴 갈래 ㄴ 의 모수 — 분할 발주
  say ""
  say "── ⑥ 🔴🔴 **분할 발주 — 한 수리 건에 살아 있는 내자 줄이 둘 이상인 건**"
  f=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_STEPS_SQL")
  printf '      그 건 %s개\n' "${f:-?}"
  if [ -n "${f:-}" ]; then
    ok "분할 발주 건을 값으로 쟀다 (${f}개)"
    say "      🔵 **갈래 ㄴ(조인 고침)이 걸리는 모수**입니다 — 줄이 하나뿐인 건에서는"
    say "         「다른 줄」이 애초에 없어 옛 질의도 새 질의도 같은 답을 냅니다."
    say "      🔵 **이 수는 전후로 같아야** 합니다 — 이 배포는 줄을 안 더하거나 지웁니다."
  else
    unk "분할 발주 건" "못 쟀다"
  fi

  # ── ⑦ 🔴 갈래 ㄴ 이 실제로 막는 꼴
  say ""
  say "── ⑦ 🔴🔴 **그 가운데 납품 기록을 가진 줄이 둘 이상인 건** (🔴 이 고침이 지키는 건)"
  g=$(pgn "$ASC_BOX" "$ASC_DB" "$ASC_DELEG_SQL")
  printf '      그 건 %s개\n' "${g:-?}"
  [ -n "${g:-}" ] && ok "그 건을 값으로 쟀다 (${g}개)" || unk "납품 기록이 둘 이상인 건" "못 쟀다"
  say "      🔴🔴 **고치기 전에는 그 줄들이 언제나 0 으로 세어졌습니다** — 모호로 안 걸리고"
  say "         **수리 건의 실제 출하일을 말없이 덮었습니다.**"
  say "      🔵 **0 이어도 정상**입니다 — 아직 그런 건이 없다는 뜻이고, 그때도 고침은 옳습니다."
  say "      🔴 **⑥ 보다 클 수 없습니다** — 크면 질의가 서로 다른 것을 세고 있습니다."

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

  # ── 🔵 **여든한째가 만든 표** — 🔴 이 판에서는 **「아직 있는가」(뒷걸음)**다
  say ""
  say "── 🔵🔵 **표 ${TBL_NAME}** — 🔴 **여든한째가 만든 표가 아직 있는가**(뒷걸음)"
  say "   🔴 **뜻이 85번과 뒤집혔습니다** — 거기서는 「이 배포가 만드는 표」였습니다."
  a=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_HAS_SQL")
  printf '      [%s] 가 있나: %s (기대 1 — 늘 있어야 한다)\n' "$TBL_NAME" "${a:-?}"
  if [ -z "${a:-}" ]; then
    unk "그 표" "못 쟀다 — $TBL_BOX 가 도는지 보세요"
  elif [ "$a" = "0" ]; then
    bad "그 표가 **없다** — 🔴 **여든한째의 적용이 되감겼다.** 멈추고 알릴 것"
    say "      🔴 그러면 **고객 안내 현황의 켬/끔 상자가 통째로 죽습니다.**"
  else
    b=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_COUNT_SQL")
    c=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_ROWS_SQL")
    printf '      칸 %s개 (기대 %s) · 줄 %s개 (기본 %s · 최대 %s)\n' \
      "${b:-?}" "$TBL_COLS_WANT" "${c:-?}" "$TBL_ROWS_AFTER" "$TBL_ROWS_MAX"
    ok "그 표가 **그대로 있다** (🔵 여든한째의 적용이 살아 있다는 뜻입니다)"
    say "      🔵 **줄이 ${TBL_ROWS_AFTER}~${TBL_ROWS_MAX}개면 정상**입니다 — 씨앗 줄은 없고,"
    say "         사람이 화면에서 끄면 늡니다(「행이 없으면 켬」)."
    say "      🔴 **칸이 ${TBL_COLS_WANT}개가 아니면 멈추세요** — 같은 이름으로 다시 만든 표일 수 있습니다."
  fi
  # 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
  n=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_PROBE_SQL")
  printf '      없는 표를 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "표를 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 표를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"
}

if [ "$MODE" = "--count" ]; then
  effect_counts
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '%s\n' "🔵 --count 는 **아무것도 안 바꿉니다.** 올리기 전과 뒤에 한 번씩 돌려 맞대세요."
  printf '%s\n' "   🔵🔵 **이 배포에서 달라지는 자리가 하나도 없습니다** — .sql 이 **0건**입니다."
  printf '%s\n' "      🔴 **①~⑧ 이 전부 전후로 같아야** 합니다. 하나라도 달라졌으면"
  printf '%s\n' "         **이 배포와 무관한 다른 일**이 있었던 것입니다 — 사람이 보세요."
  printf '%s\n' "   🔴🔴 **그러면 이 수들을 왜 세는가** — **기능이 걸리는 모수**를 남기려고 셉니다:"
  printf '%s\n' "      · **③** 목표 완료일이 이미 찬 건 — 🔴 **덮어쓰기를 고른 근거**(실측 18건)"
  printf '%s\n' "      · **④⑤** 갈래 ㄱ 이 손을 못 대는 건(확정 여럿 · 인수일보다 이른 날짜)"
  printf '%s\n' "      · **⑥⑦** 갈래 ㄴ 이 지키는 건(분할 발주 · 납품 기록이 둘 이상인 건)"
  printf '%s\n' "      🔵 **달라지는 것은 사람이 [납기일 확정]을 누른 뒤**입니다."
  printf '%s\n' "   🔴 **참고값이 한 줄도 없습니다** — 운영 A/S DB 를 잰 적이 없기 때문입니다."
  printf '%s\n' "      🔵 개발 DB 는 데모 자료라 수가 아주 다릅니다(연락서 469장이 개발에선 3장)."
  printf '%s\n' "      🔵 **이 로그의 수가 다음 판의 참고값**입니다. 두 번 돌려 맞대세요."
  printf '%s\n' "   🔵 **85번의 ①~⑧(고객 안내 현황·양식 설정 표)은 이 판에 없습니다** — 그 갈래는"
  printf '%s\n' "      이번에 한 줄도 안 올라갑니다. 🔴 다시 올라가는 판에서는 85-deploy.sh 에서"
  printf '%s\n' "      가져오세요(84-deploy.sh 에는 공수시간·첨부 분류 쪽이 있습니다)."
  [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && exit 0
  exit 1
fi

if [ "$MODE" = "--check" ]; then
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s   · 단계 %s · DB %s · 볼륨 %s · 안 바뀌는 DB %s\n' \
    "$PASS" "$FAIL" "$UNK" "$PHASE" "${DBPHASE:-?}" "${VOLPHASE:-?}" "$DBKEEP"
  printf '\n%s\n' "🔵 --check 는 **아무것도 안 바꿨습니다.**"
  printf '%s\n' "   다음: tar **둘**을 보낸 뒤 --preload → --check → --migrate → --go"
  printf '%s\n' "   🔵 **이번 판은 --migrate 가 DB 를 안 바꿉니다**(0건):"
  printf '%s\n' "      덤프를 뜨고 · 🔵 **묶음은 안 풀고** · **도구 태그를 갈고** ·"
  printf '%s\n' "      db:preflight · db:migrate 를 돌린 뒤"
  printf '%s\n' "      **수가 ${AS_DB_MIGS_WANT} 그대로인지** 다시 세고 ·"
  printf '%s\n' "      **여든한째가 만든 표 ${TBL_NAME} 와 칸 둘이 아직 있는지**를 값으로 봅니다."
  printf '%s\n' "   🔴🔴 **그래도 --migrate 를 건너뛰지 마세요** — 그 단계가 **도구 태그를 갑니다.**"
  printf '%s\n' "      건너뛰면 운영의 도구가 **옛 몸통**으로 남습니다."
  printf '%s\n' "   🔵 **운영 자료를 덮어쓰는 문장은 한 줄도 없습니다**(올릴 .sql 이 0장) —"
  printf '%s\n' "      그래서 84번의 8절(달라질 값을 미리 재는 절)이 이 판에도 없습니다."
  printf '%s\n' "   🔵 **묶음은 안 보냅니다** — 볼륨이 이미 ${AS_VOL_SQL_WANT}장입니다."
  printf '%s\n' "      🔴 **_images-85 의 138장짜리도 다시 보내지 마세요** — 어제 이미 풀렸고,"
  printf '%s\n' "         다시 풀면 「이번 판이 묶음을 보냈다」는 **거짓 기록**이 남습니다."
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
    say "         **안 세어 봤습니다** — 86-build.sh 가 굽기 전에 쓰였고, **--preload 가**"
    say "         **처음** 세는 자리입니다(71번은 구운 뒤 열여덟을 다 세어 적었습니다)."
    say "      🔵 71번이 **구운 번들에서** 확인해 둔 것(참고): 뒷걸음 열 중 아홉이 ≥1 이고"
    say "         shareDocRelativePath 는 **23개**였습니다. **뒷걸음이 0 이면 진짜 결함**입니다."
    say "      🔴 **기능 표식이 0 이면** 그것이 **코드 줄에서 딴 이름**인지 **문자열 리터럴**"
    say "         인지 보세요. 🔵 이 판의 셋은 **전부 한글 리터럴**입니다 —"
    say "         까닭 글([이 수리 건에는 납기일을 확정한 회차가 여럿입니다.]) ·"
    say "         인수일 안내([사내 목표 완료일에는 반영하지 못했습니다]) ·"
    say "         그 둘의 첫 머리([납기일은 확정했습니다])."
    say "         🔴🔴 **셋이 전부 같은 파일에서 옵니다**"
    say "            (src/lib/domain/confirmed-due-date-target-link.ts) — 그 파일이 안 담기면"
    say "            **셋이 한꺼번에 0** 입니다."
    say "         🔴 **그래서 0 이면 그 코드가 안 담긴 쪽일 확률이 높습니다.**"
    say "      🔴🔴 **이 판에는 ASCII 기능 표식이 하나도 없습니다** — 1-ㅂ 절부터 보세요."
    say "         **뒷걸음 쪽 ASCII**(customer_portal_form_settings · preview-excel ·"
    say "         return-candidates · shareDocRelativePath)가 ✓ 인데 한글만 0 이면 그것은"
    say "         **검사 탓**입니다(이미지를 되돌리지 마세요)."
    say "      🔴 **코드 줄에서 따온 글자는 번들에 안 남습니다** — 지역 이름은 minify 가"
    say "         갈아 치우고 export 이름은 웹팩이 줄입니다(part.drawingNo, part.note 가"
    say "         71번에서 그 실물이었습니다 — 소스 1줄 · 번들 0/0). 82번은 모듈 경로"
    say "         [kr-holidays] 로 같은 데 데었습니다(import 하나 + 주석 넷 · 번들 0)."
    if [ -n "${4:-}" ] && isnum "${ds:-}" && isnum "${dt:-}" && [ "$((ds + dt))" -ge 1 ]; then
      say "      🔴 **곁들이 글자는 1 이상입니다** — 이미지가 통째로 비어 있지는 않습니다."
      say "         🔵 이 판의 첫 곁들이는 **칸 이름**(internalTargetLink)이라"
      say "            **남는 것이 오히려 자연스럽습니다**(minify 는 속성을 안 줄입니다)."
      say "         🔵 올리지 말고 개발 PC 에서 다시 재세요(86-build.sh --verify) —"
      say "            검사 쪽이 틀린 것이면 **다시 구울 일이 아닙니다.**"
    else
      say "      🔴 **곁들이 글자도 0 입니다** — 옛 소스가 담긴 이미지일 수 있습니다."
      say "         🔵 다만 이 판의 곁들이에는 **export 이름**(INTERNAL_TARGET_NOT_LINKED_MESSAGE)이"
      say "            섞여 있어 **멀쩡한 판에서도 0 일 수 있습니다** — 곁들이 0 만으로"
      say "            결함이라 단정하지 마세요."
      say "         🔴🔴 **번들 표식이 아예 없는 갈래가 하나 있습니다**(조인 고침) —"
      say "            그 갈래는 **도구 표식 둘**(dueDateCountByLine · deliveredCountByLine)이"
      say "            **유일하게** 가립니다."
    fi
  fi
}

# 🔵 **판정에 안 쓰고 찍기만 하는 곁들이.**
#    🔴🔴 **이 판의 곁들이 넷 가운데 둘은 export 이름이다** —
#       PORTAL_TARGET_DATE_NOTE_LABEL 과 REPAIR_CASE_RETIRED_CATEGORIES.
#       웹팩이 production 에서 그 이름을 줄이므로 **0 이 나오는 것이 오히려 정상**이다.
#       🔵 속성 이름(showsInternalTargetDate)은 minify 가 안 줄여 남을 확률이 높다.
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
  #    (한 바퀴와 끊긴 것이 같은 수다). 🔵 그 자리는 **도구 표식 여섯 · 짝 파일 셋 ·
  #    핵심 파일 열셋 · 번들 표식 마흔다섯 + 공용 묶음 하나**가 대신 받친다.
  #    🔴🔴 **짝 파일이 열셋에서 셋으로 줄었다** — 그만큼 **도구 표식 여섯**이 더 무겁다.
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
    #    🔵 이 판은 기능 7 + 뒷걸음 35 + 곁들이 4 이고, **집마다 판정에 쓰는 수**는
    #       MARKS_JUDGE 표가 들고 있다(A/S 42).
    #    🔵 **CORE_BUNDLE_MARK 는 그 셈에 안 들어간다** — 아래에서 따로 센다.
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
      say "      🔴🔴 **기능 표식 셋이 전부 한글이고 전부 한 파일에서 옵니다.**"
      say "         (src/lib/domain/confirmed-due-date-target-link.ts)"
      say "         🔴 **ASCII 기능 표식이 하나도 없습니다** — 85번은 둘이었습니다."
      say "      🔴 **한글만 한꺼번에 0 이면 1-ㅂ 절부터 보세요** — 그때는 이미지가 아니라"
      say "         검사가 깨진 것입니다(**뒷걸음 ASCII** 가 ✓ 인 것이 그 증거입니다)."
      say "      🔵 **곁들이 넷 가운데 하나는 export 이름**입니다 — 0 이어도 결함이 아닙니다."
      say "      🔵 위 **곁들이**의 수를 **다음 판이 이 로그에서 읽습니다.**"
      say "      🔴🔴 **갈래 ㄴ(조인 고침)은 이 번들 검사로 못 가립니다** — 글자가 한 자도"
      say "         안 바뀌었습니다. 아래 **도구 표식 둘**이 그 자리입니다."
    else
      bad "$NAME 번들 표식을 ${MKRAN}개만 돌았다 — ${MKWANT}개를 기대했다. APPMARKS 표가 깨졌다"
    fi
    # ══ 🔵🔵 **공용 묶음이 「구운 결과」에 아직 있는가** — 85번의 자리 · 뜻이 뒤집혔다
    #   🔴 **APPMARKS 밖의 표식이라 따로 센다**(86-build.sh 의 5-ㅂ 은 src/ 만 훑는다).
    #      그래서 위의 「판정에 쓴 표식」 수에는 **안 들어간다** — 아래가 한 번 더 찍는다.
    #   🔴🔴 **이 줄이 ✗ 면 vendor/dss-core 가 되감긴 채로 구워진 것**이다.
    #      오류가 한 줄도 안 나고 **견적서 목록 화면만 옛날**이라 아무도 신고하지 않는다.
    #   🔵 옛 핀(9843b655)의 그 글자는 「… 품명」에서 끝난다 — **전문으로 맞대야** 갈린다.
    #   🔴 **이번 범위는 vendor/ 를 0줄 건드린다** — 이 ✓ 는 「어제 것이 그대로 있다」는 뜻이다.
    say ""
    say "      🔵🔵 **공용 묶음(vendor/dss-core)이 구운 결과에 아직 있는가** — APPMARKS 밖의 표식 하나"
    bundle_mark "$NEW" "$CORE_BUNDLE_MARK" "$NAME 번들에 **여든한째의 견적서 목록 화면**이 그대로 있다 (되감긴 핀이면 「… 품명」에서 끝나 0 이 된다)"
    say "      🔵 **이 표식은 위의 「판정에 쓴 표식 ${MKWANT:-?}개」에 안 들어갑니다** — 셈이 따로입니다."
    say "      🔴 ✗ 면 **올리지 말고 개발 PC 에서 서브모듈을 받아 다시 구우세요.**"
    say "      🔴 **✓ 라고 「이번 판이 뭔가 올렸다」로 읽지 마세요** — 이번 범위는 vendor/ 를"
    say "         **0줄** 건드립니다. 이것은 **뒷걸음**을 재는 자리입니다."
    say "      🔵 **그 글자가 97바이트 한글**이라 1-ㅂ 이 ✗ 면 여기도 함께 0 이 됩니다 —"
    say "         그때는 **검사 탓**입니다(이미지를 되돌리지 마세요)."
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
      ok "도구 표식 ${TMW}개를 다 돌았다 (갈래 둘을 다 가렸다)"
      say "      🔴 **여섯이 서로 다른 자리입니다** —"
      say "         쓰는 함수(mutations/domestic-orders.ts · applyRepairCaseInternalTargetLink) ·"
      say "         액션이 나름(actions/domestic-orders.ts · internalTargetLink) ·"
      say "         화면이 모음(domestic-order-link-notices.ts · internalTargetLink) ·"
      say "         단추가 부름(DomesticOrderListScreen.tsx · domesticOrderLinkNoticeText) ·"
      say "         🔴 **납기요청일 조인**(dueDateCountByLine) ·"
      say "         🔴 **납품일 조인**(deliveredCountByLine)."
      say "         🔴🔴 **다섯째·여섯째는 번들에 표식이 없어 여기가 유일한 판정 자리**입니다"
      say "            (그 고침은 화면 글자를 한 자도 안 바꿉니다)."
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
      say "         🔴 **이번 범위에는 괄호·대괄호 경로가 0개라 범위 밖에서 끌어왔습니다** —"
      say "            이번 갈래가 그리는 화면 둘(내자 정리 목록과 그 상세)입니다."
      say "      🔵 **시험 목록 파일 둘이 들어 있습니다**(scripts/test-lists/*.txt) — 이번"
      say "         범위에서 바뀐 scripts/ 2장이 바로 그 둘입니다."
      say "      🔵🔵 **vendor/dss-core 의 파일이 두 줄 들어 있습니다 — 둘 다 뒷걸음입니다.**"
      say "         이번 범위는 vendor/ 를 **0줄** 건드립니다. 🔴 그 중"
      say "         **quote-list-sort.ts 는 옛 핀에 아예 없는 파일**이라, 되감긴 핀을 실으면"
      say "         **그 줄이 먼저 no 로** 떨어집니다 — 「공용 묶음이 옛 판인데 오류는"
      say "         한 줄도 안 나는」 꼴을 가르는 자리입니다."
      say "      🔴 **drizzle/ 의 .sql 은 이 목록에 없습니다** — A/S tools 는 그 폴더를 안 담습니다."
    fi
    # 🔴🔴 **/app/drizzle 안 .sql — 집마다 정반대다**(A/S·계측기 0장 ↔ 휴가 7장 ↔ 재고 28장).
    W=$(img_sql_want "$RKT")
    n=$(dock "$NEW" -c "ls $IMG_MIGDIR/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
    if [ "${W:-0}" = "0" ]; then
      printf '        %s 안 .sql: %s장 (🔴 **기대 0** — 이 집은 이미지가 정본이 아니다)\n' "$IMG_MIGDIR" "${n:-?}"
      if isnum "${n:-}" && [ "${n:-1}" = "0" ]; then
        ok "$NAME 은 drizzle/ 이 **비어 있다** (🔵 A/S 는 볼륨이 정본이다 — 그것이 맞다)"
        say "      🔵 **이번 판에는 「목숨인 줄」이 없습니다** — 올릴 .sql 이 0건이라 묶음도"
        say "         안 보냅니다. 🔴 1건이 생기는 판에서는 **묶음(3-ㄴ · 6-ㄷ)이 목숨**입니다."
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
    # ── 🔴🔴 **이번 판이 가져오는 새 파일 셋이 다 담겼는가**
    #    🔵 82-deploy.sh 에는 이 자리가 없었다(짝 파일 표를 build 쪽에만 두었다).
    #    🔴 **빠지면 화면이 import 에서 죽는다.**
    #    🔵 **drizzle/ 은 이번에 한 장도 안 늘었다** — 85번은 두 장이 늘었고 그 둘은
    #       이 표에 **일부러 안 넣었다**(A/S tools 가 그 폴더를 안 담는다).
    #       🔵 83번에는 그 둘이 이 표 안에 있었다(그 집은 이미지가 정본).
    #    🔴🔴 **셋 가운데 둘이 시험이다** — 도메인 파일 하나가 갈래 ㄱ 의 규칙 전부를
    #       들고 있고, 시험 둘이 그 규칙의 「이미 값이 있어도 덮는다」를 지킨다.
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
    # ── 🔴🔴 **지운 파일이 이미지에서도 사라졌는가** — 이번 판도 0장이라 0바퀴 돈다.
    #    🔴 84번은 2장이라 두 바퀴였다 — **절을 지우지 않았다**(83·85번도 0장이었다).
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
      && ok "지운 파일 고리가 ${TOOLMARK_GONE_WANT}바퀴 돌았다 (이번 판은 지운 파일이 0장이라 0바퀴가 맞다)" \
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
  say "🔵🔵 **이번 판은 풀 묶음이 없습니다** — 올릴 .sql 이 0건입니다."
  say "   🔵 3-ㄴ 이 **incoming 에 새 묶음이 안 왔는지**를 이미 값으로 쟀습니다."
  say "   🔴 1건이 생기는 판에서는 **--migrate 가 place_migs 로 풉니다** — 여기서는 안 풉니다."
  say "   🔴 **A/S 도구 이미지 안에는 .sql 이 한 장도 없습니다** — 볼륨이 정본입니다."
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
  printf '%s\n' "   다음: --check 로 다시 재고 → --migrate (🔵 **DB 는 안 바뀝니다** · 🔴 **도구 태그가 갑니다**)"
  printf '%s\n' "   🔵 **--migrate 가 묶음을 안 풉니다** — 올릴 .sql 이 0건입니다."
  printf '%s\n' "      🔴 **그래도 건너뛰지 마세요** — 그 단계가 **도구 태그를 갑니다.**"
  printf '%s\n' "   🔵 **8절이 없습니다** — 달라질 값이 한 줄도 없어 85번에서 뺀 그대로입니다."
  printf '%s\n' "      🔵 대신 **--count** 를 **올리기 전과 뒤에 한 번씩** 돌려 맞대세요."
  exit 0
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 덤프 · compose 사본 ═══════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════
#   🔵 **하나가 뜬다**(82번은 일곱 · 81·83·85번은 하나였다). **올라가는 집이 하나**다.
#   🔵🔵 **이 판은 DB 를 한 글자도 안 바꾼다** — 올릴 .sql 이 0장이다.
#      🔴 **그래도 덤프를 뜬다** — 82번도 0건인 판에서 그대로 떴다.
#         까닭 둘: ① --migrate 가 **도구 태그를 갈고 db:migrate 를 부른다**(그 명령이
#         무엇을 할지 이 파일은 끝까지는 모른다) · ② **되돌릴 길을 먼저 만드는 것**이
#         이 저장소의 규율이다.
#      🔵 **이번 판은 --rollback 이 깨끗하다** — 앱만 되돌리면 DB 자국이 없다.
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
  ok "되돌릴 길이 있다 (🔵 **이 판은 DB 를 안 바꾸지만 덤프는 그대로 뜬다**)"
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
#   🔵🔵 **「0건이면 읽기만 하고 돌아서는」 맨 앞 관문이 이 판에서 실제로 탄다** —
#      82·75번도 그랬다. 🔴 **그 아래 몸통을 지우지 않았다** — AS_VOL_NEW ·
#      AS_VOL_NEW_WANT 만 채우면 그대로 돈다.
#      🔵 **그래도 볼륨을 읽기는 한다** — 「안 건드린다」와 「안 본다」는 다른 말이다.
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
    bad "🔴🔴 **그것은 여든한째의 묶음이다**(${AS_VOL_SQL_WAS}장) — 풀면 볼륨이 ${AS_VOL_SQL_WAS}장 그대로다"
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
# ── 6. --migrate : 🔵 **DB 는 안 바뀐다**(0건) · 🔴 도구 하나를 간다 ───
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--migrate" ]; then
  step "6. --migrate — 🔵 **DB 는 안 바뀐다** (.sql 0건) · 🔴 **도구 태그가 간다**"
  say "🔵🔵 **85번보다 한 걸음 덜 갑니다.** 거기는 표를 하나 만들었습니다(0137)."
  say "   🔵 **이 모드가 DB 에서 바꾸는 것이 하나도 없습니다** — 올릴 .sql 이 0장입니다."
  say "   🔴🔴 **그러면 왜 돌리는가** — 이 단계가 **도구 태그를 갈기** 때문입니다."
  say "      건너뛰면 운영의 도구가 **옛 몸통**으로 남고, 그 안에서 도는 조사 스크립트와"
  say "      db:preflight·db:migrate 가 **옛 소스**로 돕니다."
  say "   🔵 **그래서 84번의 8절(달라질 값을 미리 재는 절)이 이 판에도 없습니다.**"
  say "🔴 차례가 **뜻을 갖습니다**: 덤프 → compose 사본 → 🔵 **묶음은 안 푼다**(0건) →"
  say "   **도구 태그를 간다** → **볼륨이 ${AS_VOL_SQL_WANT}장인지 본다** → db:preflight → db:migrate →"
  say "   **수가 ${AS_DB_MIGS_WANT} 그대로인지 다시 센다** → **표와 칸이 아직 있는지 본다.**"
  say "   🔵 **덤프를 그대로 뜹니다** — 「되돌릴 길부터 만든다」가 이 저장소의 차례이고,"
  say "      db:migrate 가 무엇을 할지는 이 파일이 끝까지 알지 못합니다."
  say "🔵 **다시 돌려도 안전합니다** — drizzle 은 이미 적용한 것을 건너뜁니다."
  say "   🔵 **이 판은 그 걱정이 거의 없습니다** — 올릴 것이 0건이라 몇 번을 돌려도"
  say "      **DB 가 한 글자도 안 바뀝니다.**"
  say "🔴 **db:preflight 를 부릅니다** — A/S 에만 있는 명령입니다(83번은 안 불렀습니다)."
  if [ "$DBPHASE" = "DONE" ] && [ "$PHASE_TOOL_NEW" = "$TOOLS_WANT" ]; then
    ok "DB 가 이미 ${AS_DB_MIGS_WANT} 이고 도구도 새 판이다 — 바꿀 것이 없다"
    printf '\n%s\n' "✅ 할 일이 없습니다. 다음은 --go 입니다."
    exit 0
  fi

  say ""
  say "── 6-ㄱ. 🔴 되돌릴 길부터 만든다 — **덤프 하나**"
  say "🔵🔵 **이 판은 DB 를 한 글자도 안 바꿉니다** — --rollback 이 앱만 되돌리면 끝입니다."
  say "   🔵 85번은 표가 남았고, 84번은 **운영 자료를 덮어써** 되돌아가지 않았습니다."
  say "   🔴 **그래도 덤프는 뜹니다** — 「되돌릴 길부터 만든다」가 이 저장소의 차례이고,"
  say "      82번도 0건인 판에서 그대로 떴습니다."
  say "🔵 **안 올라가는 여섯 집의 덤프는 안 뜹니다** — 그 DB 는 한 글자도 안 바뀝니다."
  say "   🔴 그 집들이 다시 올라가는 판에서는 82-deploy.sh 의 DUMPS 일곱 줄을 되살리세요."
  if ! make_dump; then stop "덤프를 못 떴습니다 — **아무것도 안 바꿨습니다.** 되돌릴 길부터 만드세요."; fi

  say ""
  say "── 6-ㄴ. compose 사본"
  backup_compose

  say ""
  say "── 6-ㄷ. 🔵🔵 **묶음** — 🔵 **이번 판은 안 풉니다**(.sql 0건) · 볼륨은 **읽어서 셉니다**"
  say "🔴 82·77·71번의 place_migs() 를 **글자 그대로 들고 있습니다**(83번에는 없었습니다)."
  say "🔵 **맨 앞 관문이 0건이면 읽기만 하고 돌아섭니다** — 82·75번도 그 가지를 탔습니다."
  say "   🔴 **「안 건드린다」와 「안 본다」는 다른 말입니다** — 볼륨이 ${AS_VOL_SQL_WANT}장인지"
  say "      **여기서 한 번 더** 셉니다(2-ㄷ 와 같은 것을 다른 때에 잽니다)."
  say "🔴 1건이 생기는 판에서는 **옛 묶음을 안 풉니다** — 이름이 같아서 **md5 로 먼저 가릅니다.**"
  if ! place_migs; then
    stop "볼륨이 기대와 다릅니다 — **DB 도 앱도 안 건드렸습니다.** compose 사본: $BK"
  fi

  say ""
  say "── 6-ㄹ. 🔴 **도구 태그를 간다** (🔴 **이 판에서 --migrate 가 하는 유일한 바꿈**)"
  say "🔵 **공용 묶음(vendor/dss-core)은 이번에 안 움직였습니다** — 그래도 도구는 갑니다."
  say "🔴 **도구를 갑니다** — 걸리는 것은 하나입니다:"
  say "   ㄴ) **src 11 + scripts 2 장이 바뀌었다** — 그 안에 도구가 **그대로 읽는**"
  say "      mutation(domestic-orders.ts)과 새 도메인 파일이 있다."
  say "   🔵 **ㄱ(npm 명령)은 안 걸립니다** — 39 → 39 입니다."
  say "   🔵 **ㄹ(공용 묶음)도 안 걸립니다** — 핀이 그대로입니다(85번과 뒤집혔습니다)."
  say "   🔵 **새 .sql 은 없습니다** — 볼륨이 ${AS_VOL_SQL_WANT}장 그대로입니다."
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
    ok "볼륨이 **${AS_VOL_SQL_WANT}장**이고 목록도 ${AS_VOL_SQL_WANT}개다 (🔵 이번 판은 올릴 장이 없다)"
  else
    bad "볼륨이 .sql ${vs:-?} · idx ${vj:-?} 다 — ${AS_VOL_SQL_WANT} 을 기대했다. **돌리지 않습니다**"
    say "      🔴 **이번 판은 묶음을 안 풉니다** — 수가 달라졌다면 **이 배포 바깥의 일**입니다."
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
    ok "**올릴 장 ${AS_VOL_NEW_WANT}장을 다 봤다** (🔵 0장이라 고리가 0바퀴 돈 것이 맞다)"
  else
    bad "올릴 장이 ${NS}/${AS_VOL_NEW_WANT} 다 — **돌리지 않습니다**"
    say "      🔴 수는 맞는데 이 줄이 ✗ 면 **엉뚱한 장이 담긴 것**입니다."
    stop "DB 는 한 글자도 안 바꿨습니다."
  fi
  # 🔴🔴 **db:preflight 를 부른다** — A/S 에만 있는 명령이다(83번은 안 불렀다).
  #    🔵 하는 일: 밀린 .sql 을 읽어 **지우는 문장**이 있는지 본다
  #       (scripts/check-pending-migrations.ts → src/lib/db/migration-safety.ts).
  #    🔴 종료 코드 [실측 2026-12-10 · 그 파일의 264·277줄 · 84번이 잰 값]:
  #       **0** = 사라질 자료 없음 · **1** = 사라질 자료 있음 · **2** = DB 에 못 붙음.
  #    🔴🔴 **그래서 이 판은 0 이 나온다 — 그런데 그것이 「안전하다」는 뜻이 아니다.**
  #       그 잣대가 보는 것은 DROP_TABLE · TRUNCATE · DELETE · DROP_COLUMN ·
  #       DROP_SCHEMA 다섯뿐이고 🔴 **UPDATE 는 그 목록에 없다**(migration-safety.ts:28~32).
  #       🔵 **이 판에서는 그 0 이 진짜 안전 신호다** — 0137 은 UPDATE 도 0 이고
  #          지우는 문장도 0 이다. 🔴 84번에서는 그렇지 않았다(UPDATE 둘).
  #       🔵 **`ON DELETE restrict` 도 그 잣대에 안 걸린다** — 그 목록의 DELETE 는
  #          「DELETE FROM」 꼴을 본다[실측 2026-12-14 · 86-build.sh 4-ㄱ 의 일곱째 표본].
  #    🔵 그래서 여기서는 ✗ 를 내지 않고 **찍기만** 한다. **막는 것은 위의 볼륨·DB 수
  #       관문**이고, 이 줄이 하는 일은 **그 명령이 이 이미지에 실제로 있는지**를
  #       보이는 것이다(엉뚱한 집의 도구면 Missing script 가 뜬다).
  say ""
  say "── 6-ㅁ-2. 🔴 **db:preflight** — A/S 에만 있는 명령이다 (83번은 안 불렀다)"
  say "🔴🔴 **이 명령은 「지우는 문장」만 봅니다 — UPDATE 는 그 목록에 없습니다.**"
  say "   🔵 **이 판에서는 밀린 것이 0건이라 0 이 나오는 것이 맞습니다.**"
  say "      🔴 **1 이 나오면 볼륨에 우리가 모르는 .sql 이 있다는 뜻**입니다 — 멈추세요."
  say "   🔵 **ON DELETE restrict 도 그 잣대에 안 걸립니다**(「DELETE FROM」 꼴만 봅니다)."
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
    say "      🔴 **1 이면 「사라질 자료가 있다」는 뜻입니다** — 🔵 이 판은 **밀린 것이**"
    say "         **0건**이므로 **1 이 나오면 엉뚱한 .sql 이 볼륨에 있는 것**입니다."
    say "         🔴🔴 **그때는 멈추고 사람이 보세요.**"
    say "      🔵 **2 는 DB 에 못 붙은 것**입니다 — 위의 DB 수 세기가 ✓ 였다면 그 상자가"
    say "         아니라 **도구가 보는 DATABASE_URL** 쪽을 보세요."
  fi

  say ""
  say "── 6-ㅂ. 🔵 **db:migrate 를 돌린다 — 🔵 올라갈 장이 0건이다**"
  say "🔴 **「0건이니 안 돌린다」가 아닙니다** — 돌려서 **0건임을 값으로 보이는 것**이"
  say "   이 자리의 일입니다(82번도 그렇게 했습니다)."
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
        say "      🔵 **이번 판은 묶음을 안 풉니다** — 수가 달라졌다면 **이 배포 바깥의 일**입니다."
        say "      🔵 6-ㄷ 를 다시 보세요. compose 사본: $BK"
        stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
      fi
      if [ "${v:-x}" = "$AFT" ]; then
        ok "$NAME — DB ${v}건 == 볼륨 ${n}장 (🔵 **올릴 것이 0건이다** — 돌려도 아무것도 안 바뀐다)"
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
      say "         (**A/S 도구는 vendor/ 를 담습니다** — 86-build.sh 의 COPYRULES 가 값으로 가립니다)."
      say "      🔴 **No such file or directory 로 drizzle 을 못 찾으면 볼륨이 안 붙은 것**입니다 —"
      say "         A/S 도구 이미지 안에는 .sql 이 ${AS_IMG_SQL_WANT}장이라, 볼륨이 빠지면 읽을 것이 없습니다."
      say "      🔴 **db:migrate 는 오류를 삼키고 exit 1 만 남기는 성질이 있습니다** —"
      say "         위 글에 까닭이 안 보일 수 있습니다. 아래 수 세기로 어디까지 갔는지 봅니다."
      say "      🔵 **이번 판은 밀린 것이 0건**이라 애초에 올릴 것이 없습니다 — 그런데도"
      say "         실패했다면 **import 나 볼륨 붙이기** 쪽입니다."
      say "      🔵 덤프: $BKDB · compose 사본: $BK"
      stop "앱은 한 줄도 안 건드렸습니다."
    fi
    # 🔴🔴 **수를 다시 센다** — 「종료 코드 0」만으로 끝내지 않는다.
    #    🔵 이 판은 전 = 후 라 「늘었는가」가 아니라 **「그대로인가」**를 본다.
    v=$(mig_count "$BOX" "$DB")
    if [ "${v:-x}" = "$AFT" ]; then ok "$NAME 가 **${AFT} 그대로다** (🔵 올릴 것이 0건이었다)"; MIG_RAN=$((MIG_RAN+1))
    else
      bad "$NAME 가 ${v:-?} 다 — $AFT 를 기대했다. 🔴🔴 **수가 달라졌습니다**"
      say "      🔴 **이 판은 DB 를 한 글자도 안 바꾸는 것이 전제**입니다 — 수가 달라졌다면"
      say "         **볼륨에 우리가 모르는 .sql 이 있었다**는 뜻입니다."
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
  say "── 6-ㅅ. 🔵🔵 **값으로 확인한다** — 표 ${TBL_NAME} 가 **아직 있는가**(뒷걸음)"
  say "🔴🔴 **85번과 뜻이 뒤집혔습니다** — 거기서는 「생겼는가」였습니다."
  say "   🔵 이 판은 **db:migrate 가 0건**이라, 여기서 보는 것은 **그 명령이 엉뚱한 것을**"
  say "      **지우지 않았는가**입니다."
  say "🔵 **같은 줄에서 반대쪽도 셉니다** — ${TBL_BEFORE} 는 늘 1 · 칸 수는 **늘 $TBL_COLS_WANT** ·"
  say "   unique 인덱스가 서 있는가 · **그 표가 ${TBL_ROWS_AFTER}~${TBL_ROWS_MAX}줄인가.**"
  say "🔵 **84번에 있던 UPDATE ①·② 확인 두 블록은 이 판에도 없습니다** — 올릴 .sql 이"
  say "   0장입니다. 🔴 자료를 덮어쓰는 판이 다시 오면 84-deploy.sh 에서"
  say "   그 둘을 **8절과 한 벌로** 되살리세요(머리말 ⑤)."
  ph=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_HAS_SQL")
  pb=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_BEFORE_SQL")
  pc=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_COUNT_SQL")
  po2=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_INDEX_SQL")
  ps=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_ROWS_SQL")
  printf '      [%s] 가 있나 %s (기대 1) · [%s] 가 있나 %s (기대 1)\n' \
    "$TBL_NAME" "${ph:-?}" "$TBL_BEFORE" "${pb:-?}"
  printf '      표 %s 의 칸 수 %s (기대 %s) · unique 인덱스 %s (기대 1) · 그 표의 줄 수 %s (기본 %s · 최대 %s)\n' \
    "$TBL_NAME" "${pc:-?}" "$TBL_COLS_WANT" "${po2:-?}" "${ps:-?}" "$TBL_ROWS_AFTER" "$TBL_ROWS_MAX"
  if [ "${ph:-x}" = "1" ] && [ "${pb:-x}" = "1" ] && [ "${pc:-x}" = "$TBL_COLS_WANT" ]; then
    ok "**표 ${TBL_NAME} 가 그대로 있다** (칸 ${TBL_COLS_WANT}개 — 여든한째가 만든 그대로다)"
  else
    bad "[$TBL_NAME] ${ph:-?} · [$TBL_BEFORE] ${pb:-?} · 칸 수 ${pc:-?} 다 — 1 · 1 · $TBL_COLS_WANT 을 기대했다"
    say "      🔴🔴 **db:migrate 가 엉뚱한 것을 지웠거나 되감긴 것**입니다. 멈추고 알릴 것."
    doubt
  fi
  if [ "${po2:-x}" = "1" ]; then
    ok "unique 인덱스(customer_portal_form_settings_form_id_unique)가 **서 있다** (양식 하나에 줄 하나)"
  else
    bad "unique 인덱스가 ${po2:-?} 다 — 1 을 기대했다. 🔴 **울타리가 사라졌습니다**"
    doubt
  fi
  # 🔵🔵 **줄 수는 찍기만 한다** — 이 판은 그 표에 한 줄도 안 넣는다.
  #    🔴 **85번과 다른 자리다** — 거기서는 「--migrate 직후라 0줄이어야」 했다.
  #       🔵 이 판에서는 **어제 올라간 기능이라 사람이 이미 껐을 수 있다**(최대 3).
  printf '      그 표의 줄 수 %s (기본 %s · 최대 %s — 이 배포는 한 줄도 안 넣는다)\n' "${ps:-?}" "$TBL_ROWS_AFTER" "$TBL_ROWS_MAX"
  if [ "${ps:-x}" = "$TBL_ROWS_AFTER" ]; then
    ok "표가 **${TBL_ROWS_AFTER}줄이다** (🔵 「행이 없으면 켬」이라 세 양식 모두 켜진 상태다)"
  elif isnum "${ps:-}" && [ "${ps:-0}" -le "$TBL_ROWS_MAX" ] 2>/dev/null; then
    ok "표가 ${ps}줄이다 (🔵 **사람이 화면에서 껐다는 뜻** — 최대 ${TBL_ROWS_MAX} 안이라 정상)"
  else
    bad "표가 ${ps:-?}줄이다 — ${TBL_ROWS_MAX} 이하를 기대했다. 🔴 **등록부에 없는 양식 id 가 들었다**"
    doubt
  fi
  # 🔴 **잣대가 살아 있는가** — 없는 표를 물어 0 이 나오는지 본다.
  n=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_PROBE_SQL")
  printf '      없는 표를 물었을 때: %s (기대 0)\n' "${n:-?}"
  [ "${n:-x}" = "0" ] && ok "표를 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 표를 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

  say ""
  say "── 6-ㅇ. 🔵🔵 **여든한째가 만든 칸 둘이 아직 있는가** · 여든째의 칸 둘도 그대로인가"
  say "🔴🔴 **85번과 뜻이 뒤집혔습니다** — 거기서는 「이번 판이 만드는 칸이 생겼는가」였습니다."
  say "   🔵 이 판은 **db:migrate 가 0건**이라, 여기서 보는 것은 **뒷걸음**입니다."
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
    bad "칸이 ${PNC_HAVE}/${NEWCOLS_WANT} 개(꼴까지 맞는 것 ${PNC_SHAPE})다 — 🔴 **여든한째의 적용이 되감겼습니다.** 멈추고 알릴 것"
    doubt
  else
    ok "여든한째의 칸 둘이 **적어 둔 꼴 그대로 있다** (${AS_VOL_LAST} 이 적은 그대로다)"
  fi
  # 🔴 **반대쪽도 같은 자리에서** — 여든째가 만든 칸 둘은 늘 있어야 한다.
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
  printf '\n%s\n' "✅ **A/S DB 는 ${AS_DB_MIGS_WANT} 그대로이고**(.sql 0건) 표 $TBL_NAME 와 칸 ${TBL_COLS_WANT}개도 그대로입니다."
  printf '%s\n' "   🔵 **나머지 여섯 집의 DB 도 한 글자도 안 바뀌었습니다.**"
  printf '%s\n' "   🔵 **볼륨($MIGDIR)이 ${AS_VOL_SQL_WANT}장 그대로**입니다 — 안 건드렸습니다."
  printf '%s\n' "   🔴 **이 단계가 실제로 한 일은 하나입니다 — 도구 ${TOOLS_WANT}개가 새 판을 가리킵니다.**"
  printf '%s\n' "      앱은 아직 옛 판입니다 — 직원이 보는 화면은 그대로입니다"
  printf '%s\n' "      (profiles: [tools] 라 도구는 평소에 안 뜹니다)."
  printf '%s\n' "   🔵🔵 **이 중간 상태가 85번보다도 덜 어중간합니다** — **DB 에 자국이 하나도**"
  printf '%s\n' "      **없습니다.** 85번은 표가 하나 늘어 있었고, 84번은 **기본 작업비가 이미**"
  printf '%s\n' "      **달라져** 있어 오래 머물면 안 됐습니다."
  printf '%s\n' "   🔵 **그래도 바로 --go 로 가세요** — 중간 상태를 길게 두면 다음 사람이 헷갈립니다."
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
    && ok "안 건드리는 ${KEEP_BOXES_WANT}곳이 **이미지도 켜진 때도 그대로다** (휴가 · 재고 · 게시판 · 개선요청 · 계측기 · 승인함 · 포털 · PO · RF이슈관리)" \
    || bad "본 것 ${seen} · 같은 것 ${same} 다 — ${KEEP_BOXES_WANT} 을 기대했다"
  # 🔴 **85번에는 이 줄의 목록 첫 자리가 「A/S」 였다** — 그 집은 **올라가는 집**이라
  #    이 목록에 있으면 안 된다(KEEP_BOXES 에는 dss-leave 가 맞다). 이 판에서 고쳤다.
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
  say "   🔵🔵 **이 판은 되돌리기가 깨끗합니다** — **DB 자국이 하나도 없습니다**(.sql 0건)."
  say "      🔵 85번은 표 ${TBL_NAME} 가 남았고, 84번은 **자료가 덮여** 안 돌아갔습니다."
  say "   🔴 **다만 되돌리면 「조인 고침」도 함께 되돌아갑니다** — 다른 줄을 세던 질의 둘이"
  say "      다시 0 을 세고, 분할 발주 건에서 **수리 건의 실제 출하일을 말없이 덮는**"
  say "      그 결함이 돌아옵니다. 🔵 되돌릴 까닭이 그보다 큰지 보세요(--count 의 ⑦)."

  # 🔵🔵 관문 ① — **DB 가 올라갔는가**(DBPHASE = DONE)
  #    🔵 **이 판은 전 = 후 라 늘 DONE 이다** — 82번처럼 이 관문이 늘 통과한다.
  #    🔴 **그래도 안 뺐다** — 1건이 생기는 날 이 관문이 **실제로 막는 자리**가 된다.
  if [ "$DBPHASE" != "DONE" ]; then
    bad "DB 단계가 $DBPHASE 다 — DONE 이어야 한다 (dss_as 가 $AS_DB_MIGS_WANT 여야 한다)"
    say "      🔴 **먼저 --migrate 를 돌리세요.** 🔵 이 판은 전 = 후 라 여기로 떨어지면"
    say "         **두 값이 서로 다르게 적혀 있다**는 뜻입니다 — 2-ㄱ 부터 보세요."
    stop "**아무것도 안 바꿨습니다.** 먼저 --migrate 를 돌리세요."
  fi
  ok "A/S DB 가 $AS_DB_MIGS_WANT 다 (🔵 전 = 후 라 늘 그렇다)"
  # 🔵 관문 ①-2 — **표가 실제로 있는가.** 수만 믿지 않는다.
  GEH=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_HAS_SQL")
  GEB=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_BEFORE_SQL")
  GEC=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_COUNT_SQL")
  GES=$(pgn "$TBL_BOX" "$TBL_DB" "$TBL_ROWS_SQL")
  printf '  [%s] 가 있나 %s (기대 1) · [%s] 가 있나 %s (기대 1) · 칸 수 %s (기대 %s) · 그 표의 줄 수 %s (적용 직후 %s)\n' \
    "$TBL_NAME" "${GEH:-?}" "$TBL_BEFORE" "${GEB:-?}" "${GEC:-?}" "$TBL_COLS_WANT" "${GES:-?}" "$TBL_ROWS_AFTER"
  if [ "${GEH:-x}" != "1" ] || [ "${GEB:-x}" != "1" ] || [ "${GEC:-x}" != "$TBL_COLS_WANT" ]; then
    bad "표가 기대와 다르다 — [$TBL_NAME] ${GEH:-?} · [$TBL_BEFORE] ${GEB:-?} · 칸 수 ${GEC:-?}"
    say "      🔴 **수가 늘었다고 표가 생긴 것이 아닙니다.** 멈추고 사람이 보세요."
    stop "**아무것도 안 바꿨습니다.**"
  fi
  ok "표 ${TBL_NAME} 가 실제로 있다 (새 앱이 읽을 표를 DB 가 안다)"
  if isnum "${GES:-}" && [ "${GES:-0}" -le "$TBL_ROWS_MAX" ] 2>/dev/null; then
    ok "그 표가 ${GES}줄이다 (🔵 ${TBL_ROWS_MAX}줄 이하 — 「행이 없으면 켬」이라 0줄도 맞다)"
  else
    hm "그 표가 ${GES:-?}줄입니다 — ${TBL_ROWS_MAX}줄 이하를 기대했습니다"
    say "      🔵 **양식이 늘었으면 정상**입니다 — ✗ 는 안 냅니다."
    say "      🔴 **등록부에 없는 양식 id 가 들었을 수 있습니다** — 그때는 멈추고 사람이 보세요."
  fi
  # 🔴 관문 ①-3 — **이번 판의 칸 둘이 실제로 있는가.**
  #    🔴 **그 칸이 없으면 새 앱의 「고객 안내 현황」 화면이 42703 으로 터진다.**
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
    bad "칸이 ${GNC}/${NEWCOLS_WANT} 개다 — 🔴 **여든한째의 적용이 되감겼습니다**"
    say "      🔴 **수가 맞는다고 칸이 있는 것이 아닙니다.** 멈추고 사람이 보세요."
    stop "**아무것도 안 바꿨습니다.**"
  fi
  ok "여든한째의 칸 둘이 **아직 다 있다** (새 앱이 읽을 칸을 DB 가 안다)"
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
    say "      🔴 --migrate 가 **덤프를 뜨고** · 🔵 **묶음은 안 풀고** · **도구 태그를 갈고**"
    say "         · **db:migrate 를 0건으로 돌립니다.**"
    say "      🔴🔴 **이 판에서 --migrate 가 하는 유일한 바꿈이 「도구 태그」입니다** —"
    say "         그래서 「DB 가 안 바뀌니 건너뛰자」가 **틀립니다.**"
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
      say "      🔴 **DB 는 안 되돌아갑니다** — 표 ${TBL_NAME} 가 남습니다."
      say "         🔵 옛 앱은 **그 표를 아예 안 읽어** 깨지지 않습니다."
      say "         🔵 **자료는 한 줄도 안 덮였습니다** — 되돌리면 보이는 것도 값도 전과 똑같습니다."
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
  printf '%s\n' "🔴 **배포 뒤에 눈으로 볼 곳 — A/S 관리 한 집** (갈래 둘)"
  printf '%s\n' "══════════════════════════════════════════════════════════════"
  printf '%s\n' "  🔵 **다른 아홉 사이트는 한 글자도 안 달라집니다** — 이번 판은 A/S 관리만"
  printf '%s\n' "     올립니다. 🔴 **거기서 뭔가 달라졌으면 이 배포가 옆으로 샌 것**입니다."
  printf '%s\n' "  🔴🔴 **이번 판은 눈으로 볼 것이 적습니다** — 화면 글자가 **안내 문장 셋**만"
  printf '%s\n' "     늘었고, 둘째 갈래는 **보이는 것이 하나도 안 바뀝니다.**"
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄱ) 내자 정리 [납기일 확정] → 수리 건 사내 목표 완료일**"
  printf '%s\n' "  ① **내자 정리**를 열고 수리 건이 붙은 줄에서 회차 하나를 **[납기일 확정]** 하세요."
  printf '%s\n' "     그다음 **그 수리 건 상세**를 열어 **[사내 목표 완료일]**이 **확정한 날짜**로"
  printf '%s\n' "     바뀌었는지 보세요."
  printf '%s\n' "     🔴🔴 **이미 다른 날짜가 적혀 있던 건에서도 바뀌어야** 합니다 — **덮어쓰기가**"
  printf '%s\n' "        **이 기능의 전제**입니다(--count 의 ③ 이 그 근거 수입니다)."
  printf '%s\n' "        🔵 「빈 칸에만」으로 돌아가 있으면 **운영의 거의 모든 건에서 아무 일도**"
  printf '%s\n' "           **안 일어납니다** — 그때는 멈추고 알리세요."
  printf '%s\n' "  ② 🔴 **[확정 해제]를 눌러 보세요** — 사내 목표 완료일은 **그대로 남아야** 합니다."
  printf '%s\n' "     🔵 「확정은 풀렸는데 날짜는 남은」 건이 생기는 것이 **정한 것**입니다."
  printf '%s\n' "  ③ 🔴 **확정된 회차가 여럿인 건**에서 확정해 보세요 — 「**납기일은 확정했습니다.**"
  printf '%s\n' "     **다만 …**」으로 시작하는 **읽어야 닫히는 알림**이 떠야 합니다."
  printf '%s\n' "     🔵 0.5초 뒤 사라지는 저장 팝업이 **아닙니다** — 사라지면 아무도 못 읽습니다."
  printf '%s\n' "     🔵 그런 건이 몇인지는 --count 의 ④ 가 셉니다(0 이면 이 ③ 을 못 봅니다)."
  printf '%s\n' "  ④ 🔵 **확정 날짜가 인수일보다 이른 줄**에서도 같은 꼴의 알림이 떠야 합니다"
  printf '%s\n' "     (--count 의 ⑤). 🔵 **0 이면 볼 수 없습니다** — 그것도 정상입니다."
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄴ) 다른 줄을 세던 질의 둘 — 조인으로 고침** (🔴🔴 **보이는 것이 안 바뀝니다**)"
  printf '%s\n' "  ⑤ 🔴🔴 **이 갈래는 화면에서 「고쳐졌다」를 볼 수 없습니다** — 글자가 한 자도"
  printf '%s\n' "     안 바뀝니다. **담겼는지는 --preload 의 도구 표식 둘**이 이미 쟀습니다."
  printf '%s\n' "  ⑥ 🔵 **그래도 한 번 눌러 보세요** — **분할 발주 건**(한 수리 건에 내자 줄이"
  printf '%s\n' "     둘 이상 · --count 의 ⑥)에서 **납품일을 적어** 저장해 보세요."
  printf '%s\n' "     🔴 **다른 줄에도 납품 기록이 있는 건**이면(--count 의 ⑦) 「어느 날짜인지"
  printf '%s\n' "        사람만 안다」는 뜻의 알림이 떠야 하고, **수리 건의 출하일이 안 덮여야**"
  printf '%s\n' "        합니다. 🔴 조용히 덮이면 **고침이 안 담긴 것**입니다 — 멈추고 알리세요."
  printf '%s\n' "     🔵 **그런 건이 0 이면 이 ⑥ 을 못 봅니다** — 그때는 ⑤ 로 끝냅니다."
  printf '%s\n' "  ⑦ 🔵 **납기요청일을 다 지우는 저장**도 한 번 해 보세요(다른 줄에 날짜가 남은 건)."
  printf '%s\n' "     🔴 전에는 그 자리가 **아무 말 없이** 끝났습니다 — 이제는 모호하다고 말해야 합니다."
  printf '%s\n' ""
  printf '%s\n' "  🔵 ⑧ **지난 판들이 그대로 있는지도 보세요**(뒷걸음 눈 확인) —"
  printf '%s\n' "     ㄱ) 🔴 **메뉴바와 종이 보이는지.** 안 보이면 **먼저 다시 로그인해 보세요** —"
  printf '%s\n' "        서버를 껐다 켜면 쿠키가 안 맞습니다."
  printf '%s\n' "        🔵 공용 묶음(vendor/dss-ui · vendor/dss-core)은 **이번에 안 움직였습니다.**"
  printf '%s\n' "     ㄴ) 🔴🔴 **여든한째의 것이 그대로인지** — **견적서 목록 검색칸 끝에**"
  printf '%s\n' "        **「· 인수번호」**가 보이고, **고객 안내 현황의 켬/끔 상자**가 있는지."
  printf '%s\n' "        🔴 검색칸 끝이 「품명」이면 **vendor/dss-core 가 되감긴 것**입니다 —"
  printf '%s\n' "           오류 없이 화면만 옛날입니다. **멈추고 알리세요.**"
  printf '%s\n' "     ㄷ) 🔴 **여든째의 것이 그대로인지** — 설정의 **인수 검사 · 출하 검사**가 따로"
  printf '%s\n' "        보이고, 수리 건 파일관리의 **[연락서에 저장]**이 그대로 있는지."
  printf '%s\n' "     ㄹ) **알림을 눌렀을 때 그 화면으로 가는지**(일흔여덟째가 올린 것)."
  printf '%s\n' "     ㅁ) **수리건 목록 · 내자 납기요청일 줄**이 평소대로 뜨는지."
  printf '%s\n' ""
  printf '%s\n' "🔴 **다음에 할 일 둘**"
  printf '%s\n' "  ㄱ) 🔵 **README 의 기준 SHA 표를 33ec55ab 로 올리세요** — 다음 판이 그것을 봅니다."
  printf '%s\n' "     🔵 그리고 **구운 tar 둘의 바이트**도 적어 두세요(다음 판의 크기 견주기가 씁니다)."
  printf '%s\n' "     🔵 **묶음 값은 적을 것이 없습니다** — 이번 판은 묶음을 안 보냈습니다."
  printf '%s\n' "        🔴 다음 판의 OLD_MIGTAR_SIZE·OLD_MIGTAR_MD5 는 **여든한째의 값 그대로**입니다"
  printf '%s\n' "           (${OLD_MIGTAR_SIZE} · ${OLD_MIGTAR_MD5})."
  printf '%s\n' "  ㄴ) 🔴 **PO 가 모르는 것이 열**이 됐습니다(머리말 ⑩). PO 를 다시 여는 날 한 묶음으로"
  printf '%s\n' "     이식하세요 — 🔴 **이번 것은 스키마가 아니라 「같은 표를 고치는 코드」**입니다."
  printf '%s\n' ""
  printf '%s\n' "🔴 **되돌리기**: bash $0 --rollback  (앱 **하나**를 옛 태그로 되돌립니다)"
  printf '%s\n' "   🔵 도구 **하나**는 새 판 그대로 둡니다."
  printf '%s\n' "   🔵🔵 **이번 판은 되돌리기가 깨끗합니다** — **DB 자국이 하나도 없습니다**(.sql 0건)."
  printf '%s\n' "      🔵 78~82번도 다섯 판 연속 0건이라 「앱만 되돌리면 끝」이었습니다."
  printf '%s\n' "      🔵 85번은 표가 남았고, 84번은 **자료가 덮여** 안 돌아갔습니다."
  printf '%s\n' "   🔴 **다만 되돌리면 「조인 고침」도 함께 되돌아갑니다** — 다른 줄을 세던 질의 둘이"
  printf '%s\n' "      다시 0 을 세고, 분할 발주 건에서 **수리 건의 실제 출하일을 말없이 덮는**"
  printf '%s\n' "      그 결함이 돌아옵니다. 🔵 되돌릴 까닭이 그보다 큰지 보세요(--count 의 ⑦)."
  printf '%s\n' "   🔵 **나머지 아홉 집은 되돌리기에도 안 들어갑니다**(이번에 안 건드렸습니다)."
  printf '%s\n' "   🔵 덤프: $BKDB · compose 사본: $BK"
  printf '%s\n' "  다음: bash $0 --count  ← 올린 뒤 수를 재어 앞의 수와 맞대세요"
  printf '%s\n' "        🔵🔵 **①~⑧ 이 전부 전후로 같아야 합니다** — 이 배포는 DB 를 한 글자도"
  printf '%s\n' "           안 바꿉니다. 🔴 **하나라도 달라졌으면 이 배포와 무관한 다른 일**입니다."
  printf '%s\n' "        🔵 달라지는 것은 **사람이 [납기일 확정]을 누른 뒤**입니다."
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
  say "🔵 **도구는 새 판 그대로 둡니다**(39·41~85번과 같은 판단) — profiles: [tools]"
  say "   라 평소에 뜨지 않고, 옛 앱이 도구를 부르는 일도 없습니다."
  say "🔵🔵 **이번 판은 되돌리기가 깨끗합니다 — DB 가 한 글자도 안 바뀌었습니다**(.sql 0건)."
  say "   🔵 78~82번도 **다섯 판 연속** 0건이라 「앱만 되돌리면 그 전 상태」였습니다."
  say "   🔵 85번은 표 ${TBL_NAME} 가 남았고, 84번은 **자료가 덮여** 안 돌아갔습니다."
  say "   🔵 그 표는 **여든한째가 만든 것**이라 이 판의 되돌리기와 아무 상관이 없습니다."
  say "🔴 **되돌리면 이 판의 갈래 둘이 통째로 사라집니다** — 전부 코드에 있습니다:"
  say "   ㄱ) [납기일 확정] → 수리 건 사내 목표 완료일 묶기(알림 셋 포함)"
  say "   ㄴ) 🔴🔴 **다른 줄을 세던 질의 둘의 조인 고침**"
  say "🔴🔴 **ㄴ 이 되돌아가는 것이 더 무겁습니다** — 그 고침은 **결함을 고친 것**이지"
  say "   기능을 더한 것이 아닙니다. 되돌리면 **분할 발주 건에서 수리 건의 실제"
  say "   출하일이 말없이 덮이는** 그 자리로 돌아갑니다."
  say "   🔵 **그런 건이 몇인지는 --count 의 ⑦** 이 셉니다 — **0 이면 지금 당장은**"
  say "      **아무도 안 밟습니다.** 🔴 **0 이 아니면 되돌릴 까닭이 그보다 큰지 보세요.**"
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
  say "지금 dss_as 는 ${RBWANT} 입니다 (🔵 **이 판은 전 = 후 ${AS_DB_MIGS_WANT} 라 값이 안 갈립니다**)"
  if [ "${RBWANT}" = "$AS_DB_MIGS_WANT" ]; then
    say "   🔵 **${AS_DB_MIGS_WANT} 입니다 — 이 배포는 그 수를 한 번도 안 건드립니다.**"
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
  printf '%s\n' "      deploy86-go-… 뒤에 deploy86-rollback-… 이 있으면 **되돌린 것**입니다."
  printf '%s\n' "      🔴🔴 **이 판은 DB 가 안 바뀌어 그 단서가 더 중요합니다** — 85번까지는"
  printf '%s\n' "         마이그레이션 수로도 어느 정도 가릴 수 있었습니다."
  printf '%s\n' "   🔵🔵 **DB 는 처음부터 안 바뀌었습니다** — dss_as 는 ${AS_DB_MIGS_WANT} 그대로입니다."
  printf '%s\n' "      🔵 표 ${TBL_NAME} 는 **여든한째가 만든 것**이라 그대로 있는 것이 맞습니다."
  printf '%s\n' "      🔵 덤프는 그래도 떠 두었습니다: $BKDB"
  printf '%s\n' "         🔴 **덤프로 되돌리는 것은 DB 를 통째로 덮는 일입니다** — 그 사이에 쌓인"
  printf '%s\n' "            수리건·견적서가 **함께 사라집니다.** 🔵 이 판에서는 쓸 까닭이 없습니다."
  printf '%s\n' "   🔴 **도구 태그는 안 되돌아갑니다** — 새 판이 맞습니다(옛 앱은 도구를 안 부릅니다)."
  printf '%s\n' "   🔵 **볼륨($MIGDIR)도 안 되돌립니다** — ${AS_VOL_SQL_WANT}장 그대로가 맞습니다"
  printf '%s\n' "      (이 판은 그것을 한 번도 안 건드렸습니다)."
  printf '%s\n' "   🔴🔴 **되돌린 뒤 --count 의 ⑦ 을 다시 보세요** — 「조인 고침」이 함께"
  printf '%s\n' "      되돌아갔으므로, 그 수가 0 이 아니면 **그만큼의 건이 다시 위험**합니다."
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi
