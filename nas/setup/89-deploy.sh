#!/bin/bash
# dss-deploy/nas/setup/89-deploy.sh — 여든다섯째 배포 (2026-12-17 · RF 이슈관리 한 집)
#
# 🔴 **NAS 에서 돈다.** DSM 터미널에서 sudo -i 뒤에 부른다.
#     bash /volume1/dss/setup/89-deploy.sh                 ← --check (기본 · 아무것도 안 바꾼다)
#     bash /volume1/dss/setup/89-deploy.sh --count
#     bash /volume1/dss/setup/89-deploy.sh --preload
#     bash /volume1/dss/setup/89-deploy.sh --migrate       🔵 **DB 는 안 바뀐다**(0건) · 도구 셋을 간다
#     bash /volume1/dss/setup/89-deploy.sh --env-keys      🔴 **설정 셋을 심는다**
#     bash /volume1/dss/setup/89-deploy.sh --portal-name   🔴 **포털 DB 한 줄을 고친다**
#     bash /volume1/dss/setup/89-deploy.sh --go            ⏱ 앱 **하나**
#     bash /volume1/dss/setup/89-deploy.sh --rollback
#
#   🔴 **DSM 터미널은 긴 명령을 잘라 먹는다.** 그래서 NAS 것은 **스크립트 파일로
#      올리고 md5 를 맞댄다** — 이 파일은 돌 때 **제 md5 를 스스로 찍는다.**
#      개발 PC 의 「Get-FileHash -Algorithm MD5 89-deploy.sh」 값과 **눈으로 맞대고**
#      나서 모드를 쓰기 시작하라. 다르면 **올리다 잘린 것**이다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **맨 먼저 — 어느 판을 왜 베꼈는가**
# ══════════════════════════════════════════════════════════════════════
#   이 파일은 **75-deploy.sh(일흔한째 · 2026-11-27)를 복사해 값을 고친 것**이고,
#   **RF 이슈관리를 다루는 자리는 40-deploy.sh(서른일곱째)에서**,
#   **설정을 심는 자리는 30-deploy.sh(2026-10-19)에서** 되살린 것이다
#   (2026-11-19 결정 — 「배포본은 복사하고 값만 고친다. 검사는 하나도 안 뺀다.
#   diff 가 곧 검수다」).
#   🔴 **검수하는 길은 셋이다**: diff 75-deploy.sh 89-deploy.sh (값이 맞게 바뀌었나) ·
#      diff 40-deploy.sh 89-deploy.sh (RF이슈를 제대로 되살렸나) ·
#      30-deploy.sh 의 append_env_keys 절 (설정 심기를 제대로 가져왔나).
#
#   ── 🔴 75번과 **다른 것 일곱** ───────────────────────────────────────
#        | 75번(일흔한째)        | 76번(이번)
#     집  | 하나(A/S)             | 🔴🔴 **넷**(RF이슈 · 휴가/외근 · 개선요청 · 포털)
#     앱  | 1                     | **4**
#     도구 | 1                     | **3**(RF이슈는 도구가 없다)
#     tar  | 2                     | **7**
#     마이그| 0건                   | 🔵 **0건** — **같다**
#     양식 | 넷                    | 🔵 **없다** · 🔴 그 대신 **설정 셋**과 **포털 DB 한 줄**
#     모드 | 여덟                  | **여덟**(--templates-* 둘이 빠지고 --env-keys · --portal-name 이 들어왔다)
#
#   ── 🔴🔴 **40-deploy.sh 에서 되살린 것 다섯** ───────────────────────
#   ① **app-rf-trouble / dss-rf-trouble / 13900** 줄 (SITES)
#   ② **공유폴더 둘**(/mnt/nas7 · /mnt/nas1)이 컨테이너 안에서 보이는가
#      🔴 compose 를 건드리는 모든 배포가 공통으로 지키는 검사다(33·35·39·40번).
#   ③ **컨테이너 안 /api/health 가 ok 인가**(wget 으로 제 안 127.0.0.1:7331)
#   ④ **리버스 프록시 경유 접속**(https://issues.dss21.co.kr/)이 되는가
#   ⑤ **쿠키 함수가 이미지 안에 있는가**(cookieAttrs) — 🔵 이 판에서는 **뒷걸음**이다
#   🔴 ②~⑤ 를 하나라도 빼면 그 집은 **아무 검사도 안 받는다** — 그 집은 DB 가 없어
#      다른 절들이 전부 비켜 간다.
#
#   ── 🔴🔴 **30-deploy.sh 에서 되살린 것 넷 — 한 벌이다** ─────────────
#   ① **env_count_of · env_val_of · env_verdict**(ADD|SAME|DIFF|DUP)
#   ② **report_env_keys** — --check 가 **보기만** 한다(ADD 도 SAME 도 ✗ 가 아니다)
#   ③ **append_env_keys** — 🔴 **값이 다르면(DIFF) · 두 줄 이상이면(DUP) 멈추고
#      안 덮어쓴다** · 덧붙인 뒤 **chown root:root + chmod 600** 으로 되돌린다 ·
#      🔴 **값을 한 글자도 안 찍는다**(길이만 적는다)
#   ④ **make_token** — 🔴 **NAS 에서 새로 만든다**(openssl rand -base64 36 · 48자).
#      🔴 **개발 PC 의 값을 옮기지 마라** — 둘이 같으면 한쪽이 새면 양쪽이 샌다.
#   🔴🔴 **하나만 가져오면 안 된다.** ③ 이 없으면 값이 다른 줄을 덮어써 **그 집이
#      조용히 못 돌고**, ④ 가 없으면 개발 PC 의 토큰이 운영에 박힌다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 파일에 「왜 없는가」를 적어 두는 절 다섯**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴🔴 **A/S(dss-as)가 「올라가는 집」에서 빠졌다.** 75번에는 그 집이
#      SITES·TOOLS·TARS·APPMARKS·TOOLMARKS·AS_KEY_FILES 에 있었고, **마이그레이션
#      볼륨 절**(2-ㄷ · place_migs · MIGTAR · 3-ㄴ)과 **양식 절**(templates_check ·
#      --templates-prep · --templates-apply)이 전부 그 집의 것이었다.
#      까닭: 2026-11-27(일흔한째)에 6.6 이 올라갔고 **이번 범위에 한 줄도 없다.**
#      🔴 **이 판도 셋을 같은 줄에서 함께 센다:**
#           · dss-as        **1** — 안 건드리는 집(75번은 0 이었다)
#           · dss-inventory **1** — 안 건드리는 집
#           · dss-auth      **0** — 🔴 **이번에 올라가는 집**(목록에 있으면 안 된다)
#      🔴 A/S 를 다시 올리는 판에서는 **75-deploy.sh 에서 통째로 되살려라**(그때
#         이 넷과 **정반대**인 자리가 둘이다: .sql 이 **볼륨**에서 돈다 ·
#         도구 이미지 안 drizzle 이 **0장**이어야 한다).
#   ② 🔵 **재고를 재는 자리는 그대로 남겼다** — MIGS_KEEP 의 inventory|28 ·
#      KEEP_TABLES 의 두 줄 · --count 의 뒷걸음 절. 🔴 **하나도 빼지 마라** —
#      그 기능이 **운영에서 돌고 있어** 뒷걸음을 봐야 한다.
#   ③ 🔵 **--templates-prep · --templates-apply 가 없다.** 그것은 **A/S 보고서 양식**
#      을 보내는 자리였다(75-deploy.sh:3304-3589 · 원본은 50-deploy.sh). 이번 범위에
#      A/S 가 없으니 보낼 양식이 없다. 🔴 A/S 양식을 다시 보내는 날 **거기서 통째로**
#      가져와라 — ⑤(백업을 md5 까지 맞대기)와 ⑥(옮긴 뒤 주인·모드 입히기)이 **한 벌**이다.
#   ④ 🔵 **묶음(as-migrations.tar.gz)을 안 보낸다.** 🔴 **incoming 에 남아 있는 것을
#      풀지도 지우지도 마라** — 그것은 일흔째가 보낸 **135장짜리**이고 **이미 적용된
#      그것**이다. 1-ㅁ 이 지문으로 **확인만** 한다.
#   ⑤ 🔴 **db:preflight 가 없다.** 그 명령은 **A/S 전용**이다 — 이 세 집의
#      package.json 에는 그 줄이 없다[실측 2026-12-02]. 🔴 **그 자리를 db:migrate 로
#      메웠다**: 도구 이미지 안 .sql 수와 DB 수가 **같을 때만** 돌려(= 틀림없이
#      0건이다) **그 명령이 import 까지 가는가**를 잰다(6-ㅁ). 🔴 수가 다르면
#      **안 돌린다** — 그때 돌리면 우리가 모르는 .sql 이 적용된다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 배포가 올리는 것 — 한 기능 + 이름 바꾸기 둘**
#    🔵 **DB 는 한 글자도 안 바뀐다**(마이그레이션 **0건** · 여섯 집 전부)
#    🔴 **다만 포털 DB 의 「한 줄」은 바뀐다** — clients.name (--portal-name)
# ══════════════════════════════════════════════════════════════════════
#   ㄱ) 🔴 **RF 이슈관리가 출장 일정을 내주는 통로를 연다**(3cfa01d).
#      GET /api/integration/trips · 자격은 **서버 둘이 나눠 가진 글자 하나**
#      (TRIPS_API_TOKEN). 🔴🔴 **그 줄에는 거래처가 반드시 들어 있다** — 토큰을 안
#      심은 서버가 통로를 열어 두면 **거래처 목록이 통째로 나간다.**
#      🟢 **열어 둔 채로는 안 열린다** — 토큰이 비면 **503 not_configured** 로 막는다
#      [실측 · tools/trips-api.js 의 checkToken]. 🔵 그 성질을 **단계 재는 데 쓴다**(아래).
#   ㄴ) 🔴 **휴가 달력이 그 통로를 부른다**(7f3b6da). 못 부르면 한 줄이 서고
#      휴가·공휴일은 그대로 그려진다(unreachable · not-configured).
#   ㄷ) 🔵 **이름 바꾸기 — 「휴가 관리」 → 「휴가/외근 관리」**(세 집).
#      🔴 **포털 DB 의 clients.name 은 코드로 안 바뀐다** — --portal-name 이 고친다.
#
#   앱 **하나** · 도구 **없음** · tar **하나** · 마이그레이션 **0건** · 🔵 묶음 없음 ·
#   🔴 **설정 셋** · 🔴 **포털 DB 한 줄** · 안 건드리는 집 **여섯** · 안 바뀌는 DB **여섯**.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴🔴 **단계를 바깥에서 재는 길 — 통로의 상태 코드 넷**
# ══════════════════════════════════════════════════════════════════════
#   🔵 **휴가 상자 안에서** 자격 없이 그 주소를 두드려 **상태 코드**만 받는다.
#      🔴 비밀값을 한 글자도 안 쓴다 — Authorization 을 **안 붙인다.**
#        404  → **옛 판이 돌고 있다**(그 주소가 아직 없다)
#        503  → **새 판인데 토큰이 안 심겼다**(not_configured)
#        401  → 🟢 **새 판 + 토큰이 심겼다**(invalid_token — 우리가 바라는 값)
#        200  → 🔴🔴 **문이 열려 있다. 멈춰라** — 자격 없이 거래처가 나간다
#   🔴 **이것이 「앱이 쓰는 그 길로」 재는 자리다** — 호스트에서 127.0.0.1:13900 으로
#      재면 **컨테이너 사이 길(dss-edge)이 살아 있는지**를 못 본다.
#   🔵 /api/health 도 같은 길로 묻는다 — 거기가 ok 면 **망과 이름풀이는 멀쩡하다.**
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **차례가 뜻을 갖는다 — 이 판에서 가장 중요한 것**
# ══════════════════════════════════════════════════════════════════════
#   --check → --preload → --check → --migrate → **--env-keys** → **--portal-name**
#          → --go → --count
#   ① 🔴 **설정이 앱보다 먼저**다. 설정 파일은 **컨테이너가 뜰 때 읽힌다** — 앱을
#      먼저 갈면 토큰 없이 뜨고, 그 뒤에 설정을 심어도 **다시 띄워야** 듣는다.
#   ② 🔴 **포털 DB 가 앱보다 먼저**다(2026-12-02 사용자 결정). 메뉴바·앱 런처의
#      이름은 **포털 DB** 에서 나온다 — 앱을 먼저 갈면 「휴가/외근 관리」 화면과
#      「DSS 휴가 관리」 런처가 어긋나 보인다. 먼저 고치면 그 창이 짧다.
#   ③ 🔴🔴 **포털 앱이 맨 마지막**이다. 포털이 내려가 있는 동안 **일곱 사이트의
#      로그인이 멈춘다**(71번이 그래서 A/S 를 먼저, 포털을 나중에 했다).
#      🔴 **그리고 RF 이슈관리에는 비상구가 없다** — 팀 공용 비밀번호 길이 2026-10-21
#      에 걷혀서 **포털이 멈추면 아무도 못 들어온다**(32-rf-trouble-deploy.sh:549).
#   ④ 🔴 **RF이슈를 휴가보다 먼저** 띄운다 — 휴가가 그 통로를 부른다. 거꾸로 하면
#      휴가가 뜨는 동안 몇 초 「unreachable」 이 뜬다(깨지지는 않는다).
#   🔵 **SITES 표의 차례가 그 뜻을 갖는다** — 고리가 표 차례대로 돈다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **모드 여덟 — 쓰는 것 / 안 쓰는 것**
# ══════════════════════════════════════════════════════════════════════
#   (기본) --check
#       쓰는 것 : **없다.** 🔴 다만 **읽기는 한다** — DB 에 select, 앱 주소에 GET,
#          이미지가 실려 있으면 run --rm 으로 잠깐 띄웠다 지운다, 설정 파일의
#          **이름만** 본다(🔴 값은 한 글자도 안 찍는다).
#   --count
#       쓰는 것 : **없다.** 이 배포가 **보여 주는 것이 달라지는 자리**를 센다.
#   --preload
#       쓰는 것 : **NAS 의 도커 이미지 저장소**(docker load 로 태그 **일곱**).
#       🔵 실어만 두고 **아직 안 갈아 끼운다.** 싣자마자 **안을 센다.**
#   --migrate  🔵 **이번 판은 DB 가 안 바뀐다**(0건)
#       쓰는 것 : **DB 덤프 셋** · **compose 사본 한 장** · **compose 의 image: 줄 셋**(도구).
#       안 쓰는 것: 🔵 **DB 자료** · 앱의 image: 줄 · 도는 앱 컨테이너 · 설정 파일.
#       🔴 **모드 이름을 --tools 로 바꾸지 마라** — 모드 이름이 판마다 바뀌면 차례를
#          외우는 사람이 틀린다(66번의 되돌림).
#   --env-keys  🔴 **여기서 설정이 바뀐다**
#       쓰는 것 : **env/rf-trouble.env 한 줄** · **env/leave.env 두 줄**.
#       안 쓰는 것: compose · DB · 이미지 · 도는 컨테이너.
#       🔴 **값이 다르거나 두 줄 이상이면 안 덮어쓰고 멈춘다.**
#       🔴🔴 **rf-trouble.env 를 손대는 것이 그 집을 깨뜨릴 수 있는 유일한 자리다** —
#          SSO_ 넷 중 하나라도 비면 그 집이 제 안 127.0.0.1 에만 열고 증상이 **502** 다.
#          그래서 **손대기 전후로 키 수와 중복을 센다.**
#   --portal-name  🔴 **여기서 포털 DB 한 줄이 바뀐다**
#       쓰는 것 : **dss_auth.clients 한 줄의 name · updated_at.**
#       안 쓰는 것: 다른 칸(주소·아이콘·차례·requires_grant·available_roles) · 다른 줄.
#       🔴🔴 **13-leave-client.sh 를 통째로 다시 돌리지 마라** — 그 UPSERT 가
#          주소·아이콘·차례·권한까지 **그 파일의 값으로 되돌린다.** 그 사이 포털
#          화면에서 누가 고친 것이 있으면 말없이 사라진다(그 파일 21-24줄의 경고).
#       🔴 **고치기 전 값을 먼저 읽어 보여 주고**(그 칸은 비밀이 아니다) **고친 뒤
#          다시 읽어 맞댄다.**
#   --go
#       쓰는 것 : **compose 사본** · **compose 의 image: 줄 넷** · **앱 **하나**를 다시 띄운다.**
#       안 쓰는 것: 🔴 DB · 설정 파일 · 공유폴더 · 🔴 **나머지 여섯 집의 image: 줄**.
#       🔴 **--no-deps 를 쓴다** — 그것이 없어서 DB 가 Recreate 된 적이 있다.
#   --rollback
#       쓰는 것 : **compose 사본** · **앱 넷의 image: 줄** · **앱 **하나**를 다시 띄운다.**
#       안 쓰는 것: 도구 태그 · DB · 🔴 **설정 줄** · 🔴 **포털 DB 의 이름**.
#       🔴🔴 **설정과 포털 이름은 자동으로 안 되돌린다** — 되돌리는 명령을 찍어 준다.
#
# ══════════════════════════════════════════════════════════════════════
# 🔴 **이 환경의 함정 — 이 파일이 지키고 있는 것**
# ══════════════════════════════════════════════════════════════════════
#   ① 🔴 **grep -c 는 센 값이 0 일 때 종료 코드 1 이다.** **$( … || true )** 로만 받는다.
#      🔴 **env_count_of 에는 「|| echo 0」을 붙이지 않는다** — 붙이면 값이 두 줄이
#      되어 비교가 전부 어긋난다(27번의 그 자리 · 30-deploy.sh:614-619).
#   ② 🔴 **tar | grep -q 를 if 에 바로 물리지 않는다.** 🔵 이번 판은 묶음을 안 푼다.
#   ③ 🔴 **bash -n 이 못 잡는 둘.** 큰따옴표 안의 백틱 · 읽기전용 자리의 콜론-꺾쇠 →
#      **이 파일에는 둘 다 한 군데도 없다.** 빈 파일은 touch, 폴더는 mkdir.
#   ④ 🔴 **CRLF.** 줄 전체로 맞대는 검사는 **읽자마자 tr -d 로 \r 를 걷은 뒤** 한다.
#      🔵 Git Bash 의 grep 만 \r 를 걷어내고 **NAS 의 GNU grep 은 안 걷어낸다.**
#   ⑤ 🔴 **빈 결과는 삼켜진 오류일 수 있다.** 목록은 **읽은 줄 수를 함께 받고**,
#      **없는 값 하나를 일부러 함께 묻는다.**
#   ⑥ 🔴🔴 **마이그레이션이 도는 자리가 집마다 정반대다.** A/S 는 **볼륨**이고
#      이 셋은 **도구 이미지 안**이다. A/S 판을 베껴 「0장이어야 한다」로 재면
#      **멀쩡한 도구가 ✗** 가 된다(69-deploy.sh 가 그 둘을 나란히 두고 경고했다).
#   ⑦ 🔴 **저장소의 compose 사본은 운영보다 뒤처진다**(아홉 판 차이가 난 적이 있다).
#      🔴🔴 **그 사본에는 app-rf-trouble 서비스가 아예 없다**[실측 2026-12-02].
#      이 파일은 **NAS 위의 docker-compose.nas.yml 만 읽는다.**
#   ⑧ 🔴 **bash 의 $(( )) 는 0 으로 시작하는 수를 8진수로 읽는다** — 0004·0010 을
#      셈에 넣지 않는다. 번호는 **글자로** 적어 두고 글자로 맞댄다.
#   ⑨ 🔴 **한글을 HTTP 머리말에 넣지 않는다.** 🔵 이 파일이 던지는 HTTP 요청에는
#      한글이 한 글자도 없다. 🔴 **다만 이 판은 한글을 두 곳으로 보낸다** —
#      **docker run -e**(표식 재기)와 **psql 의 SQL 문장**(포털 이름). 1-ㅂ 이 앞의
#      것을, --portal-name 의 ①절이 뒤의 것을 **각각 값으로** 잰다.
#   ⑩ 🔴 **비밀값을 찍지 않는다.** 설정은 **이름과 길이**까지만 본다.
#   ⑪ 🔵 **받을 폴더는 777 로 만든다** — root 가 만든 755 는 scp 가 못 쓴다.
#   ⑫ 🔴 **「겉이 아니라 결과를 봐라」** — --preload 는 싣자마자 **안을 센다.**
#   ⑬ 🔴 **✗ 가 났을 때 「검사가 틀렸나」를 먼저 보라.** doubt() 가 그 자리마다 찍는다.
#   ⑭ 🔴🔴 **집이 넷이라 「고리가 한 바퀴만 돌았다」가 티가 난다.** 75번은 집이
#      하나라 안 났다 — 🔴 **그래서 관문을 하나도 안 뺐고, 이번이 그것이 일하는 판이다.**
#
# ── 🔴 알고도 안 고친 것 — PO 가 모르는 것이 **일곱 그대로다** ────────
#   🔵 **이번 판은 하나도 안 더한다** — 공용 스키마를 안 건드리고 DB 도 안 바꾼다.
#   🔵 **지금은 안전하다** — 운영에서 직원의 PO 접근 권한을 모두 빼 두었다(2026-11-08).
#   🔴 **PO 를 다시 여는 날 일곱을 한 묶음으로 이식해야 한다**(75-deploy.sh:366-377).
# ══════════════════════════════════════════════════════════════════════
set -uo pipefail
export PATH=/usr/syno/sbin:/usr/syno/bin:/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin

D=/volume1/dss
DOCKER=/usr/local/bin/docker
STAMP=$(date +%Y%m%d-%H%M%S)
CF=$D/deploy/docker-compose.nas.yml
IMGD=$D/images
BK=$D/backups/docker-compose.nas.yml.v72-$STAMP
BKDB=$D/backups/db
# 🔴 **BK 와 같은 v 번호여야 한다** — 59번(쉰다섯째)이 여기를 안 고쳐 v54 로 남긴
#    적이 있다. 아래 1-ㄱ-0 절이 값으로 확인한다.
DUMP_VER=v72
INCOMING=$D/setup/incoming
# 🔵 **이번 판은 이 묶음을 읽기만 하고 안 푼다**(A/S 가 범위에 없다).
#    🔴 **변수를 지우지 않았다** — 1-ㅁ 이 「거기 있는 것이 무엇인가」를 찍는다.
MIGTAR=$INCOMING/as-migrations.tar.gz
OLD_MIGTAR_SIZE=2833038
OLD_MIGTAR_MD5=8267df0f19df130f5a9201358d0a5438

# ══ 🔴 앱 **하나** — 🔴🔴 **차례가 뜻을 갖는다** ════════════════════════
#   열쇠|서비스|컨테이너|새 태그|옛 태그|tar|호스트포트|사람이 부르는 이름
#   🔵 **이 판은 한 줄이다** — 76번은 넷이었고 **차례가 뜻을 가졌다**(RF이슈 먼저 ·
#      포털 맨 마지막). 🔴 **고리와 차례는 안 뺐다** — 줄이 늘면 그대로 되살아난다.
#   🔴 **고리가 이 표 차례대로 돈다** — 줄 차례를 바꾸면 띄우는 차례가 바뀐다.
SITES='
trouble|app-rf-trouble|dss-rf-trouble|dss-rf-trouble:0.5|dss-rf-trouble:0.4|dss-rf-trouble-0.5.tar|13900|RF이슈관리
'
SITES_WANT=1
# 🔵 통로를 **앱이 쓰는 길로** 묻는 상자. 위 표의 leave 줄 셋째 칸과 같은 이름이다.
LEAVE_APP_CN=dss-leave
TROUBLE_APP_CN=dss-rf-trouble

# ══ 🔴 도구 **없음** — **--migrate 가 이 줄들을 간다** ══════════════════
#   열쇠|서비스|새 태그|옛 태그|tar|이름|무엇 때문에 가는가
#   🔵 **RF이슈는 도구가 없다** — 부를 npm 명령이 하나도 없다(package.json 이 없다).
#      🔴 「빠뜨린 것」이 아니다.
TOOLS='
'
TOOLS_WANT=0

# ══ 🔴 안 건드리는 **아홉** — 「옆으로 안 샜다」는 증거로 센다 ════════
#   🔴 상자 이름이다(서비스 이름이 아니다) — 저장소의 compose 사본이 운영보다
#      뒤처져 있어 서비스 이름을 믿을 수 없다(⑦).
#   🔴 1-ㄷ 이 **셋을 같은 줄에서 함께** 센다 — dss-as **1** · dss-inventory **1** ·
#      dss-auth **0**(이번에 올라가는 집은 이 목록에 있으면 안 된다).
KEEP_BOXES="dss-as dss-inventory dss-meters dss-board dss-po dss-approvals dss-leave dss-improvements dss-auth"
KEEP_BOXES_WANT=9
KEEP_DB="dss-pg-app dss-pg-auth"
KEEP_DB_WANT=2

# ══ 🔴🔴 DB ① — **올라가는 집** (🔵 전 = 후 · 안 바뀐다) ═════════
#   열쇠|DB상자|DB이름|전|후|migrate 명령|도는 자리|사람이 부르는 이름|이미지 안 .sql 수
#   🔵 전 = 후 라서 --migrate 의 고리가 「이미 N 이다 → 건너뛴다」로 떨어진다 —
#      그것이 **맞는 값**이다.
#   🔴🔴 **도는 자리가 image 다** — A/S 만 volume 이었다. 아홉째 칸이 **도구 이미지
#      안에 있어야 하는 .sql 수**이고, 그 수가 DB 수와 **같을 때만** 6-ㅁ 이
#      db:migrate 를 돌린다(그때는 틀림없이 0건이다).
#   🔵 **RF이슈는 이 표에 없다** — DB 가 아예 없는 집이라 「0건」이 아니라 해당 없음이다.
MIGS='
'
MIGS_WANT=0

# ══ 🔴 DB ② — **안 바뀌어야 하는 일곱 집** ═════════════════════════════
#   열쇠|DB상자|DB이름|지금도 뒤에도 이 수여야 한다|사람이 부르는 이름
#   🔴 **어긋나면 이 배포와 무관한 다른 사고다.** 그 자리에서 멈춘다.
#   🔴🔴 **위 표와 겹치는 집을 두지 않는다** — 두 표에 같은 집을 두면 한쪽이 반드시 ✗ 다.
MIGS_KEEP='
as|dss-pg-app|dss_as|139|A/S관리
inventory|dss-pg-app|dss_inventory|28|재고관리
meters|dss-pg-app|dss_meters|3|계측기관리
board|dss-pg-app|dss_board|1|게시판
improvements|dss-pg-app|dss_improvements|4|개선요청
leave|dss-pg-app|dss_leave|8|휴가외근관리
auth|dss-pg-auth|dss_auth|11|통합로그인포털
'
MIGS_KEEP_WANT=7

# ══ 🔴 **쉰여덟째가 만든 표 넷** — 뒷걸음 방지 ════════════════════════
#   DB상자|DB이름|표 이름|사람이 부르는 이름
#   🔴 표 이름이 **셋으로 다르다**(A/S·재고 portal_… · 휴가 web_portal_… ·
#      포털 approval_delegations). 하나로 묻는 검사였으면 세 집이 ✗ 였다.
KEEP_TABLES='
dss-pg-app|dss_as|portal_approval_delegations|A/S관리
dss-pg-app|dss_inventory|portal_approval_delegations|재고관리
dss-pg-app|dss_leave|web_portal_approval_delegations|휴가외근관리
dss-pg-auth|dss_auth|approval_delegations|통합로그인포털
'
KEEP_TABLES_WANT=4

# ══ 🔴 **예순일곱째가 만든 칸 넷이 아직 있는가** — 뒷걸음 방지 ═══════
#   DB상자|DB이름|표|칸|자료형|NULL 허용|사람이 읽을 말
#   🔵 **전부 dss_as 다** — 이번에 안 건드리는 집이지만 🔴 **빼지 않았다**(뒷걸음).
NEWCOLS='
dss-pg-app|dss_as|domestic_order_due_dates|confirmed_at|timestamp with time zone|YES|납기요청일 회차 확정 시각 (0133)
dss-pg-app|dss_as|domestic_order_due_dates|confirmed_by|uuid|YES|확정한 사람 (0133)
dss-pg-app|dss_as|procedure_template_nodes|share_doc_relative_path|text|YES|절차 본보기 노드의 파일 자리 (0132)
dss-pg-app|dss_as|repair_case_flowchart_nodes|share_doc_relative_path|text|YES|진단 Flowchart 노드의 파일 자리 (0132)
'
NEWCOLS_WANT=4

# ══ 🔵 **일흔째가 만든 enum 값이 아직 있는가** (뒷걸음) ══════════════
#   🔴 **지우지 않았다** — PostgreSQL 은 enum 값을 지울 수 없지만 **DB 를 덤프에서
#      되돌리면** 사라진다. 그 날을 잡는 자리가 여기다.
ENUM_BOX=dss-pg-app
ENUM_DB=dss_as
ENUM_NAME=attachment_category
ENUM_VALUE=DATA
ENUM_BEFORE=OTHER
ENUM_LABELS_WANT=24
ENUM_HAS_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '$ENUM_VALUE'"
ENUM_BEFORE_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '$ENUM_BEFORE'"
ENUM_COUNT_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME'"
ENUM_PROBE_SQL="select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = '$ENUM_NAME' and e.enumlabel = '__dss_probe_no_such_label__'"

# ══ 🔴 tar **하나**의 지문 — [배포본] 89-build.sh 가 굽고 **바로 잰 값** ══
#   tar 이름|바이트|md5|Config 지문
#   🔴 **아직 비어 있다 — 굽기 전에 쓴 파일이다.** 89-build.sh --go 가 꼬리말에
#      찍는 **일곱 줄**로 아래를 통째로 갈아 끼운 **뒤에** scp 하세요.
#   🔴 **이 값을 NAS 에서 재서 채우지 마라.** 그러면 「옮기다 깨졌는가」를 자기가
#      잰 값으로 자기를 재는 꼴이 되어 **영영 통과한다.** 반드시 **구운 쪽**에서 잰다.
#   🔴 비어 있으면 3절이 **--check·--count·--rollback·--env-keys·--portal-name 에서는
#      ? · --preload·--migrate·--go 에서는 ✗** 로 센다. 🔵 막는 것은 **✗ 뿐이다.**
#      🔴 **쉰세째에는 빈 표가 그대로 NAS 로 올라갔고 --preload 가 ✗ 둘로 멈췄다.**
#   🔵 **지난 판 바이트**(89-build.sh 의 ①번 크기 견주기가 쓰는 값):
#      dss-rf-trouble-0.3.tar 63245312 · dss-leave-0.5.tar 75225088 ·
#      dss-leave-tools-3.tar 190283776 · dss-auth-2.3.tar 113710592 ·
#      dss-auth-tools-6.tar 212413952 · 🔴 **개선요청 둘은 적힌 곳이 없다.**
TARS='
dss-rf-trouble-0.5.tar|63317504|a7ab677710321c458d0393a430f40816|sha256:6986ab102b4789f960c5e1d3d8b9bbb8ee112cb547304b85e18dab58cfc49d47
'
TARS_WANT=1
# 🔴 tar 이름 → 태그. **정규식으로 되돌리지 않는다** — 이름마다 손으로 적는다.
#    🔴 판에 점이 있는 것과 없는 것이 섞여 있어 한 규칙으로 안 풀린다.
tar2tag() {
  case "$1" in
    dss-rf-trouble-0.5.tar)        printf 'dss-rf-trouble:0.5' ;;
  esac
}

# ══ 🔴 이미지 안에서 쓸 표식 — **갈래가 넷이다** ═════════════════════
#   열쇠|갈래(feature|gone|keep|side)|글자|사람이 읽을 말
#   🔴 feature = 있어야 한다 · **gone = 없어야 한다**(이름을 바꾼 판이다) ·
#      keep = 뒷걸음 · side = **판정에 안 쓴다**
#   🔴 **공백이 든 표식과 한글이 있다** — 이 표는 tr -d ' ' 로 읽지 않고
#      **here 문서 + IFS='|' read** 로만 읽는다.
#   🔴🔴 **2026-12-02 첫 --go 에서 ✗ 하나가 났고 그 자리를 여기서 고쳤다.**
#      [실측 · 구운 dss-improvements:0.6] SERVICE_CATALOG 가 번들에서 **0 / 0** 이었다 —
#      그 글자는 service-catalog.ts:134 의 **export 이름**이고 웹팩이 production 에서
#      그것을 줄인다(mangleExports). 🔵 같은 꼴인 TONE_COUNT(포털)도 **0 / 0** 인데
#      그것은 처음부터 **side** 라 ✗ 가 안 났다 — **갈래가 판정을 가른 것이다.**
#      🔵 SERVICE_CATALOG 는 **지우지 않고 side 로 내렸고**, 그 자리에 **문자열 리터럴**
#         dss-rf-trouble 을 넣었다. 🔴 **표식은 뜻이 아니라 「꼴」로 고른다.**
#   🔴 **아래 수 중 번들에서 실제로 센 것**(2026-12-02 · 구운 일곱):
#      개선요청 DSS 휴가/외근 관리 server 2 · static 1 · 휴가/외근 관리 2 · 1 ·
#      음성 DSS 휴가 관리 **0** · improvement_requests server 2 · SERVICE_CATALOG **0/0**.
#      🔵 **한글도 문자열도 통과했다 — export 이름만 0 이었다.**
#   🔵 **RF이슈는 날소스다** — 그 집 표식은 .next 가 아니라 **/app** 에서 센다.
#   🔴🔴 **포털의 기능 표식은 한글 하나뿐이고 번들에는 1건만 남는다**(kinds.ts:101).
#      나머지 37 은 주석·시험이라 지워진다 — 그 집의 진짜 판정은 **도구 이미지**가 한다.
APPMARKS='
trouble|feature|lookupIntake|🔵 **ASCII** · 인수번호로 A/S 에 묻는 함수 (fb8c671) · 🔵 구운 날소스 3개
trouble|feature|intakeNumbersOf|🔵 **ASCII** · 출장 줄에서 인수번호를 모으는 함수 (d439378) · 🔵 구운 날소스 3개
trouble|feature|sync-deliveries|🔵 **ASCII** · 납품일 맞추기 통로 주소 · 🔵 구운 날소스 2개
trouble|feature|asApi|🔵 **ASCII** · config.json 의 묶음 이름 · 🔴 **설정을 읽는 코드가 담겼는가** · 🔵 구운 날소스 2개
trouble|feature|인수번호|🔴 **한글** · 화면 글자 · 🔵 구운 날소스 10개
trouble|side|TRIP_FIELDS|🔵 곁들이 — 🔴 기준판에도 있다. 판정에 쓰지 마라
trouble|keep|tripsFeed|🔵 **ASCII** · 일흔둘째(76번)의 기능 표식이 뒷걸음으로 내려왔다 — 기준 3 → 3파일
trouble|keep|TRIPS_FEED_PATH|🔵 **ASCII** · 같은 판의 통로 주소 상수 — 기준 3 → 3파일
trouble|keep|cookieAttrs|🔵 **ASCII** · 서른일곱째(40번)가 올린 쿠키 함수 — 기준 4 → 4파일
trouble|keep|출장 일정|🔴 **한글** · 그 집의 화면 이름 — 기준 6 → 8파일
'
# 🔴 **집마다 판정에 쓰는 표식 수가 다르다** — 한 수로 뭉뚱그리면 셋 중 하나가 늘 ✗ 다.
MARKS_JUDGE='
trouble|9
'
MARKS_JUDGE_WANT=1

# ══ 🔴🔴 **한글 표식 — 넷. 이 판에서 가장 중요한 절** ════════════════
#   🔴 포털과 개선요청의 **기능 표식이 전부 한글**이다. 경계가 깨지면 그 두 집이
#      **한꺼번에 ✗** 가 된다. 🔴 **그때는 이미지가 아니라 검사가 깨진 것이다.**
#   🔵 **대조는 ASCII 쪽이 맡는다** — RF이슈·휴가의 ASCII 표식이 ✓ 인데 한글만 0 이면
#      그것 자체가 「한글 grep 이 안 되는 것」이라는 증거다.
#   🔵 **넷이 두 쌍이다** — DSS 가 붙은 것과 아닌 것 · /외근 이 든 것과 아닌 것.
#   [실측 2026-12-02 · 개발 PC] [휴가/외근 관리] **20** · [DSS 휴가/외근 관리] **24** ·
#      [휴가 관리] **13** · [DSS 휴가 관리] **17** 바이트.
KO_MARKS='
휴가/외근 관리
DSS 휴가/외근 관리
휴가 관리
DSS 휴가 관리
'
KO_MARKS_WANT=4

# ══ 🔴🔴 도구 이미지에서 쓸 표식 — **다섯** ══════════════════════════
#   열쇠|표식|그 표식이 있어야 하는 파일|그 파일 안 기대 줄 수
#   🔴 도구에는 소스가 **글자 그대로** 들어 있어 minify 를 안 탄다.
#   🔴🔴 **포털은 여기가 진짜 판정 자리다** — 번들에는 1건뿐이지만 도구에는 38건이
#      그대로 있다. 🔵 **런타임 리터럴이 든 kinds.ts 와 주석만 든 sources.ts 를 둘 다** 묻는다.
TOOLMARKS='
'
TOOLMARKS_PER='
'
PROBE_MISS=src/__dss_probe_no_such_file__.ts

# ══ 🔴 **핵심 파일 표본** — 이미지가 담고 있어야 한다 ════════════════
#   🔴 **휴가의 끝 두 장이 글롭 잣대다**(괄호가 든 경로) — 길이 끊기면 그 둘이
#      **먼저** no 로 떨어져 「옛 소스가 담겼다」와 갈린다.
#   🔵 **이번 범위에 대괄호는 0장이다**(75번은 둘이었다).
TROUBLE_KEY_FILES='
server.js
tools/intake-lookup.js
tools/intake-lookup.test.js
tools/intake-deliveries.js
tools/intake-deliveries.test.js
tools/trips-api.js
public/app.js
public/index.html
tools/auth.js
tools/portal.js
'
TROUBLE_KEY_FILES_WANT=10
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
'
IMP_KEY_FILES_WANT=3
AUTH_KEY_FILES='
src/lib/approvals/kinds.ts
src/lib/notifications/sources.ts
src/lib/notifications/merge.ts
src/lib/approvals/screen-inbox.ts
scripts/check-notifications.ts
drizzle/0010_giant_victor_mancha.sql
'
AUTH_KEY_FILES_WANT=6

# ══ 🔴 public/ 기대값 — **집마다 다르다** ════════════════════════════
#   열쇠|폴더가 있나(yes|no)|이미지 안 파일 수(참고)|**판정에 쓰는 최솟값**
#   🔴🔴 **넷째 칸을 지우지 마라.** **휴가와 개선요청은 있는데 비어 보인다**
#      (.gitkeep 한 장뿐 · ls -1 은 숨은 파일을 안 센다)[실측 2026-12-02].
#      포털 잣대(6개)를 거기 들이대면 **멀쩡한 이미지가 ✗** 다(62번의 가짜 ✗).
PUBLIC_WANT='
trouble|yes|5|1
'

# ══ 🔴🔴 **설정 셋 — 이번 판의 새 식구** (30-deploy.sh 에서 가져왔다) ══
#   🔴 **집마다 다른 파일을 쓴다:**
#     RF이슈   /volume1/dss/deploy/env/rf-trouble.env   ← TRIPS_API_TOKEN
#     휴가     /volume1/dss/deploy/env/leave.env        ← TRIPS_API_TOKEN(**같은 값**) ·
#                                                          TRIPS_API_BASE_URL
#   🔴🔴 **TRIPS_API_BASE_URL 값은 http://dss-rf-trouble:7331 이다.**
#      근거 — 두 컨테이너가 **dss-edge 망을 함께 쓰고**(internal 이 아니다) 이 compose 가
#      이미 컨테이너 이름 DNS 로 돈다(@dss-pg-app:5432 꼴). container_name 은
#      **dss-rf-trouble** 이고 컨테이너 안 포트는 **7331** 이다.
#      🔴 **호스트 주소는 못 쓴다** — 127.0.0.1:13900 에만 열려 있다.
#      🔴 **개발 PC 의 localhost:7331 을 그대로 쓰면 NAS 에서 반드시 틀리다.**
#   🔴 **토큰은 NAS 에서 새로 만든다**(openssl rand -base64 36 · 48자).
#      🔴 **개발 PC 의 값을 옮기지 마라** — 둘이 같으면 한쪽이 새면 양쪽이 샌다.
AS_ENV=$D/deploy/env/as.env
TR_ENV=$D/deploy/env/rf-trouble.env
LV_ENV=$D/deploy/env/leave.env
TRIPS_BASE_URL=http://dss-rf-trouble:7331
TOKEN_LEN=48
TR_NEW_KEYS="AS_API_TOKEN"
LV_NEW_KEYS=""   # 🔵 이 판은 leave.env 를 한 글자도 안 건드린다 — 아래 줄 수 맞대기가 그 증인이다
# 🔴🔴 **rf-trouble.env 를 손대는 것이 그 집을 깨뜨릴 수 있는 유일한 자리다** —
#    SSO_ 넷 중 하나라도 **비면** 그 집이 제 안 127.0.0.1 에만 열고 증상이 **502** 다
#    (32-rf-trouble-deploy.sh:547-549 · 그 저장소 server.js 의 HOST_DOWNGRADED).
#    🔴 그래서 **손대기 전후로 그 넷의 줄 수와 중복을 센다.**
TR_KEEP_KEYS="SSO_ISSUER SSO_CLIENT_ID SSO_CLIENT_SECRET SSO_REDIRECT_URI"
TR_KEEP_KEYS_WANT=4
# 🔵 휴가 쪽도 같은 꼴로 본다 — 그 집은 SSO_TX_SECRET 이 없으면 로그인 왕복이 깨진다.
# 🔴🔴 **DATABASE_URL 을 여기 넣지 마라**[실측 2026-12-02] — 그 키는 **compose 가 조립한다**
#    (docker-compose.nas.yml 의 app-leave · environment: · 그 파일 :701). 🔴 **여덟 집이 다**
#    **같은 꼴이고 env 파일에는 한 집도 없다** — 비밀번호를 .env.nas 한 곳에만 두려는
#    설계다(그 파일 :225 주석이 까닭을 적어 뒀다).
#    🔴 일흔두째 --check 에서 이 줄 때문에 ✗ 2 가 났고 **검사가 틀린 것**이었다. 앱은
#    307 로 답하고 있었고 dss_leave 마이그레이션도 5건 읽히고 있었다.
#    🔵 **빼기만 하지 않았다** — 4-ㄹ 끝에서 **env 0줄 · compose 1줄**을 짝으로 센다.
LV_KEEP_KEYS="SSO_ISSUER SSO_CLIENT_ID SSO_CLIENT_SECRET SSO_TX_SECRET"
LV_KEEP_KEYS_WANT=4
# 🔴 **통로의 상태 코드로 단계를 잰다**(머리말). 404 옛판 · 503 토큰없음 · 401 토큰있음 · 200 🔴열림
TRIPS_PATH=/api/integration/trips
HEALTH_PATH=/api/health
# 🔴🔴 **반대 방향의 통로** — RF이슈 → A/S. 🔵 --count 의 ⑧ 이 자격 없이 두드린다.
#   🔴 **주소는 여기 안 적는다** — config.json 의 asApi.baseUrl 에서 읽는다(바뀐 날
#      어긋나지 않게). 🔴 그 값에 **/api/v1 을 붙이면 안 된다** — 코드가 제가 붙인다
#      (dss-trouble/tools/intake-lookup.js:24). 재고관리의 AS_API_BASE_URL 과 **모양이 다르다.**
#   🔵 없는 인수번호를 쓴다 — 자격이 없어 **문지기에서 먼저 막히므로** 조회까지 안 간다.
AS_PROBE_PATH=/api/v1/intakes/__dss_probe_no_such__

# ══ 🔴🔴 **포털 DB 한 줄** — 코드로 안 바뀌는 자리 ═══════════════════
#   🔴 메뉴바·앱 런처에 뜨는 이름은 **코드가 아니라 포털 DB 의 clients.name** 에서
#      나온다(13-leave-client.sh:16-29 가 그 사실을 적어 두었다).
#   🔴🔴 **13-leave-client.sh 를 통째로 다시 돌리지 마라** — UPSERT 가 주소·아이콘·
#      차례·requires_grant·available_roles 까지 **그 파일의 값으로 되돌린다.**
#   🔵 **이름 한 칸만 바꾸는 날에는 UPDATE 가 낫다** — 그 파일이 그렇게 적어 두었다.
PORTAL_BOX=dss-pg-auth
PORTAL_DB=dss_auth
PORTAL_TABLE=clients
PORTAL_CLIENT=dss-leave
# 🔴🔴 **큰따옴표를 빼지 마라** — 값에 **빈칸이 있다.** 따옴표 없이 적으면
#    bash 가 「PORTAL_NAME_OLD=DSS 를 붙인 채 **휴가** 라는 명령을 실행」으로 읽어
#    **그 변수가 영영 안 잡힌다**(set -u 아래서는 뒤에서 unbound variable 로 죽는다).
#    🔴 **bash -n 이 못 잡는 꼴이다** — 문법으로는 멀쩡하다. 쓸 때 잡았다.
PORTAL_NAME_OLD="DSS 휴가 관리"
PORTAL_NAME_NEW="DSS 휴가/외근 관리"

# ══ 🔵 --count 가 보는 자리 — 🔴 **표·칸 이름은 전부 스키마에서 확인했다** ══
#   🔴 **지어내지 않았다**(dss-leave/src/lib/db/schema.ts · dss-improvements 의 같은 파일 ·
#      dss-trouble/server.js:121-126 · 13-leave-client.sh).
LV_TBL_REQ=web_leave_requests
LV_TBL_HOL=web_holidays
IMP_TBL=improvement_requests
# 🔵 RF이슈의 출장 줄은 **DB 가 아니라 볼륨의 JSON 파일**에 있다[server.js:125].
TRIPS_JSON=/app/data/trips.json

# ══ 🔵 공유폴더 — 🔴 **40-deploy.sh 에서 되살렸다**(4절) ═════════════
#   🔴 compose 를 건드리는 모든 배포가 공통으로 지키는 검사다(33·35·39·40번).
NAS7=/mnt/nas7
NAS1=/mnt/nas1
TROUBLE_PROXY=https://issues.dss21.co.kr/

# ══ 🔴 설정 파일 — .env 쪽과 env/*.env 쪽을 **둘 다** 본다 ═══════════
ENV_NAS=$D/deploy/.env.nas
ENV_FILES="$D/deploy/env/as.env $D/deploy/env/auth.env $D/deploy/env/po.env $D/deploy/env/inventory.env $D/deploy/env/leave.env $D/deploy/env/meters.env $D/deploy/env/approvals.env $D/deploy/env/rf-trouble.env"

# ══════════════════════════════════════════════════════════════════════
MODE=${1:---check}
case "$MODE" in
  --check|--count|--preload|--migrate|--env-keys|--portal-name|--go|--rollback) ;;
  *) printf '쓰는 법: %s [--check|--count|--preload|--migrate|--env-keys|--portal-name|--go|--rollback]\n' "$0"
     printf '🔴 **--templates-prep · --templates-apply 는 없습니다** — 75번에 있던 자리입니다.\n'
     printf '   그것은 **A/S 보고서 양식**을 보내는 모드였고 이번 범위에 A/S 가 없습니다.\n'
     printf '   🔴 A/S 양식을 다시 보내는 날 75-deploy.sh 에서 통째로 가져오세요.\n'
     printf '🔴🔴 **이번 판에는 모드 둘이 새로 있습니다:**\n'
     printf '   --env-keys    설정 셋을 심습니다(rf-trouble.env 1줄 · leave.env 2줄)\n'
     printf '   --portal-name 포털 DB 의 clients.name 한 줄을 고칩니다\n'
     printf '   🔴 차례는 **--migrate 뒤 · --go 앞**입니다(머리말의 「차례가 뜻을 갖는다」).\n'
     exit 2 ;;
esac

mkdir -p "$D/setup/logs" 2>/dev/null
LOG="$D/setup/logs/deploy89-$(printf '%s' "$MODE" | tr -d '-')-$STAMP.log"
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
repo_key_of() { printf '%s' "${1%tools}"; }

# ── compose 를 읽고 고치는 길 ────────────────────────────────────────
#   🔴 **저장소 사본을 한 번도 안 본다** — 운영보다 아홉 판 뒤처진 적이 있고,
#      🔴🔴 **거기에는 app-rf-trouble 서비스가 아예 없다**[실측 2026-12-02].
svc_block() { # 1 서비스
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
#    줄 끝에 주석이 붙어 있으면 **주석의 마지막 낱말**이 태그로 바뀐다(48번이 데인 자리).
swap_image() { # 1 서비스 2 새 태그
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
#      🔴 **이번 판은 집이 넷이라 그 결함이 실제로 티가 난다.**
pgq() { "$DOCKER" exec "$1" sh -c "psql -U \"\$POSTGRES_USER\" -d $2 -tAc \"$3\"" </dev/null 2>/dev/null | tr -d ' \r'; }
pgrows() { "$DOCKER" exec "$1" sh -c "psql -U \"\$POSTGRES_USER\" -d $2 -tAc \"$3\"" </dev/null 2>/dev/null | tr -d '\r'; }
# 🔵 **값에 공백이 있는 것**(이름)은 tr -d ' ' 를 하면 안 된다 — 따로 둔다.
pgtxt() { "$DOCKER" exec "$1" sh -c "psql -U \"\$POSTGRES_USER\" -d $2 -tAc \"$3\"" </dev/null 2>/dev/null | head -1 | tr -d '\r'; }
pgn() { local v; v=$(pgq "$1" "$2" "$3"); isnum "$v" && printf '%s' "$v"; }
mig_count() { pgn "$1" "$2" 'select count(*) from drizzle.__drizzle_migrations'; }
has_table() { pgn "$1" "$2" "select count(*) from information_schema.tables where table_schema='public' and table_name='$3'"; }
table_rows() { pgn "$1" "$2" "select count(*) from $3"; }
has_column() { pgn "$1" "$2" "select count(*) from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }
col_type()   { pgq "$1" "$2" "select data_type from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }
col_null()   { pgq "$1" "$2" "select is_nullable from information_schema.columns where table_schema='public' and table_name='$3' and column_name='$4'"; }

# 🔴 **compose 도 stdin 을 읽는다** — 같은 까닭으로 </dev/null 을 붙인다.
dct() { ( cd "$D/deploy" && "$DOCKER" compose -f "$CF" --env-file .env.nas --profile tools "$@" </dev/null ); }
dcu() { ( cd "$D/deploy" && "$DOCKER" compose -f "$CF" --env-file .env.nas "$@" </dev/null ); }

# 🔴 이미지 안을 여는 길 — **경로를 상대로 넘기고 /app/ 를 컨테이너 안에서 붙인다**.
dock() { "$DOCKER" run --rm --entrypoint sh "$@" </dev/null 2>/dev/null | tr -d '\r'; }

# ── 앱이 답하는가 ────────────────────────────────────────────────────
#   🔴 **3xx 를 통과로 센다** — 로그인으로 보내는 307 이 멀쩡한 답이다.
http_code() { curl -s -o /dev/null -w '%{http_code}' --max-time 8 "http://127.0.0.1:$1/" 2>/dev/null; }
http_ok() { printf '%s' "${1:-}" | grep -qE '^(200|30[1237])$'; }

# ══ 🔴🔴 **앱이 쓰는 그 길로 잰다** — 휴가 상자 안에서 통로를 두드린다 ══
#   🔴 **Authorization 을 안 붙인다** — 비밀값을 한 글자도 안 쓴다. 상태 코드만 본다.
#   🔵 node 로 부른다 — 이미지마다 wget 이 다를 수 있고, node 는 네 집에 다 있다.
#   🔴 **한글이 한 글자도 없다**(함정 ⑨).
#   🔴🔴 **함수가 하나뿐이다** — 처음에 주소를 argv 로 받는 짝을 하나 더 두었다가
#      **지웠다**: 그 꼴은 node 에게 주소를 **못 넘기고**(process.env.U 가 비어 있다)
#      늘 ERR 를 돌려주면서도 「못 닿았다」처럼 보여 **아무도 안 잡는 거짓**이 된다.
#      🔵 주소는 **-e 로만** 넘긴다. 🔴 두 벌로 적으면 한쪽이 반드시 덜 검토된다.
trips_probe_env() { # 1 상자 2 URL
  "$DOCKER" exec -e U="$2" "$1" node -e \
    'fetch(process.env.U).then(function(r){console.log(r.status);}).catch(function(){console.log("ERR");});' \
    </dev/null 2>/dev/null | tr -d ' \r' | head -1
}

# ── 🔴 지금 운영이 어느 단계인가 ─────────────────────────────────────
state_of() { # 1 지금 2 옛 3 새
  if [ "${1:-}" = "$3" ]; then printf 'NEW'
  elif [ "${1:-}" = "$2" ]; then printf 'PRE'
  else printf 'ODD'; fi
}

# ══ 🔴 설정 파일을 읽고 고치는 길 — 30-deploy.sh:606-760 에서 되살렸다 ══
#   🔴 **「|| echo 0」을 붙이지 않는다.** grep -c 는 0건일 때도 0 을 찍고 종료코드만
#      1 이라, 붙이면 값이 **두 줄**이 되어 비교가 전부 어긋난다(27번의 그 자리).
env_count_of() { # 1 파일 2 키
  [ -f "$1" ] || { echo 0; return 0; }
  grep -c "^$2=" "$1" 2>/dev/null | tr -d ' '
}
env_val_of() { # 1 파일 2 키 → 값 (없으면 빈 글자)
  local v
  [ -f "$1" ] || return 0
  v=$(sed -n "s/^$2=//p" "$1" | head -1 | tr -d '\r')
  v=${v#\"}; v=${v%\"}
  v=${v#\'}; v=${v%\'}
  printf '%s' "$v"
}
# 🔴 그 키에 들어가야 할 값. 🔴 **토큰은 이 셸이 잡은 것**이고 **안 찍는다.**
# 🔴🔴 **TR_NEW_KEYS·LV_NEW_KEYS 에 키를 더하면 여기에도 갈래를 더해야 한다.**
#    갈래가 없으면 case 가 **빈 글자**를 돌려주고, append_env_keys 가 오류 없이
#    `KEY=` 를 적는다 — **줄 수는 늘고 값은 빈다.** 그 집은 그 기능이 조용히
#    꺼지고(503) 다음 --env-keys 는 「이미 있다」로 건너뛴다.
#    🔵 2026-12-17 에 실제로 그랬다(AS_API_TOKEN 갈래가 없어 빈 줄이 들어갔다).
#       1-ㄹ-2 가 as.env 와 **길이를 맞대서** 잡았다 — 그 절이 없었으면 통과했다.
# 🔴 **한 판에서 토큰 키는 하나만 심는다** — 둘이 다 $V_TOKEN 을 쓰기 때문이다.
V_TOKEN=""
want_env_value() { # 1 키
  case "$1" in
    AS_API_TOKEN)       printf '%s' "$V_TOKEN" ;;
    TRIPS_API_TOKEN)    printf '%s' "$V_TOKEN" ;;
    TRIPS_API_BASE_URL) printf '%s' "$TRIPS_BASE_URL" ;;
  esac
}
# 🔴 같은 이름이 두 줄이 되게 하지 않는다. 이미 있으면 **값이 같은지** 본다.
env_verdict() { # 1 파일 2 키 → ADD | EMPTY | SAME | DIFF | DUP
  local n cur want
  n=$(env_count_of "$1" "$2")
  if [ "${n:-0}" -gt 1 ]; then echo DUP; return 0; fi
  if [ "${n:-0}" = 0 ];    then echo ADD; return 0; fi
  cur=$(env_val_of "$1" "$2")
  # 🔴🔴 **줄은 있는데 값이 비었다.** 이 표의 키 중 빈 값이 맞는 것은 하나도 없다.
  #    🔴 **여기서 안 가르면 want 도 빌 때 빈 것끼리 같아 SAME(✓)이 난다** —
  #       2026-12-17 에 빈 AS_API_TOKEN 이 「이미 있고 값도 같다」로 통과했다.
  #    🔵 env_count_of 는 `^키=` 만 보므로 **빈 값도 1줄로 센다** — 수로는 못 가린다.
  [ -n "$cur" ] || { echo EMPTY; return 0; }
  want=$(want_env_value "$2")
  if [ "$cur" = "$want" ]; then echo SAME; else echo DIFF; fi
}
# 🔴 **--check 에서 보기만 한다.** ADD 도 SAME 도 ✗ 가 아니다.
report_env_keys() { # 1 파일 2 라벨 3 "키 …"
  local f="$1" label="$2" keys="$3" k v
  for k in $keys; do
    v=$(env_verdict "$f" "$k")
    case "$v" in
      SAME) ok "$label · $k 가 **이미 있고 값도 같다** — 건드리지 않는다" ;;
      ADD)  say "· $label · $k 가 없다 — **--env-keys 가 덧붙인다**" ;;
      EMPTY) hm "$label · $k 는 **줄만 있고 값이 비어 있다** — 🔴 그 기능이 조용히 꺼진다"
            say "      🔵 **--env-keys 가 그 빈 줄을 지우고 제대로 다시 심습니다**(잃을 값이 없다)." ;;
      DIFF) hm "$label · $k 가 **이미 있는데 값이 다르다** — 🔴 **덮어쓰지 않습니다**"
            say "      (길이만 적습니다 — 지금 $(printf '%s' "$(env_val_of "$f" "$k")" | wc -c | tr -d ' ')자)"
            say "      🔴 어느 쪽이 맞는지 **사람이 정해야 합니다.**" ;;
      DUP)  bad "🔴 $label · $k 가 **두 줄 이상** 있다 — 나중 것이 이긴다. 먼저 고치세요"
            say "      보기:  grep -n '^$k=' $f" ;;
    esac
  done
}
# 🔴 덧붙이는 쪽. **--env-keys 에서만 불린다.**
append_env_keys() { # 1 파일 2 라벨 3 "키 …" 4 머리주석
  local f="$1" label="$2" keys="$3" note="$4" k v added=0
  for k in $keys; do
    v=$(env_verdict "$f" "$k")
    case "$v" in
      DIFF) bad "🔴 $label · $k 가 **이미 있는데 값이 다르다** — 덮어쓰지 않는다"; return 1 ;;
      DUP)  bad "🔴 $label · $k 가 **두 줄 이상** 있다"; return 1 ;;
    esac
  done
  # 🔴🔴 **빈 줄은 지우고 ADD 경로로 보낸다.** 값이 없어 **잃을 것이 없고**,
  #    애초에 이 함수가 잘못 적은 줄이다(2026-12-17 · want_env_value 에 갈래가 없었다).
  #    🔴 **값이 있는 줄은 위 DIFF 가 막는다** — 덮어쓰는 길은 안 열었다.
  #    🔵 이 갈래가 없으면 아래 고리가 「ADD 가 아니다」로 **건너뛰어 영영 안 고쳐진다.**
  for k in $keys; do
    if [ "$(env_verdict "$f" "$k")" = EMPTY ]; then
      sed -i "/^$k=\$/d" "$f"
      ok "$label · $k 의 **빈 줄을 지웠다** (아래에서 제대로 다시 심는다)"
    fi
  done
  # 파일이 줄바꿈으로 끝나지 않으면 한 줄 띄운다 (앞 줄과 붙어 버리지 않게)
  [ -n "$(tail -c 1 "$f")" ] && printf '\n' >> "$f"
  for k in $keys; do
    if [ "$(env_verdict "$f" "$k")" != ADD ]; then
      say "· $label · $k 는 **이미 있고 값도 같다** — 건드리지 않는다"
      continue
    fi
    if [ "$added" = 0 ]; then
      printf '\n# ── %s — %s 89-deploy.sh 가 덧붙임 ──\n' "$note" "$(date +%F)" >> "$f"
    fi
    printf '%s=%s\n' "$k" "$(want_env_value "$k")" >> "$f"
    added=$((added + 1))
    ok "$label · $k 덧붙였다 (🔴 값은 안 찍는다)"
  done
  chown root:root "$f"; chmod 600 "$f"
  if [ "$added" = 0 ]; then
    ok "$label · 더할 줄이 없었다 — 한 글자도 안 바꿨다"
  else
    ok "$label · ${added}줄을 덧붙였다 (모드 600 · root:root 로 되돌렸다)"
  fi
  return 0
}
# 🔴 **토큰을 NAS 에서 새로 만든다** — 48자 base64.
#    🔴 **개발 PC 의 값을 옮기지 마라** — 둘이 같으면 한쪽이 새면 양쪽이 샌다.
make_token() {
  local t=""
  if command -v openssl >/dev/null 2>&1; then
    t=$(openssl rand -base64 36 2>/dev/null | tr -d '\r\n')
  fi
  if [ "${#t}" != "$TOKEN_LEN" ]; then
    t=$(head -c 36 /dev/urandom 2>/dev/null | base64 2>/dev/null | tr -d '\r\n')
  fi
  [ "${#t}" = "$TOKEN_LEN" ] || return 1
  printf '%s' "$t"
}

printf '%s\n' "══════════════════════════════════════════════════════════════"
printf '%s\n' " 89-deploy.sh — 여든다섯째 배포 ($MODE)"
printf '%s\n' "   때      : $(date '+%F %T')"
printf '%s\n' "   로그    : $LOG"
printf '%s\n' "   compose : $CF"
printf '%s\n' "   앱 **1**(RF 이슈관리) · 🔵 도구 **0**(그 집은 package.json 이 없다) · tar **1**"
printf '%s\n' "   🔵 **마이그레이션 0건 · 묶음 없음 · 양식 없음** (DB 를 한 글자도 안 건드립니다)"
printf '%s\n' "   🔵 **포털 DB 도 안 건드립니다** — --portal-name 은 이 판에서 바로 나갑니다"
printf '%s\n' "   🔴 **설정 한 줄이 함께 갑니다** — rf-trouble.env 의 AS_API_TOKEN (--env-keys 가 as.env 에서 옮긴다)"
printf '%s\n' "   안 건드리는 집 **9** · 안 바뀌는 DB **7**"
printf '%s\n' "   🔴🔴 **차례가 뜻을 갖습니다 — 설정이 앱보다 먼저입니다**(--env-keys → --go)."
printf '%s\n' "      🔴 설정 파일은 **컨테이너가 뜰 때** 읽힙니다 — 앱을 먼저 갈면 토큰 없이"
printf '%s\n' "         떠서 인수번호 조회가 **503** 이 되고, 그 뒤에 심어도 **다시 띄워야** 듣습니다."
printf '%s\n' "      🔵 **포털은 이번에 안 건드립니다** — 로그인은 내내 살아 있습니다."
printf '%s\n' "══════════════════════════════════════════════════════════════"
# 🔴 **제 md5 를 스스로 찍는다** — DSM 터미널이 긴 명령을 잘라 먹으므로
#    개발 PC 의 Get-FileHash 와 **눈으로 맞댄다.**
printf '  이 파일의 md5: %s\n' "$(md5sum "$0" 2>/dev/null | awk '{print $1}')"
printf '%s\n' "  🔴 **위 값을 개발 PC 의 Get-FileHash -Algorithm MD5 89-deploy.sh 와 맞대세요.**"
printf '%s\n' "     다르면 **올리다 잘린 것**입니다 — 그대로 쓰면 아래 검사가 통째로 거짓이 됩니다."

if [ ! -f "$CF" ]; then stop "compose 파일이 없다 — $CF"; fi
if [ ! -x "$DOCKER" ]; then stop "도커를 못 찾았다 — $DOCKER"; fi

# ══════════════════════════════════════════════════════════════════════
# ── 1. 지금 상태 ──────────────────────────────────────────────────────
# ══════════════════════════════════════════════════════════════════════
step "1. 지금 상태 — **운영이 실제로 쓰는 것**만 본다 (저장소 사본을 안 믿는다)"

# 1-ㄱ-0. 🔴 덤프 이름과 compose 사본 이름의 판 꼬리표가 같은가
#   🔴 59번이 BK 는 v55 로 올리고 DUMP_VER 은 v54 로 두어 덤프가 엉뚱한 이름으로 쌓였다.
#   🔴 판 꼬리표는 **파일 이름 쪽에만** 있으므로 basename 을 먼저 떼고,
#      별표가 아니라 **더하기(한 자리 이상)**로 센다(2026-11-18 의 가짜 ✗).
b1=$(basename "$BK" | grep -oE 'v[0-9]+' | head -1)
printf '    덤프 꼬리표 %s · compose 사본 이름 %s → 뽑은 꼬리표 [%s]\n' "$DUMP_VER" "$(basename "$BK")" "${b1:-못 뽑음}"
if [ -z "${b1:-}" ]; then
  unk "compose 사본의 판 꼬리표" "이름에서 v숫자 를 못 뽑았다 — 잣대를 보세요"
elif [ "$b1" = "$DUMP_VER" ]; then ok "덤프와 compose 사본의 판 꼬리표가 같다 ($DUMP_VER)"
else bad "compose 사본은 $b1 인데 덤프는 $DUMP_VER 다 — 59번이 이 자리를 놓쳤다"; fi

# 1-ㄱ. 🔴 운영이 지금 쓰는 태그 — 앱 **하나**
say ""
say "── 1-ㄱ. 🔴 앱 **하나** — compose 의 image: 줄을 **통째로** 찍는다"
say "🔵 **75번은 여기가 한 줄이었습니다** — 🔴 **이번이 그 고리가 일하는 판입니다.**"
say "🔴 끝의 관문이 「몇 집을 봤는가」를 값으로 셉니다 — 고리가 끊기면 바로 드러납니다."
say "🔴🔴 **저장소의 compose 사본에는 app-rf-trouble 이 아예 없습니다**[실측 2026-12-02] —"
say "   이 파일은 **NAS 위의 것만** 읽습니다."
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
  printf '      %-14s %-18s %-26s %s\n' "$NAME" "$SVC" "${cur:-없음}" "$st"
  if [ -z "${cur:-}" ]; then
    bad "$NAME — compose 에 $SVC 의 image: 줄이 **없다**"
    say "      🔴 **멈추고 알리세요.** 서비스 이름이 다를 수 있습니다."
  elif [ "$st" = "ODD" ]; then
    hm "$NAME 가 ${cur} 다 — 옛 $OLD 도 새 $NEW 도 아니다. **사람이 보세요**"
  fi
  s=$("$DOCKER" inspect -f '{{.State.Status}}' "$CN" 2>/dev/null)
  i=$("$DOCKER" inspect -f '{{.Config.Image}}' "$CN" 2>/dev/null)
  c=$(http_code "$PORT")
  printf '        상자 %-10s 도는 이미지 %-26s 127.0.0.1:%s → %s\n' "${s:-없음}" "${i:-}" "$PORT" "${c:-못 읽음}"
  if [ "${s:-}" = running ]; then ok "$NAME 상자가 돈다"
  else bad "$NAME 상자가 ${s:-없음} 다 — 배포 전에 이미 멈춰 있다"; fi
  if http_ok "${c:-}"; then ok "$NAME 가 답한다 ($c — 3xx 는 로그인으로 보내는 것이다)"
  else bad "$NAME 가 $c 를 돌려준다 — 200 이나 3xx 를 기대했다"; fi
done <<ENDSITE1
$(rows_of "$SITES")
ENDSITE1
[ "$SITE_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "앱을 ${SITE_SEEN}곳만 봤다 — ${SITES_WANT}곳을 기대했다. SITES 표가 깨졌다"
say "앱 단계 — 새 판 ${PHASE_APP_NEW} · 옛 판 ${PHASE_APP_PRE} · 그 밖 ${PHASE_APP_ODD}"

# 1-ㄴ. 도구 **없음**
say ""
say "── 1-ㄴ. 🔴 도구 **없음** — **--migrate 가 이 줄들을 간다**"
say "🔵 **RF이슈는 도구가 없습니다** — 부를 npm 명령이 하나도 없습니다(package.json 이"
say "   아예 없습니다). 🔴 **「빠뜨린 것」이 아닙니다.**"
say "🔴🔴 **.sql 이 도는 자리가 A/S 와 정반대입니다:**"
say "   · A/S  — **볼륨**이 정본(/volume1/dss/as-migrations · 이미지 안은 **0장**)"
say "   · 이 셋 — **이미지**가 정본(휴가 5 · 개선요청 4 · 포털 11장)"
say "   🔴 한 잣대로 뭉뚱그리면 **둘 중 하나가 반드시 가짜 ✗** 입니다(69번의 경고)."
PHASE_TOOL_NEW=0; PHASE_TOOL_PRE=0; TOOL_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  SVC=$(field "$r" 2); NEW=$(field "$r" 3); OLD=$(field "$r" 4)
  NAME=$(field "$r" 6); WHY=$(field "$r" 7)
  TOOL_SEEN=$((TOOL_SEEN+1))
  cur=$(svc_image "$SVC")
  st=$(state_of "${cur:-}" "$OLD" "$NEW")
  case "$st" in NEW) PHASE_TOOL_NEW=$((PHASE_TOOL_NEW+1)) ;; PRE) PHASE_TOOL_PRE=$((PHASE_TOOL_PRE+1)) ;; esac
  printf '      %-14s %-18s %-26s %s\n' "$NAME" "$SVC" "${cur:-없음}" "$st"
  printf '        왜 가는가: %s\n' "$WHY"
  if [ -z "${cur:-}" ]; then
    bad "$NAME — compose 에 $SVC 가 **없다**"
    say "      🔴 **멈추고 알리세요** — 그 서비스가 없으면 --migrate 가 그 줄에서 멈춥니다."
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
  MID)  say "🔴 **--migrate 까지 돌았습니다**(도구만 새 판). 다음은 --env-keys 입니다."
        say "   🔵 --go 뒤에 --rollback 으로 앱만 되돌린 상태도 여기 보입니다."
        say "   🔴 가르려면 **로그 파일 이름**(deploy72go… / deploy72rollback…)을 보세요." ;;
  POST) say "--go 까지 돌았습니다. 다음은 --count 로 뒤의 수를 재세요." ;;
  ODD)  hm "단계가 섞여 있습니다 — 위 표를 사람이 보세요. **막지는 않습니다.**"
        say "      🔵 **집이 넷이라 섞일 자리가 많습니다** — --go 가 가운데서 멈췄으면"
        say "         앱 일부만 새 판일 수 있습니다(그때는 --go 를 다시 돌리면 이어집니다)." ;;
esac

# 1-ㄷ. 🔴 안 건드리는 **아홉**
say ""
say "── 1-ㄷ. 🔴 안 건드리는 **아홉** — 도는가 · 어느 이미지인가 · 언제 켜졌는가"
say "🔴 **도는가만 보지 않습니다** — 이미지와 켜진 때를 **적어 두고 끝에서 맞댑니다.**"
say "   2026-11-18 에 ✗ 가 바로 그 자리에서 났습니다(DB 가 Recreate 됐습니다)."
say "🔴🔴 **A/S 가 이번에 「안 건드리는 집」으로 돌아왔습니다**(75번은 올라가는 집이었습니다)."
say "🔴🔴 **그리고 dss-auth 는 이 목록에 있으면 안 됩니다** — 이번에 올라가는 집입니다."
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
# 🔴🔴 **셋을 같은 줄에서 함께 못 박는다** — 「있는가」만 재면 번호가 빗나가도 통과한다.
#    🔴🔴 **76번과 과녁이 뒤집혔다.** 거기서는 포털이 **올라가는 집**이라 목록에
#       없어야 했다. 🔵 이 판은 **RF이슈 하나만** 올라가므로 포털·휴가·개선요청이
#       전부 **지켜야 하는 쪽**이고, 목록에 **있어야** 한다.
#       🔴 그 꼴을 그대로 두면 **멀쩡한 판이 ✗** 다[2026-12-17 에 실제로 났다].
na=$(printf '%s\n' "$KEEP_BOXES" | tr ' ' '\n' | grep -cFx 'dss-as' || true)
ni=$(printf '%s\n' "$KEEP_BOXES" | tr ' ' '\n' | grep -cFx 'dss-auth' || true)
ns=$(printf '%s\n' "$KEEP_BOXES" | tr ' ' '\n' | grep -cFx 'dss-rf-trouble' || true)
printf '      안 건드리는 목록에 dss-as 가 있나: %s개 (기대 1 — **이번엔 안 건드리는 집이다**)\n' "${na:-?}"
printf '      안 건드리는 목록에 dss-auth 가 있나: %s개 (기대 1 — **포털도 이번엔 지켜야 하는 쪽이다**)\n' "${ni:-?}"
printf '      안 건드리는 목록에 dss-rf-trouble 가 있나: %s개 (기대 0 — **이번에 올라가는 집이다**)\n' "${ns:-?}"
if [ "${na:-x}" = "1" ] && [ "${ni:-x}" = "1" ] && [ "${ns:-x}" = "0" ]; then
  ok "A/S 와 포털은 **목록에 있고** RF이슈는 **목록에 없다** (이 배포의 전제와 맞다)"
else
  [ "${na:-x}" = "1" ] || bad "A/S 가 「안 건드리는 집」에 **안 들어 있다** — 🔴 그 집을 한 번도 안 재게 된다"
  [ "${ni:-x}" = "1" ] || bad "포털이 「안 건드리는 집」에 **안 들어 있다** — 🔴 그 집을 한 번도 안 재게 된다"
  [ "${ns:-x}" = "0" ] || bad "RF이슈가 「안 건드리는 집」에 **들어 있다** — 🔴 끝의 맞대기가 **가짜 ✗** 를 낸다"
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
say "🔴🔴 **이번 판은 dss-pg-auth 도 「올라가는 집의 DB」입니다** — 포털이 거기를 씁니다."
say "   🔵 그래도 **DB 자체는 한 글자도 안 바뀝니다**(마이그레이션 0건). 🔴 다만"
say "      **--portal-name 이 clients 한 줄을 고칩니다** — 그 모드만 쓰는 자리입니다."

# 1-ㄹ. 설정 파일 — 중복 키와 auto (🔴 값은 한 글자도 안 찍는다)
say ""
say "── 1-ㄹ. 🔴 설정 파일 — 중복 줄과 auto (**값은 안 찍는다**)"
say "🔴 중복 줄은 **아래가 이깁니다** — 위를 고치고 아래에 또 적은 것이 원인입니다."
say "🔵 **rf-trouble.env 를 목록에 더했습니다**(75번에는 없었습니다) — 이번 판이"
say "   손대는 파일이라 **손대기 전부터** 봐야 합니다."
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

# 1-ㅁ. 🔵 incoming 폴더 — **이번 판은 읽기만 하고 안 푼다**
say ""
say "── 1-ㅁ. 🔵 incoming 폴더 — **이번 판은 여기서 아무것도 안 가져갑니다**"
say "🔵 거기 있는 것은 **여든셋째(87번)가 보낸 A/S 묶음(139장)**입니다(${OLD_MIGTAR_SIZE}바이트)."
say "   🔵 **이미 적용된 그것**이고 **그대로 두는 것이 맞습니다.** 지우지도 덮지도 마세요."
say "🔴 **이번 범위에 A/S 가 없습니다** — 그 묶음을 푸는 코드가 이 파일에 아예 없습니다."
if [ -f "$MIGTAR" ]; then
  isz=$(stat -c %s "$MIGTAR" 2>/dev/null)
  im5=$(md5sum "$MIGTAR" 2>/dev/null | awk '{print $1}')
  printf '      묶음 — %s바이트 · md5 %s\n' "${isz:-?}" "${im5:-?}"
  printf '      87번의 묶음(139장) — %s바이트 · md5 %s\n' "$OLD_MIGTAR_SIZE" "$OLD_MIGTAR_MD5"
  if [ "${im5:-x}" = "$OLD_MIGTAR_MD5" ]; then
    ok "incoming 의 묶음이 **일흔째의 그것 그대로다** (🔵 이번 판은 안 건드린다)"
  else
    hm "incoming 의 묶음이 **일흔째의 것과 다릅니다** — 누가 다른 것을 보냈습니다"
    say "      🔵 **이번 판은 그것을 안 풉니다** — 막지는 않습니다."
    say "      🔴 다만 **다음 판이 그것을 보고 「새 묶음이 왔다」고 읽을 수 있습니다.**"
  fi
else
  hm "incoming 에 묶음이 **없습니다** — 🔵 **이번 판은 안 쓰므로 막지 않습니다**"
fi

# 1-ㅂ. 🔴🔴 **한글이 컨테이너 경계를 글자 그대로 건너가는가**
say ""
say "── 1-ㅂ. 🔴🔴 **한글이 컨테이너 안까지 글자 그대로 가는가** (기능 표식이 한글이다)"
say "🔴 **이 판에서 가장 중요한 절입니다** — 포털과 개선요청의 **기능 표식이 전부**"
say "   **한글**이라 경계가 깨지면 그 두 집이 **한꺼번에 ✗** 가 됩니다."
say "🔴 이 줄이 ✗ 면 **이미지가 아니라 검사가 깨진 것**입니다 — 되돌리지 마세요."
say "🔵 **대조는 ASCII 쪽이 맡습니다** — RF이슈·휴가의 ASCII 표식이 ✓ 인데 한글만 0 이면"
say "   그것 자체가 「한글 grep 이 안 되는 것」이라는 증거입니다."
say "🔵 **--portal-name 이 보내는 SQL 도 한글입니다** — 이 줄이 그것까지 함께 잽니다."
# 🔴🔴 **76번은 포털·휴가의 이미지로 쟀다** — 그 집들이 올라가는 판이었기 때문이다.
#    🔵 이 판에는 그 줄이 SITES 에 없어 **잴 이미지가 하나도 안 잡혔다**(? 가 났다).
#    🔴 **이 판의 이미지는 RF이슈뿐**이다 — 새 판(0.5)을 먼저 보고, 없으면 옛 판(0.4).
KOIMG=""
for t in "$(field "$(row_by_key "$SITES" trouble)" 4)" "$(field "$(row_by_key "$SITES" trouble)" 5)"; do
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
    ok "한글 ${KO_MARKS_WANT}개가 **컨테이너까지 글자 그대로 간다**"
    say "      🔵 [실측 2026-12-02 · 개발 PC] 보낸 바이트: [휴가/외근 관리] 20 ·"
    say "         [DSS 휴가/외근 관리] 24 · [휴가 관리] 13 · [DSS 휴가 관리] 17."
    say "      🔵 **넷이 두 쌍입니다** — DSS 가 붙은 것과 아닌 것 · /외근 이 든 것과 아닌 것."
  else
    bad "본 것 ${KO_SEEN} · 그대로인 것 ${KO_OK} 다 — ${KO_MARKS_WANT} 를 기대했다"
    say "      🔴 **아래 한글 표식의 ✗ 는 전부 이 줄의 결과입니다.** 되돌리지 마세요."
    say "      🔴 **--portal-name 도 여기서 멈춰야 합니다** — 그 모드가 보내는 SQL 이 한글입니다."
  fi
fi

# 1-ㅅ. 🔴🔴 **통로의 상태 코드로 단계를 잰다** (앱이 쓰는 그 길로)
say ""
say "── 1-ㅅ. 🔴🔴 **통로를 「앱이 쓰는 그 길」로 두드린다** (휴가 상자 → RF이슈 상자)"
say "🔴 **호스트의 127.0.0.1:13900 으로 재면 컨테이너 사이 길이 살아 있는지 못 봅니다** —"
say "   휴가가 부르는 주소는 **http://dss-rf-trouble:7331** 입니다(컨테이너 이름 DNS)."
say "🔴 **Authorization 을 안 붙입니다** — 비밀값을 한 글자도 안 씁니다. 상태 코드만 봅니다."
say "🔴🔴 **상태 코드가 단계를 말합니다:**"
say "     404 → **옛 판이 돌고 있다**(그 주소가 아직 없다)"
say "     503 → **새 판인데 토큰이 안 심겼다**(not_configured)"
say "     401 → 🟢 **새 판 + 토큰이 심겼다**(invalid_token — 우리가 바라는 값)"
say "     200 → 🔴🔴 **문이 열려 있다. 멈춰라** — 자격 없이 거래처가 나간다"
HS=$(trips_probe_env "$LEAVE_APP_CN" "$TRIPS_BASE_URL$HEALTH_PATH")
TS=$(trips_probe_env "$LEAVE_APP_CN" "$TRIPS_BASE_URL$TRIPS_PATH")
printf '      휴가 상자 → %s%s : %s (기대 200 — 망과 이름풀이가 멀쩡한가)\n' "$TRIPS_BASE_URL" "$HEALTH_PATH" "${HS:-못 읽음}"
printf '      휴가 상자 → %s%s : %s (🔴 **단계를 말하는 값**)\n' "$TRIPS_BASE_URL" "$TRIPS_PATH" "${TS:-못 읽음}"
if [ "${HS:-x}" = "200" ]; then
  ok "휴가 상자에서 RF이슈 상자가 **이름으로 닿는다** (dss-edge 망과 DNS 가 멀쩡하다)"
elif [ "${HS:-x}" = "ERR" ]; then
  bad "휴가 상자에서 RF이슈 상자에 **아예 못 닿는다** — 망이나 이름풀이가 깨졌다"
  say "      🔴 그러면 토큰을 심어도 달력에 **unreachable** 이 섭니다."
  say "      🔵 두 상자가 **dss-edge 망을 함께 쓰는지**(internal 이 아닌지) 보세요."
  doubt
else
  hm "건강 통로가 ${HS:-못 읽음} 입니다 — 200 을 기대했습니다. 사람이 보세요"
fi
case "${TS:-}" in
  404) say "      🔵 **404 — 옛 판이 돌고 있습니다.** --go 전이면 **정상**입니다." ;;
  503) say "      🔵 **503 — 새 판인데 토큰이 아직 없습니다.** --env-keys 전이면 **정상**입니다."
       say "         🔴 --go 를 지났는데도 503 이면 **설정을 안 심은 것**입니다." ;;
  401) ok "🟢 **401 — 새 판이고 토큰이 심겨 있다** (자격 없이는 한 줄도 안 나간다)" ;;
  200) bad "🔴🔴 **200 이다 — 자격 없이 열려 있다.** 거래처 목록이 통째로 나가는 자리다"
       say "      🔴 **멈추고 즉시 알리세요.** 토큰 검사가 안 걸리고 있습니다."
       doubt ;;
  ERR) say "      🔵 못 닿았습니다 — 위 건강 통로 줄을 보세요." ;;
  *)   hm "통로가 ${TS:-못 읽음} 입니다 — 404·503·401 중 하나를 기대했습니다. 사람이 보세요" ;;
esac

# ══════════════════════════════════════════════════════════════════════
# ── 2. 🔵 DB — **0건이다.** 여섯 집이 다 그대로여야 한다
# ══════════════════════════════════════════════════════════════════════
step "2. 🔵 DB — 마이그레이션 **0건** (여섯 집이 다 그대로)"
say "🔴 **표도 변수도 안 뺐습니다** — 1건이 생기는 날 MIGS 표의 넷째·다섯째 칸만"
say "   고치면 그대로 갈라집니다."
say "🔴 **빼지 않는 까닭**: 빼면 「운영 DB 가 지금 몇 건인지」를 아무도 안 보게 되고,"
say "   그 수가 어긋나면 **이 배포와 무관한 다른 사고**인데 끝까지 모릅니다."

# 2-ㄱ. 🔵 **올라가는 집** — 전 = 후라 늘 DONE 이다
say ""
say "── 2-ㄱ. 🔵 **올라가는 일곱 집의 마이그레이션 수** — 전 = 후 (**안 바뀐다**)"
say "🔵 전과 후가 같아 아래 가지가 **늘 DONE** 으로 떨어집니다 — 그것이 **맞는 값**입니다."
say "   🔴 다른 수가 나오면 **이 배포와 무관한 다른 사고**입니다."
say "🔵 **RF이슈는 이 표에 없습니다** — DB 가 아예 없는 집이라 「0건」이 아니라 해당 없음입니다."
DB_DONE=0; DB_TODO=0; DB_ODD=0; DBM_SEEN=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 2); DB=$(field "$r" 3); BEF=$(field "$r" 4); AFT=$(field "$r" 5)
  WHERE=$(field "$r" 7); NAME=$(field "$r" 8); IMGSQL=$(field "$r" 9)
  DBM_SEEN=$((DBM_SEEN+1))
  v=$(mig_count "$BOX" "$DB")
  printf '      %-14s %-14s %-18s 지금 %-5s (전 %s → 후 %s · 도는 자리 %s · 이미지 안 %s장)\n' \
    "$NAME" "$BOX" "$DB" "${v:-못 읽음}" "$BEF" "$AFT" "$WHERE" "$IMGSQL"
  if [ -z "${v:-}" ]; then
    unk "$NAME 마이그레이션 수" "$BOX 가 도는지, 그 DB 가 있는지 보세요"
  elif [ "$v" = "$AFT" ]; then DB_DONE=$((DB_DONE+1)); ok "$NAME 가 $AFT 그대로다 (올릴 것이 없다)"
  elif [ "$v" = "$BEF" ]; then DB_TODO=$((DB_TODO+1)); ok "$NAME 가 $BEF 다 (전 = 후라 같은 값이다)"
  else
    DB_ODD=$((DB_ODD+1))
    bad "$NAME 가 ${v} 다 — $AFT 를 기대했다. **멈추고 알릴 것**"
    say "      🔴 **이 배포본은 $AFT 를 전제로 쓰였습니다.** 다른 수가 나왔다면 누가"
    say "         다른 길로 올렸다는 뜻이고, 그러면 **이미지 안 ${IMGSQL}장**과도 어긋납니다."
    doubt
  fi
done <<ENDMIG1
$(rows_of "$MIGS")
ENDMIG1
[ "$DBM_SEEN" = "$MIGS_WANT" ] && ok "올라가는 집 ${MIGS_WANT}곳을 다 봤다 (표본이 비지 않았다)" \
  || bad "올라가는 집을 ${DBM_SEEN}곳만 봤다 — ${MIGS_WANT}곳을 기대했다. MIGS 표가 깨졌다"
if [ "$DB_DONE" = "$MIGS_WANT" ] || [ "$DB_TODO" = "$MIGS_WANT" ]; then DBPHASE=DONE
else DBPHASE=ODD; fi
printf '\n  🔴 **DB 단계: %s** (맞는 집 %s · 그 밖 %s)\n' "$DBPHASE" "$((DB_DONE + DB_TODO))" "$DB_ODD"
case "$DBPHASE" in
  DONE) say "🔵 **맞는 값입니다** — 이 배포는 DB 를 한 글자도 안 바꿉니다." ;;
  *)    hm "수가 어긋난 집이 있습니다 — 위를 사람이 보세요." ;;
esac

# 2-ㄱ-2. 🔴 **안 바뀌어야 하는 일곱 집**
say ""
say "── 2-ㄱ-2. 🔴 마이그레이션 수 — **세 집도 전과 같아야 한다**"
say "🔵 **A/S(135)가 여기 있습니다** — 75번에서는 올라가는 집이었습니다."
say "🔴 **두 표에 같은 집을 두면 한쪽이 반드시 ✗** 입니다 — 겹치지 않게 두었습니다."
MIGK_SEEN=0; MIGK_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 2); DB=$(field "$r" 3); WANT=$(field "$r" 4); NAME=$(field "$r" 5)
  MIGK_SEEN=$((MIGK_SEEN+1))
  v=$(mig_count "$BOX" "$DB")
  printf '      %-14s %-14s %-18s 지금 %-5s (기대 %s)\n' "$NAME" "$BOX" "$DB" "${v:-못 읽음}" "$WANT"
  if [ -z "${v:-}" ]; then
    unk "$NAME 마이그레이션 수" "$BOX 가 도는지, 그 DB 가 있는지 보세요"
  elif [ "$v" = "$WANT" ]; then MIGK_OK=$((MIGK_OK+1)); ok "$NAME 가 $WANT 그대로다"
  else
    bad "$NAME 가 ${v} 다 — $WANT 를 기대했다. 🔴 **이 배포와 무관한 다른 사고다**"
    say "      🔴 이 배포본은 **어느 집에도 마이그레이션을 안 올립니다.** 멈추고 보세요."
    doubt
  fi
done <<ENDMIGK
$(rows_of "$MIGS_KEEP")
ENDMIGK
say "본 집 ${MIGK_SEEN} · 같은 집 ${MIGK_OK} (기대 $MIGS_KEEP_WANT · $MIGS_KEEP_WANT)"
if [ "$MIGK_SEEN" = "$MIGS_KEEP_WANT" ] && [ "$MIGK_OK" = "$MIGS_KEEP_WANT" ]; then
  ok "일곱 집의 마이그레이션 수가 **전부 그대로다** (표본이 비지 않았다)"
  DBKEEP=KEEP
else
  bad "본 집 ${MIGK_SEEN} · 같은 집 ${MIGK_OK} 다 — ${MIGS_KEEP_WANT} 을 기대했다"
  DBKEEP=ODD
fi
printf '\n  🔴 **안 바뀌는 일곱 집: %s** (KEEP = 셋이 다 전과 같다)\n' "$DBKEEP"
say "🔴 **통합 승인함과 게시판은 여기에 없습니다** — 이 파일이 그 DB 를 한 번도 안"
say "   물어본 적이 없어 기대값을 **지어낼 수 없습니다.** 🔵 그 둘은 1-ㄷ 가 **상자로** 봅니다."

# 2-ㄴ. 🔴 쉰여덟째가 만든 표 넷 — **뒷걸음 방지**
say ""
say "── 2-ㄴ. 🔴 **쉰여덟째가 만든 표 넷이 아직 있는가** (뒷걸음 방지)"
say "🔴 표 이름이 **셋으로 다릅니다** — 하나로 묻는 검사였으면 세 집이 ✗ 였습니다."
KT_SEEN=0; KT_OK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  BOX=$(field "$r" 1); DB=$(field "$r" 2); T=$(field "$r" 3); NAME=$(field "$r" 4)
  KT_SEEN=$((KT_SEEN+1))
  n=$(has_table "$BOX" "$DB" "$T")
  rows=""
  [ "${n:-0}" = "1" ] && rows=$(table_rows "$BOX" "$DB" "$T")
  printf '      %-14s %-34s 있나 %-3s 줄 %s\n' "$NAME" "$T" "${n:-?}" "${rows:-–}"
  if [ -z "${n:-}" ]; then unk "$NAME 의 $T" "$BOX 가 도는지 보세요"
  elif [ "$n" = "1" ]; then KT_OK=$((KT_OK+1)); ok "$NAME 에 $T 가 **그대로 있다** (${rows:-?}줄)"
  else bad "$NAME 에 $T 가 **없다** — 🔴 쉰여덟째가 올린 표가 사라졌다. 멈추고 알릴 것"; fi
done <<ENDKT
$(rows_of "$KEEP_TABLES")
ENDKT
say "본 표 ${KT_SEEN} · 있는 표 ${KT_OK} (기대 $KEEP_TABLES_WANT · $KEEP_TABLES_WANT)"
[ "$KT_SEEN" = "$KEEP_TABLES_WANT" ] && [ "$KT_OK" = "$KEEP_TABLES_WANT" ] \
  && ok "쉰여덟째의 표 넷이 다 있다 (뒷걸음친 DB 가 아니다)" \
  || bad "본 표 ${KT_SEEN} · 있는 표 ${KT_OK} 다 — ${KEEP_TABLES_WANT} 을 기대했다"
say "🔵 **줄 수가 0 이어도 정상입니다** — 위임을 아직 아무도 안 맡겼을 수 있습니다."

# 2-ㄷ. 🔴 **예순일곱째가 만든 칸 넷이 아직 있는가** — 뒷걸음 방지
say ""
say "── 2-ㄷ. 🔴 **예순일곱째가 만든 칸 넷이 아직 있는가** (뒷걸음 방지)"
say "🔵 **전부 dss_as 입니다** — 이번에 안 건드리는 집이지만 🔴 **빼지 않았습니다.**"
say "🔴 **「있는가」만 보지 않습니다** — 자료형과 NULL 허용까지 봅니다(2026-11-07 에 배운 것)."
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
elif [ "$NC_HAVE" != "$NEWCOLS_WANT" ]; then
  bad "칸이 ${NC_HAVE}/${NEWCOLS_WANT} 개다 — 🔴 **예순일곱째가 올린 칸이 사라졌다.** 멈추고 알릴 것"
  doubt
elif [ "$NC_SHAPE" = "$NEWCOLS_WANT" ]; then
  ok "그 칸 넷이 **적어 둔 꼴 그대로 있다** (0132·0133 이 적은 그대로다)"
else
  bad "칸은 넷 다 있는데 꼴이 맞는 것이 ${NC_SHAPE}개다 — **같은 이름의 다른 칸**이 섞였다"
  doubt
fi
# 🔴 **잣대가 살아 있는가** — 없는 칸을 물어 0 이 나오는지 본다.
NCP=$(has_column dss-pg-app dss_as domestic_order_due_dates "__dss_probe_no_such_column__")
printf '      없는 칸을 물었을 때: %s (기대 0)\n' "${NCP:-?}"
[ "${NCP:-x}" = "0" ] && ok "칸을 묻는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
  || bad "없는 칸을 물었는데 ${NCP:-?} 가 나왔다 — **「무조건 있다」인 검사다.** 위 값도 못 믿는다"

# 2-ㄹ. 🔵 **일흔째가 만든 enum 값이 아직 있는가** (뒷걸음)
say ""
say "── 2-ㄹ. 🔵 **enum 에 ${ENUM_VALUE} 가 아직 있는가** — 🔴 **늘 1**"
say "🔴 **지우지 않았습니다** — PostgreSQL 은 enum 값을 못 지우지만 **덤프에서 DB 를"
say "   되돌리면** 사라집니다. 그 날을 잡는 자리가 여기입니다."
eh=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_HAS_SQL")
eb=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_BEFORE_SQL")
ec=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_COUNT_SQL")
printf '      %s 에 [%s] 가 있나 %s (기대 1) · [%s] 가 있나 %s (기대 1) · 라벨 총수 %s (기대 %s)\n' \
  "$ENUM_NAME" "$ENUM_VALUE" "${eh:-?}" "$ENUM_BEFORE" "${eb:-?}" "${ec:-?}" "$ENUM_LABELS_WANT"
if [ -z "${eh:-}" ] || [ -z "${ec:-}" ]; then
  unk "enum 의 라벨" "못 쟀다 — $ENUM_BOX 가 도는지 보세요"
elif [ "${eh}" = "1" ] && [ "${eb:-x}" = "1" ] && [ "${ec}" = "$ENUM_LABELS_WANT" ]; then
  ok "[$ENUM_VALUE] 가 **아직 있고** 라벨이 ${ENUM_LABELS_WANT}개다 (일흔째가 올린 자리 그대로)"
else
  bad "[$ENUM_VALUE] ${eh:-?} · [$ENUM_BEFORE] ${eb:-?} · 라벨 ${ec:-?} 다 — 1 · 1 · $ENUM_LABELS_WANT 을 기대했다"
  say "      🔴 **0 이면 DB 가 되감긴 것**입니다 — 덤프에서 되돌린 자리를 보세요."
  doubt
fi
n=$(pgn "$ENUM_BOX" "$ENUM_DB" "$ENUM_PROBE_SQL")
printf '      없는 라벨을 물었을 때: %s (기대 0)\n' "${n:-?}"
[ "${n:-x}" = "0" ] && ok "enum 라벨을 세는 잣대가 **살아 있다**" \
  || bad "없는 라벨을 물었는데 ${n:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

# 2-ㅁ. 🔴 **포털 DB 의 그 한 줄** — 지금 어떤 이름인가 (읽기만)
say ""
say "── 2-ㅁ. 🔴 **포털 DB 의 clients 한 줄** — 지금 어떤 이름인가 (🔵 읽기만 한다)"
say "🔴 메뉴바·앱 런처에 뜨는 이름은 **코드가 아니라 이 칸**에서 나옵니다."
say "   🔴 **코드 배포로는 안 바뀝니다** — --portal-name 이 고칩니다."
say "🔵 **이 칸은 비밀이 아닙니다** — 값을 찍어 사람이 눈으로 봅니다."
PN_ROWS=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
PN_NOW=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select name from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
printf '      %s 의 줄 수: %s (기대 1) · 지금 이름: [%s]\n' "$PORTAL_CLIENT" "${PN_ROWS:-?}" "${PN_NOW:-못 읽음}"
printf '      옛 이름 [%s] → 새 이름 [%s]\n' "$PORTAL_NAME_OLD" "$PORTAL_NAME_NEW"
if [ "${PN_ROWS:-x}" != "1" ]; then
  bad "clients 에 $PORTAL_CLIENT 줄이 ${PN_ROWS:-?}개다 — 1 을 기대했다. 🔴 **멈추고 알릴 것**"
  say "      🔴 0 이면 그 시스템이 포털에 **등록돼 있지 않은 것**입니다 — 그러면 로그인이"
  say "         안 됩니다. --portal-name 을 돌리지 마세요(고칠 줄이 없습니다)."
  doubt
elif [ "${PN_NOW:-x}" = "$PORTAL_NAME_NEW" ]; then
  ok "포털 DB 의 이름이 **이미 새 이름이다** ([$PORTAL_NAME_NEW] — --portal-name 이 이미 돌았다)"
elif [ "${PN_NOW:-x}" = "$PORTAL_NAME_OLD" ]; then
  hm "포털 DB 의 이름이 **아직 옛 이름입니다** ([$PORTAL_NAME_OLD]) — **--portal-name 이 고칩니다**"
  say "      🔵 --go 전이면 **정상**입니다. 🔴 --go 를 지났는데도 옛 이름이면 **런처만**"
  say "         **옛 이름**으로 남아 화면과 어긋나 보입니다."
else
  hm "포털 DB 의 이름이 [${PN_NOW:-못 읽음}] 입니다 — 옛 이름도 새 이름도 아닙니다"
  say "      🔴 **누가 포털 화면에서 따로 고친 것**일 수 있습니다. --portal-name 은 그것을"
  say "         **덮어씁니다** — 돌리기 전에 사람이 정하세요."
fi

# ══════════════════════════════════════════════════════════════════════
# ── 3. 들여올 tar **하나** ───────────────────────────────────────────
# ══════════════════════════════════════════════════════════════════════
step "3. 들여올 tar **하나** — **옮기다 깨졌는가** (🔵 묶음도 양식도 없다)"
say "🔴 지문은 **굽는 쪽에서 잰 값**입니다. NAS 에서 재서 채우면 자기가 잰 값으로"
say "   자기를 재는 꼴이 되어 **영영 통과합니다.**"
TAR_SEEN=0; TAR_OK=0; TAR_BLANK=0
while IFS= read -r r; do
  [ -n "$r" ] || continue
  T=$(field "$r" 1); WSZ=$(field "$r" 2); WM5=$(field "$r" 3)
  TAR_SEEN=$((TAR_SEEN+1))
  P="$IMGD/$T"
  if [ ! -f "$P" ]; then
    case "$MODE" in
      --check|--count|--rollback|--env-keys|--portal-name)
        unk "$T" "아직 $IMGD 에 없다 (--preload 전이면 정상)" ;;
      *) bad "$T 가 $IMGD 에 **없다** — scp 로 보내셨나요"; say "      scp -O $T dss-nas:$IMGD/" ;;
    esac
    continue
  fi
  sz=$(stat -c %s "$P" 2>/dev/null)
  m5=$(md5sum "$P" 2>/dev/null | awk '{print $1}')
  printf '      %-30s %s바이트  md5 %s\n' "$T" "${sz:-?}" "${m5:-?}"
  if [ -z "${WSZ:-}" ] || [ -z "${WM5:-}" ]; then
    TAR_BLANK=$((TAR_BLANK+1))
    case "$MODE" in
      --check|--count|--rollback|--env-keys|--portal-name)
        unk "$T 의 지문" "TARS 표가 **비어 있다** — 굽고 나서 채우세요" ;;
      *) bad "$T 의 지문이 TARS 표에 **비어 있다** — 굽기 꼬리말의 **일곱 줄**을 채우세요" ;;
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
  say "   89-build.sh --go 가 꼬리말에 찍어 주는 **일곱 줄**을 이 파일의 TARS 에 그대로"
  say "   붙여 넣은 **뒤에** scp 하세요. 쉰세째에는 빈 표가 그대로 올라가 --preload 가"
  say "   ✗ 둘로 멈췄습니다."
fi

# ══════════════════════════════════════════════════════════════════════
# ── 4. 🔵 이번 판과 무관하지만 **빼지 않는** 검사들 ──────────────────
# ══════════════════════════════════════════════════════════════════════
step "4. 🔵 빼지 않는 검사 — 한 번 빼면 다시 넣는 사람이 없다"
say "🔴 **4-ㄱ~4-ㄷ 은 40-deploy.sh(서른일곱째)에서 되살린 것입니다** — 그 집은 DB 가"
say "   없어 다른 절들이 전부 비켜 갑니다. **이 셋을 빼면 그 집은 아무 검사도 안 받습니다.**"

# 4-ㄱ. 🔴 RF이슈의 공유폴더 둘 (40-deploy.sh:401-408)
say ""
say "── 4-ㄱ. 🔴 **RF이슈의 공유폴더 둘**이 컨테이너 안에서 보이는가"
say "🔴 compose 를 건드리는 모든 배포가 공통으로 지키는 검사입니다(33·35·39·40번)."
SH_SEEN=0; SH_OK=0
for d in "$NAS7" "$NAS1"; do
  SH_SEEN=$((SH_SEEN+1))
  c=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "ls -1 $d 2>/dev/null | wc -l" </dev/null 2>/dev/null | tr -d ' \r')
  printf '      %s 안 %s개 (기대 1 이상)\n' "$d" "${c:-못 쟀음}"
  if isnum "${c:-}" && [ "${c:-0}" -gt 0 ] 2>/dev/null; then SH_OK=$((SH_OK+1)); ok "$d 가 **실제로 열린다** (${c}개)"
  else bad "$d 가 비었거나 못 읽는다 (${c:-못 쟀음}) — ACL 이나 compose 의 볼륨 줄을 보세요"; fi
done
say "본 폴더 ${SH_SEEN} · 열리는 폴더 ${SH_OK} (기대 2 · 2)"
[ "$SH_SEEN" = "2" ] && [ "$SH_OK" = "2" ] && ok "공유폴더 둘을 다 봤고 둘 다 열린다" \
  || bad "본 것 ${SH_SEEN} · 열리는 것 ${SH_OK} 다 — 2 · 2 를 기대했다"

# 4-ㄴ. 🔴 RF이슈의 건강 통로 (제 안 127.0.0.1:7331)
say ""
say "── 4-ㄴ. 🔴 **RF이슈의 건강 통로** — 제 안 127.0.0.1:7331 (40-deploy.sh:409-411)"
say "🔵 1-ㅅ 은 **휴가 상자에서 바깥 이름으로** 물었고, 여기는 **제 안 루프백**입니다."
say "   🔴 둘이 다른 질문입니다 — 여기가 ok 인데 1-ㅅ 이 ERR 이면 **망이 끊긴 것**입니다."
HJ=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "wget -qO- http://127.0.0.1:7331$HEALTH_PATH" </dev/null 2>/dev/null)
say "$HEALTH_PATH → ${HJ:-응답 없음}"
printf '%s' "$HJ" | grep -q '"ok":true' && ok "건강 통로가 ok 다" \
  || { bad "건강 통로가 ok 가 아니다 — ${HJ:-응답 없음}"; doubt; }

# 4-ㄷ. 🔴 리버스 프록시 경유 접속 (40-deploy.sh:413-422)
say ""
say "── 4-ㄷ. 🔴 **리버스 프록시 경유 접속** ($TROUBLE_PROXY)"
say "🔴 앱 포트는 NAS 자신(127.0.0.1:13900)에만 열려 있고 **사내 입구는 이 길 하나**입니다."
PC=$(curl -s -o /dev/null -w '%{http_code}' -m 10 "$TROUBLE_PROXY" 2>/dev/null)
say "$TROUBLE_PROXY → ${PC:-없음}"
case "${PC:-}" in
  2??|3??) ok "리버스 프록시를 통한 접속이 된다 ($PC)" ;;
  *) bad "🔴 $TROUBLE_PROXY → ${PC:-없음} — 프록시나 포트 좁히기 쪽을 보세요"
     say "      🔴 **SSO_ 넷 중 하나라도 비면 그 집이 제 안 127.0.0.1 에만 열고 증상이 502** 입니다"
     say "         (32-rf-trouble-deploy.sh:547-549). 4-ㄹ 의 줄 수를 함께 보세요."
     doubt ;;
esac

# 4-ㄹ. 🔴🔴 **설정 파일의 지금 모습** — 손대기 **전**에 센다
say ""
say "── 4-ㄹ. 🔴🔴 **설정 파일의 지금 모습** — 손대기 **전**에 센다 (🔵 값은 안 찍는다)"
say "🔴🔴 **rf-trouble.env 를 손대는 것이 그 집을 깨뜨릴 수 있는 유일한 자리입니다** —"
say "   SSO_ 넷 중 하나라도 **비면** 그 집이 제 안 127.0.0.1 에만 열고 증상이 **502** 입니다."
say "   🔴 그래서 **손대기 전후로 그 넷의 줄 수와 중복을 셉니다.**"
ENVCK_SEEN=0; ENVCK_OK=0
env_keep_check() { # 1 파일 2 라벨 3 "키 …" 4 기대 수
  local f="$1" label="$2" keys="$3" want="$4" k n seen=0 good=0
  ENVCK_SEEN=$((ENVCK_SEEN+1))
  if [ ! -f "$f" ]; then bad "$label 이 **없다** ($f)"; return; fi
  for k in $keys; do
    seen=$((seen+1))
    n=$(env_count_of "$f" "$k")
    printf '      %-18s %-22s %s줄 (기대 1)\n' "$label" "$k" "${n:-?}"
    [ "${n:-0}" = "1" ] && good=$((good+1))
  done
  printf '      %s — 본 키 %s · 딱 한 줄인 키 %s (기대 %s · %s)\n' "$label" "$seen" "$good" "$want" "$want"
  if [ "$seen" = "$want" ] && [ "$good" = "$want" ]; then
    ENVCK_OK=$((ENVCK_OK+1)); ok "$label 의 있던 줄들이 **그대로 있다** (덧붙여도 안전하다)"
  else
    bad "$label 의 키가 ${good}/${want} 줄이다 — 🔴 **덧붙이기 전에 사람이 보세요**"
    doubt
  fi
}
env_keep_check "$TR_ENV" "rf-trouble.env" "$TR_KEEP_KEYS" "$TR_KEEP_KEYS_WANT"
env_keep_check "$LV_ENV" "leave.env" "$LV_KEEP_KEYS" "$LV_KEEP_KEYS_WANT"
say "본 설정 파일 ${ENVCK_SEEN} · 온전한 파일 ${ENVCK_OK} (기대 2 · 2)"
[ "$ENVCK_SEEN" = "2" ] && [ "$ENVCK_OK" = "2" ] && ok "손댈 설정 파일 둘이 **손대기 전에 온전하다**" \
  || bad "본 것 ${ENVCK_SEEN} · 온전한 것 ${ENVCK_OK} 다 — 2 · 2 를 기대했다"
# 🔵 **leave.env 는 이 판이 한 글자도 안 건드린다** — 위 줄은 「그 집이 아직 온전한가」를
#    재는 뒷걸음 자리로만 남겼다(76번이 거기 두 줄을 심었기 때문에 지우지 않았다).

# ══ 🔴🔴 **1-ㄹ-2. A/S 통로가 설정됐는가** — 이 판에만 있는 절 ════════
#   🔴 **이 판의 기능은 설정 둘이 없으면 조용히 꺼진다.** 오류도 알림도 안 난다
#      (tools/intake-lookup.js:122 — 「A/S 연결이 설정되지 않았습니다」 503 을 돌려준다).
#      그래서 「이미지가 들어갔는가」만 재면 **안 도는 기능을 ✓ 로 내보낸다.**
#   🔴🔴 **값은 한 글자도 안 찍는다** — 토큰은 **있는가와 길이만**, 주소는 비밀이
#      아니라 그대로 찍는다. [2026-12-17 에 이 자리에서 두 번 샜다 — 그 뒤로 규칙:
#      비밀값이 있는 파일에는 **개수와 길이 꼴만** 쓴다.]
#   🔴 **주소에 /api/v1 을 붙이면 안 된다** — 코드가 `/api/v1/intakes/` 를 제가 붙인다
#      (tools/intake-lookup.js:24). 🔵 재고관리의 AS_API_BASE_URL 은 그 경로가 **들어
#      있는** 꼴이라 **그대로 베끼면 404** 다[실측 2026-12-17].
say ""
say "── 1-ㄹ-2. 🔴🔴 **A/S 통로가 설정됐는가** — 둘 다 없으면 **기능이 조용히 꺼진다**"
say "🔴 **값은 안 찍습니다** — 토큰은 **있는가와 길이만**, 주소는 비밀이 아니라 그대로 찍습니다."
TRCFG=$D/rf-trouble-data/config.json
# ① 주소 — config.json 의 asApi.baseUrl (사람이 먼저 넣는다)
if [ -f "$TRCFG" ]; then
  CFGURL=$("$DOCKER" exec "$TROUBLE_APP_CN" node -e 'try{const c=require("/app/data/config.json");process.stdout.write(String((c.asApi&&c.asApi.baseUrl)||""))}catch(e){process.stdout.write("")}' </dev/null 2>/dev/null | tr -d '\r')
  printf '      config.json 의 asApi.baseUrl = [%s]\n' "${CFGURL:-(빈 값)}"
  if [ -z "${CFGURL:-}" ]; then
    bad "🔴 asApi.baseUrl 이 **비어 있다** — 인수번호 조회가 503 으로 조용히 꺼진다"
    say "      🔵 사람이 먼저 넣으세요(2026-12-17 에 넣어 둔 값: https://as.dss21.co.kr)."
    doubt
  elif printf '%s' "$CFGURL" | grep -q '/api/v1'; then
    bad "🔴🔴 asApi.baseUrl 에 **/api/v1 이 들어 있다** — 코드가 그 경로를 제가 붙여 **404** 가 된다"
    say "      🔴 재고관리의 AS_API_BASE_URL 을 그대로 베낀 꼴입니다 — 그 집과 모양이 다릅니다."
    doubt
  else
    ok "asApi.baseUrl 이 **있고 /api/v1 이 안 붙어 있다** (코드가 그 경로를 제가 붙인다)"
  fi
else
  unk "config.json" "$TRCFG 가 없다"
fi
# ② 자격 — rf-trouble.env 의 AS_API_TOKEN · 🔴 있는가와 길이만
TRTOKN=$(env_count_of "$TR_ENV" AS_API_TOKEN)
TRTOKL=$(env_val_of "$TR_ENV" AS_API_TOKEN); TRTOKL=${#TRTOKL}
ASTOKL=$(env_val_of "$AS_ENV" AS_API_TOKEN); ASTOKL=${#ASTOKL}
printf '      rf-trouble.env 의 AS_API_TOKEN — 줄 %s · 길이 %s   ·   as.env 쪽 길이 %s\n' \
  "${TRTOKN:-?}" "${TRTOKL:-0}" "${ASTOKL:-0}"
if [ "${ASTOKL:-0}" -lt 1 ] 2>/dev/null; then
  bad "🔴 as.env 의 AS_API_TOKEN 이 비어 있다 — A/S 쪽 통로가 **닫혀 있다**(503)"
  doubt
elif [ "${TRTOKN:-0}" = "1" ] && [ "${TRTOKL:-0}" = "${ASTOKL:-0}" ]; then
  ok "rf-trouble.env 에 **한 줄 들어 있고 길이가 as.env 와 같다** (🔴 글자가 같은지는 통로를 두드려 본다)"
# 🔴🔴 **여기서부터는 모드로 가른다**(2026-12-17 에 배운 것).
#    이 절은 **모든 모드가 지나는 1절**에 있다. 「아직 안 심겼다」를 모드와 상관없이
#    ✗ 로 떨어뜨리면 **그 상태를 고치러 들어온 --env-keys 가 자기 입구에서 막힌다.**
#    🔴 반대로 --go 는 **이미 심긴 뒤**에 도는 모드다 — 거기서 비어 있으면 그대로
#       띄워 봐야 인수번호 조회가 503 이므로 ✗ 가 맞다.
elif [ "${MODE:-}" = "--go" ]; then
  bad "줄 ${TRTOKN:-?} · 길이 ${TRTOKL:-0}(as.env 는 ${ASTOKL:-0}) 다 — 🔴 **--env-keys 를 먼저 돌리세요**"
  say "      🔴 이대로 띄우면 토큰 없이 떠서 인수번호 조회가 **503** 이 됩니다."
  doubt
elif [ "${TRTOKN:-0}" = "0" ]; then
  hm "rf-trouble.env 에 AS_API_TOKEN 이 **아직 없다** — 🔵 **--env-keys 전이면 정상**입니다"
  say "      🔴 --env-keys 가 **as.env 에서 읽어 옮깁니다** — 사람이 손으로 넣지 마세요."
elif [ "${TRTOKN:-0}" = "1" ] && [ "${TRTOKL:-0}" = "0" ]; then
  hm "rf-trouble.env 의 AS_API_TOKEN 이 **줄만 있고 값이 비었다** — 🔵 **--env-keys 가 고칩니다**"
  say "      🔵 그 빈 줄을 **지우고 as.env 에서 다시 심습니다** — 잃을 값이 없습니다."
  say "      🔴 사람이 손으로 넣지 마세요."
else
  bad "줄 ${TRTOKN:-?} · 길이 ${TRTOKL:-0}(as.env 는 ${ASTOKL:-0}) 다 — 1줄 · 같은 길이를 기대했다"
  doubt
fi
say "   🔴🔴 **길이가 같다고 글자가 같은 것은 아닙니다** — 그것은 --go 뒤에 **통로를**"
say "      **실제로 두드려** 가릅니다(200 = 맞음 · 401 = 글자가 다름 · 503 = A/S 쪽이 빔)."

# 🔴🔴 **DATABASE_URL 은 leave.env 에 없는 것이 맞다** — compose 가 조립한다(:701).
#    🔴 **「없다」만 재면 compose 쪽이 사라져도 통과한다** — 그러면 휴가가 DB 를 잃는데
#    검사는 초록이다. 그래서 **반대쪽(있는가)을 같은 자리에서 함께 센다.**
say ""
say "   🔵 **DATABASE_URL 은 leave.env 에 없는 것이 맞습니다** — compose 가 조립합니다"
say "      🔴 **그래서 「없다」와 「compose 에 있다」를 짝으로 셉니다** — 한쪽만 재면"
say "         compose 쪽이 사라져도 **✓ 가 나고 휴가가 DB 를 잃습니다.**"
#    🔴🔴 **수를 못 박지 않는다** — 집마다 다르다[실측 2026-12-02 · 저장소 사본]:
#       dss_leave 2줄(app-leave · tools-leave) · dss_improvements 2 · dss_auth 1 · dss_as 3.
#       🔴 「1줄이어야 한다」로 적었다가 **바로 가짜 ✗ 가 났다.** 그래서 **0 만 ✗** 로
#       보고(그때만 DB 를 잃는다) 그 밖의 수는 ⚠️ 로 사람에게 보인다.
#    🔵 **상자 이름을 함께 찍는다** — 수만 보면 어느 상자가 빠졌는지 모른다.
#    🔵 **깨뜨려 보고 넣었다**[2026-12-02]: 두 줄을 지우면 0 · app-leave 것만 지우면
#       1 과 [tools-leave: ] 가 찍혔다.
#    ⚠️ **느슨한 자리** — 패턴이 롤 이름(dss_leave_app)에도 걸린다. 그래서 **DB 이름만**
#       **바뀌는 사고는 못 잡는다**(줄이 통째로 사라지는 사고를 잡는 검사다).
#       🔴 조이려다 가짜 ✗ 를 내느니 상자 이름을 사람이 보는 쪽을 골랐다.
LV_DBU=$(env_count_of "$LV_ENV" DATABASE_URL)
CF_DBU=$(grep -cE '^[[:space:]]*DATABASE_URL:.*dss_leave' "$CF" 2>/dev/null | tr -d ' ')
CF_DBU_WHO=$(awk '/^  [a-z][a-z0-9-]*:[[:space:]]*$/ {svc=$1}
                  /^[[:space:]]*DATABASE_URL:.*dss_leave/ {printf "%s ", svc}' "$CF" 2>/dev/null)
printf '      leave.env 의 DATABASE_URL %s줄 (기대 0) · compose 의 dss_leave 줄 %s줄 (기대 1 이상)\n' \
  "${LV_DBU:-?}" "${CF_DBU:-?}"
printf '      그 줄이 선 상자: %s(기대 app-leave 와 tools-leave)\n' "${CF_DBU_WHO:-없음 }"
if [ "${LV_DBU:-9}" != "0" ]; then
  bad "🔴 leave.env 에 DATABASE_URL 이 ${LV_DBU}줄 있다 — **compose 와 둘 중 하나가 이긴다**(사람이 보세요)"
elif [ "${CF_DBU:-0}" = "0" ]; then
  bad "🔴 compose 에 dss_leave 를 가리키는 DATABASE_URL 이 **한 줄도 없다** — **휴가가 DB 를 잃는다**"
elif [ "${CF_DBU:-0}" = "2" ]; then
  ok "🔵 **짝이 맞다** — env 에 0줄 · compose 에 2줄(앱과 도구) · 휴가가 dss_leave 에 붙는 길이 살아 있다"
else
  hm "compose 의 dss_leave 줄이 ${CF_DBU}줄이다 — 2줄(앱·도구)을 봤었다. 🔵 상자 이름을 보세요"
fi

say ""
say "   🔵 **이번에 더할 키 셋** — 지금 어떤 상태인가 (🔴 값은 한 글자도 안 찍는다)"
# 🔴🔴 **보기 전에 V_TOKEN 을 먼저 잡는다.** 안 잡으면 want_env_value 가 **빈 글자**를
#    돌려주고, **이미 제대로 심긴 줄이 DIFF(값이 다르다)로 보인다** — 멀쩡한 판이
#    ⚠️ 로 흐려진다. 🔵 30-deploy.sh 도 report 앞에서 build_env_values 를 먼저 불렀다.
#    🔴 **여기서는 만들지 않는다**(--check 는 아무것도 안 만든다) — 있으면 그 값을 쓴다.
# 🔴🔴 **이 판이 심는 키는 AS_API_TOKEN 이고 그 정본은 as.env 다**(76번은 TRIPS 였다).
#    76번 줄을 그대로 두면 want 가 **다른 키의 값**이 되어, 제대로 심긴 줄이
#    DIFF(값이 다르다)로 보인다. 🔵 ② 가 쓰는 것과 **같은 자리에서 같은 키**를 읽는다.
V_TOKEN=$(env_val_of "$AS_ENV" AS_API_TOKEN)
report_env_keys "$TR_ENV" "rf-trouble.env" "$TR_NEW_KEYS"
report_env_keys "$LV_ENV" "leave.env" "$LV_NEW_KEYS"
say "   🔴 **TRIPS_API_BASE_URL 의 값은 $TRIPS_BASE_URL 입니다**(비밀이 아니라 찍습니다)."
say "      🔴 **개발 PC 의 localhost:7331 을 그대로 쓰면 NAS 에서 반드시 틀립니다.**"
say "   🔴🔴 **AS_API_TOKEN 은 --env-keys 가 as.env 에서 읽어 옮깁니다** — 🔴 **새로 만들지**"
say "      **않습니다.** 76번은 만들었지만 그 토큰은 휴가↔RF이슈 둘만의 것이었고, 이 판의"
say "      토큰은 **A/S 가 이미 들고 있는 값**입니다. 새로 만들면 A/S 가 **401 로 거절**합니다."
say "      🔴 **사람이 손으로 넣지 마세요** — 사람 손도 로그도 안 거쳐야 양쪽이 안 어긋납니다."
# 🔴 **두 파일의 토큰이 글자까지 같은가** — 다르면 401 이 난다. 🔵 값은 안 찍는다.
ta=$(env_val_of "$TR_ENV" TRIPS_API_TOKEN)
tb=$(env_val_of "$LV_ENV" TRIPS_API_TOKEN)
if [ -n "${ta:-}" ] && [ -n "${tb:-}" ]; then
  if [ "$ta" = "$tb" ]; then ok "두 파일의 TRIPS_API_TOKEN 이 **글자까지 같다** (${#ta}자 · 🔴 값은 안 찍는다)"
  else bad "🔴 두 파일의 TRIPS_API_TOKEN 이 **다르다** (${#ta}자 · ${#tb}자) — 휴가가 401 을 받는다"; doubt; fi
elif [ -z "${ta:-}" ] && [ -z "${tb:-}" ]; then
  say "   🔵 두 파일에 아직 그 키가 **둘 다 없습니다** — --env-keys 전이면 정상입니다."
else
  hm "한쪽에만 TRIPS_API_TOKEN 이 있습니다 — 🔴 그러면 휴가가 **401** 을 받거나 통로가 **503** 입니다"
  say "      🔵 --env-keys 가 **없는 쪽만** 덧붙입니다. 🔴 값이 다르면 **덮어쓰지 않고 멈춥니다.**"
fi

# ══════════════════════════════════════════════════════════════════════
# ── --count : 🔴 **이 배포가 보여 주는 것이 달라지는 자리를 센다** ────
# ══════════════════════════════════════════════════════════════════════
#   🔴 **이 배포는 자료도 구조도 한 글자도 안 바꾼다** — 마이그레이션이 0건이다.
#      🔴 **딱 하나 예외가 포털 DB 의 clients.name 이다**(--portal-name).
#   🔵 **75번의 ⓪~㉓ 이 여기 없다.** 그것은 전부 **A/S 와 재고**의 화면을 세는
#      자리였고(내자 줄 · 납기요청일 회차 · 반환 신청 · 첨부 분류 …), 이번 범위에
#      그 두 집이 **한 줄도 없다.**
#      🔴 **A/S 를 다시 올리는 판에서는 75-deploy.sh:2331-3245 를 통째로 되살려라** —
#         거기 스물넷은 **그 집들이 운영에서 도는 증거**를 세는 자리다.
#      🔵 **DB 쪽 뒷걸음은 2절이 그대로 들고 있다**(KEEP_TABLES 넷 · NEWCOLS 넷 ·
#         enum 의 DATA · MIGS_KEEP 셋) — 그것까지 뺀 것이 아니다.
#   🔴 표·칸 이름은 전부 **스키마에서 확인한 것**이다(dss-leave/src/lib/db/schema.ts 의
#      web_leave_requests·web_holidays · dss-improvements 의 improvement_requests ·
#      dss-trouble/server.js:125 의 data/trips.json · 13-leave-client.sh 의 clients).
#      **지어내지 않았다.**
effect_counts() {
  step "🔢 이 배포가 **보여 주는 것**이 달라지는 자리 — 세기만 한다"
  say "🔵 이 배포는 **자료도 구조도 한 글자도 안 바꿉니다**(마이그레이션 0건)."
  say "   🔴 **딱 하나 예외가 포털 DB 의 clients.name 입니다** — ⑤ 가 그 줄을 봅니다."
  say "🔴 **올린 뒤에 늘 수 있는 것**: ①(출장 줄) · ③(휴가 신청) · ④(개선요청)."
  say "   사람이 그것을 쓰기 시작하는 순간부터이고 **사고가 아닙니다.**"
  say "🔴🔴 **②(통로 상태 코드)는 이 배포의 목적물 자체입니다** — 404 → 401 로"
  say "   바뀌는 것이 **성공의 증거**입니다."

  local tn tj lr lh ir cn nm pc c pt AS_URL
  # ── ① 🔴 RF이슈의 출장 줄 — **DB 가 아니라 볼륨의 JSON 파일**이다
  say ""
  say "── ① 🔴 **RF이슈의 출장 줄** (🔵 DB 가 아니라 $TRIPS_JSON 이다)"
  say "🔴 그 집은 DB 가 없습니다 — 줄이 **볼륨의 JSON 파일**에 있습니다[server.js:125]."
  say "🟢 **그 볼륨은 이 배포가 한 글자도 안 건드립니다**(/volume1/dss/rf-trouble-data)."
  say "   🔴 거기에 **.session-secret 도 함께 있습니다** — 그 폴더가 사라지면 로그인한"
  say "      사람이 한꺼번에 풀립니다."
  # 🔴🔴 **-e P= 를 빼지 마라** — 안 넘기면 readFileSync(undefined) 가 던져
  #    **늘 ERR** 가 되고, 그것이 「파일을 못 읽었다」처럼 보여 아무도 안 잡는다.
  #    🔵 같은 까닭으로 trips_probe_env 도 주소를 **-e 로만** 받는다.
  tn=$("$DOCKER" exec -e P="$TRIPS_JSON" "$TROUBLE_APP_CN" node -e \
    'var fs=require("fs");try{var a=JSON.parse(fs.readFileSync(process.env.P,"utf8"));console.log(Array.isArray(a)?a.length:-1);}catch(e){console.log("ERR");}' \
    </dev/null 2>/dev/null | tr -d ' \r' | head -1)
  tj=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "test -f $TRIPS_JSON && echo yes || echo no" </dev/null 2>/dev/null | tr -d ' \r')
  printf '      %s 가 있나: %s · 줄 수: %s (참고값 없음 — 이 판이 처음 센다)\n' "$TRIPS_JSON" "${tj:-못 읽음}" "${tn:-못 읽음}"
  if [ "${tj:-}" != "yes" ]; then
    hm "$TRIPS_JSON 이 **없습니다** — 🔵 아직 아무도 출장을 안 적었으면 정상입니다"
    say "      🔴 그러면 통로가 **빈 목록**을 내주고 달력에 아무것도 안 그려집니다."
  elif [ "${tn:-ERR}" = "ERR" ]; then
    hm "그 파일을 **못 읽었습니다** — 🔴 **빈 결과는 삼켜진 오류일 수 있습니다.** 사람이 보세요"
  else
    ok "출장 줄을 값으로 쟀다 (${tn}줄)"
    if [ "${tn}" = "0" ]; then
      say "      🔵 **0 입니다** — 통로가 열려도 **내줄 줄이 없습니다.** 그러면 휴가 달력에"
      say "         출장이 **한 칸도 안 보이는 것이 정상**입니다. 「고장」으로 읽지 마세요."
    else
      say "      🔵 **${tn}줄입니다** — 휴가 달력에 그 기간의 줄이 보일 것입니다."
    fi
  fi
  # 🔴 **잣대** — 없는 파일을 물어 ERR 이 나오는가(「무조건 읽힌다」인 검사인지 가른다).
  c=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "test -f /app/data/__dss_probe_no_such__.json && echo yes || echo no" </dev/null 2>/dev/null | tr -d ' \r')
  printf '      없는 파일을 물었을 때: %s (기대 no)\n' "${c:-?}"
  [ "${c:-x}" = "no" ] && ok "파일을 묻는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 파일이 **있다고 나왔다** — **「무조건 yes」인 검사다.** 위 값도 못 믿는다"

  # ── ② 🔴🔴 통로의 상태 코드 — **이 배포의 목적물 자체**
  say ""
  say "── ② 🔵 **휴가 → RF이슈 통로의 상태 코드** (자격 없이 · 🔴 76번이 연 길이다)"
  say "🔴🔴 **이 판의 목적물이 아닙니다** — 76번(일흔두째)의 통로이고, 여기서는"
  say "   **새 이미지로 갈면서 그 길이 안 깨졌는지**를 봅니다. 🔵 **401 그대로**가 맞습니다."
  say "   🔵 이 판의 목적물은 **방향이 반대인 RF이슈 → A/S** 이고 ⑧ 이 봅니다."
  say "🔴 503 이면 토큰이 안 심긴 것이고, **200 이면 멈춰야 합니다**(자격 없이 나갑니다)."
  pc=$(trips_probe_env "$LEAVE_APP_CN" "$TRIPS_BASE_URL$TRIPS_PATH")
  printf '      %s%s → %s\n' "$TRIPS_BASE_URL" "$TRIPS_PATH" "${pc:-못 읽음}"
  case "${pc:-}" in
    404) say "      🔵 **404 — 옛 판입니다**(올리기 전이면 정상)" ;;
    503) say "      🔵 **503 — 새 판인데 토큰이 없습니다**(--env-keys 전이면 정상)" ;;
    401) ok "🟢 **401 — 새 판 + 토큰이 심겨 있다** (올린 뒤의 기대값이다)" ;;
    200) bad "🔴🔴 **200 이다 — 자격 없이 열려 있다.** 멈추고 즉시 알리세요"; doubt ;;
    *)   hm "통로가 ${pc:-못 읽음} 입니다 — 404·503·401 중 하나를 기대했습니다" ;;
  esac

  # ── ③ 🔵 휴가 — 신청 줄과 공휴일 줄
  say ""
  say "── ③ 🔵 **휴가/외근 관리의 줄 수** (🔴 이 배포가 한 줄도 안 바꾼다)"
  lr=$(pgn dss-pg-app dss_leave "select count(*) from $LV_TBL_REQ")
  lh=$(pgn dss-pg-app dss_leave "select count(*) from $LV_TBL_HOL")
  printf '      %s %s줄 · %s %s줄 (참고값 없음 — 이 판이 처음 센다)\n' \
    "$LV_TBL_REQ" "${lr:-?}" "$LV_TBL_HOL" "${lh:-?}"
  if [ -z "${lr:-}" ] || [ -z "${lh:-}" ]; then
    hm "둘 중 못 잰 것이 있습니다 — 🔴 **빈 결과는 삼켜진 오류일 수 있습니다.** 사람이 보세요"
  else
    ok "휴가 쪽 줄 수를 값으로 쟀다 (신청 ${lr}줄 · 공휴일 ${lh}줄)"
    say "      🔵 **올린 뒤에 늘 수 있습니다** — 사람이 휴가를 신청하는 순간부터입니다."
  fi

  # ── ④ 🔵 개선요청 — 줄 수
  say ""
  say "── ④ 🔵 **개선요청의 줄 수** (🔴 이 배포가 한 줄도 안 바꾼다)"
  ir=$(pgn dss-pg-app dss_improvements "select count(*) from $IMP_TBL")
  printf '      %s %s줄 (참고값 없음)\n' "$IMP_TBL" "${ir:-?}"
  if [ -z "${ir:-}" ]; then
    hm "못 쟀습니다 — 🔴 **빈 결과는 삼켜진 오류일 수 있습니다.**"
  else
    ok "개선요청 줄 수를 값으로 쟀다 (${ir}줄)"
    say "      🔵 이 배포가 그 집에서 바꾸는 것은 **시스템 목록의 이름 한 칸**뿐입니다."
  fi

  # ── ⑤ 🔴🔴 포털 DB 의 clients — **이 배포가 바꾸는 유일한 DB 자리**
  say ""
  say "── ⑤ 🔵 **포털 DB 의 clients** (🔴 이 판은 한 글자도 안 바꾼다)"
  say "🔴🔴 **이 판은 --portal-name 이 바로 나갑니다** — 76번에서는 여기가 「이 배포가"
  say "   바꾸는 유일한 DB 자리」였지만, 이 판은 **DB 를 아예 안 건드립니다.**"
  say "   🔵 그래서 **전과 뒤가 같아야** 맞습니다 — 달라지면 다른 판이 고친 것입니다."
  cn=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE")
  nm=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select name from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  printf '      clients 전체 %s줄 · %s 의 이름 [%s]\n' "${cn:-?}" "$PORTAL_CLIENT" "${nm:-못 읽음}"
  printf '      옛 이름 [%s] → 새 이름 [%s]\n' "$PORTAL_NAME_OLD" "$PORTAL_NAME_NEW"
  if [ -z "${cn:-}" ]; then
    hm "못 쟀습니다 — $PORTAL_BOX 가 도는지 보세요"
  elif [ "${nm:-x}" = "$PORTAL_NAME_NEW" ]; then
    ok "🟢 **새 이름입니다** (--portal-name 이 돌았다)"
  elif [ "${nm:-x}" = "$PORTAL_NAME_OLD" ]; then
    say "      🔵 **아직 옛 이름입니다** — --portal-name 전이면 정상입니다."
  else
    hm "이름이 [${nm:-못 읽음}] 입니다 — 옛 이름도 새 이름도 아닙니다. 사람이 보세요"
  fi
  # 🔴 **없는 열쇠로 물어 0 이 나오는가** — 「무조건 1」인 질의인지 가른다.
  c=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE where client_id = '__dss_probe_no_such_client__'")
  printf '      없는 열쇠로 물었을 때: %s줄 (기대 0)\n' "${c:-?}"
  [ "${c:-x}" = "0" ] && ok "clients 를 세는 잣대가 **살아 있다** (위 값을 믿을 수 있다)" \
    || bad "없는 열쇠를 물었는데 ${c:-?} 가 나왔다 — **질의가 깨졌다.** 위 값도 못 믿는다"

  # ── ⑥ 🔴 네 집이 답하는가
  say ""
  say "── ⑥ 🔴 **올라가는 집이 답하는가** (🔵 이 판은 한 집이다)"
  CNT_SITE=0; CNT_OKS=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    pt=$(field "$r" 7); nm=$(field "$r" 8)
    CNT_SITE=$((CNT_SITE+1))
    c=$(http_code "$pt")
    printf '      %-14s 127.0.0.1:%s → %s\n' "$nm" "$pt" "${c:-못 읽음}"
    if http_ok "${c:-}"; then CNT_OKS=$((CNT_OKS+1)); else bad "$nm 가 $c 를 돌려준다"; fi
  done <<ENDCNTSITE
$(rows_of "$SITES")
ENDCNTSITE
  say "본 집 ${CNT_SITE} · 답하는 집 ${CNT_OKS} (기대 $SITES_WANT · $SITES_WANT)"
  [ "$CNT_SITE" = "$SITES_WANT" ] && [ "$CNT_OKS" = "$SITES_WANT" ] \
    && ok "올라가는 집이 다 답한다 (3xx 는 로그인으로 보내는 것이다)" \
    || bad "본 집 ${CNT_SITE} · 답하는 집 ${CNT_OKS} 다 — ${SITES_WANT} 을 기대했다"

  # ── ⑦ 🔵 뒷걸음 — 지난 판들이 올린 표가 아직 도는가
  say ""
  say "── ⑦ 🔵 **뒷걸음** — 지난 판들이 올린 표가 아직 있는가 (🔴 2절이 판정한다)"
  say "🔴 **여기서는 줄 수만 찍습니다** — ✗ 는 2-ㄴ 이 냅니다."
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    BOX=$(field "$r" 1); DB=$(field "$r" 2); T=$(field "$r" 3); NAME=$(field "$r" 4)
    c=$(table_rows "$BOX" "$DB" "$T")
    printf '      %-14s %-34s %s줄\n' "$NAME" "$T" "${c:-못 읽음}"
  done <<ENDCNTKT
$(rows_of "$KEEP_TABLES")
ENDCNTKT
  say "   🔵 **줄 수가 0 이어도 정상입니다** — 위임을 아직 아무도 안 맡겼을 수 있습니다."

  # ── ⑧ 🔴🔴 **이 판의 목적물** — RF이슈 → A/S 의 인수번호 통로
  #   🔴🔴 **76번에는 이 절이 없었다.** 거기의 통로는 휴가 → RF이슈 한 방향뿐이라
  #      ② 하나로 족했다. 이 판은 **방향이 반대인 두 번째 통로**를 열었는데,
  #      그것을 재는 자리가 --count 에 **없어서 ✓ 가 가득한 채로 목적물을 안 봤다.**
  #   🔵 [[two-way-integration-has-a-backward-direction]] 과 같은 결이다.
  #   🔴 **✗ 를 내지 않는다** — --count 는 세기만 하는 모드이고, 이 길은 **사내 DNS·
  #      인증서·프록시**를 타므로 ERR 가 「검사 탓」일 확률이 높다. 값만 적어 둔다.
  #   🔴 **주소를 박지 않는다** — config.json 에서 읽는다(바뀐 날 어긋나지 않게).
  #   🔴 **-e U= 로 넘긴다** — 안 넘기면 get(undefined) 가 던져 **늘 ERR** 가 되고,
  #      그것이 「길이 막혔다」처럼 보여 아무도 안 잡는다(① 에서 배운 것).
  say ""
  say "── ⑧ 🔴🔴 **RF이슈 → A/S 의 인수번호 통로** (🔴 **이 판의 목적물**)"
  say "🔴 ② 와 **방향이 반대입니다** — ② 는 휴가 → RF이슈(76번), 여기는 RF이슈 → A/S."
  say "   🔴 **토큰도 서로 다릅니다** — 이쪽은 as.env 에서 옮긴 AS_API_TOKEN 입니다."
  say "🔴 **자격을 안 붙입니다** — 비밀값을 한 글자도 안 씁니다. 상태 코드만 봅니다."
  say "🔵 **이 절은 ✗ 를 내지 않습니다** — 사내 DNS·인증서를 타므로 ERR 가 **검사 탓**일"
  say "   확률이 높습니다. 화면에서 인수번호 조회가 되면 그쪽을 믿으세요."
  AS_URL=$("$DOCKER" exec "$TROUBLE_APP_CN" node -e 'try{var c=require("/app/data/config.json");process.stdout.write(String((c.asApi&&c.asApi.baseUrl)||""))}catch(e){process.stdout.write("")}' </dev/null 2>/dev/null | tr -d ' \r')
  if [ -z "${AS_URL:-}" ]; then
    hm "config.json 에 **asApi.baseUrl 이 없습니다** — 그러면 그 기능이 조용히 꺼져 있습니다"
    say "      🔴 사람이 넣어야 합니다 — 이 스크립트는 그 값을 안 심습니다."
  else
    printf '      주소: %s%s  (🔵 비밀이 아니라 그대로 찍습니다)\n' "$AS_URL" "$AS_PROBE_PATH"
    pt=$("$DOCKER" exec -e U="$AS_URL$AS_PROBE_PATH" "$TROUBLE_APP_CN" node -e '
var r = require("https").get(process.env.U, function (s) { console.log(s.statusCode); s.resume(); process.exit(0); });
r.on("error", function () { console.log("ERR"); process.exit(0); });
r.setTimeout(8000, function () { r.destroy(); console.log("TIMEOUT"); process.exit(0); });
' </dev/null 2>/dev/null | tr -d ' \r' | head -1)
    printf '      자격 없이 두드린 상태 코드: %s\n' "${pt:-못 읽음}"
    case "${pt:-}" in
      401) ok "🟢 **401 — A/S 의 문지기가 살아 있다** (자격 없이는 한 줄도 안 나간다)" ;;
      503) hm "**503 — A/S 쪽 AS_API_TOKEN 이 비어 있습니다**(그 집의 문이 닫혀 있다)"
           say "      🔴 그러면 이슈관리에서도 **「연결이 설정되지 않았습니다」**가 뜹니다." ;;
      404) hm "**404 — 그 통로가 A/S 에 없습니다**(A/S 가 옛 판이거나 경로가 다릅니다)"
           say "      🔴 asApi.baseUrl 에 **/api/v1 을 붙이면 안 됩니다** — 코드가 제가 붙입니다." ;;
      200) bad "🔴🔴 **200 이다 — 자격 없이 열려 있다.** 멈추고 즉시 알리세요"; doubt ;;
      ERR|TIMEOUT|"") say "      🔵 **${pt:-못 읽음} — 길을 못 탔습니다.** 사내 DNS·인증서·프록시 쪽입니다."
           say "         🔴 **배포 실패로 읽지 마세요** — 화면에서 인수번호 조회가 되면 그쪽이 맞습니다." ;;
      *)   hm "상태 코드가 ${pt} 입니다 — 401·503·404 중 하나를 기대했습니다" ;;
    esac
  fi
}

if [ "$MODE" = "--count" ]; then
  effect_counts
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '%s\n' "🔵 --count 는 **아무것도 안 바꿉니다.** 올리기 전과 뒤에 한 번씩 돌려 맞대세요."
  printf '%s\n' "   🔴🔴 **이 판은 바뀌는 수가 하나도 없습니다** — DB 를 한 글자도 안 바꾸고"
  printf '%s\n' "      포털 이름도 안 고칩니다. 🔵 **①~⑦ 이 전과 같으면 그것이 맞는 결과**입니다."
  printf '%s\n' "      (76번은 ②와 ⑤ 둘이 바뀌는 판이었습니다 — 그 문구를 걷었습니다.)"
  printf '%s\n' "   🔴 **달라지는 것은 ⑧ 하나입니다** — RF이슈 → A/S 통로가 **이 판의 목적물**이고,"
  printf '%s\n' "      올린 뒤에 **401**(A/S 의 문지기가 살아 있다)이 나와야 합니다."
  printf '%s\n' "      🔵 ⑧ 이 ERR·TIMEOUT 이어도 **✗ 가 아닙니다** — 사내 DNS·인증서 쪽입니다."
  printf '%s\n' "   🔵 ①·③·④ 는 **사람이 쓰기 시작하면 늡니다** — 사고가 아닙니다."
  printf '%s\n' "   🔵 ② 는 **401 그대로**여야 합니다 — 76번이 연 길이고 이 판은 안 건드립니다."
  printf '%s\n' "   🔵 ⑦ 은 **지난 판들이 올린 것을 보는 자리**입니다 — 2절이 판정합니다."
  printf '%s\n' "   🔴 **75번의 ⓪~㉓(A/S·재고 스물넷)이 여기 없습니다** — 그 집들이 이번 범위에"
  printf '%s\n' "      한 줄도 없기 때문입니다. 🔴 **A/S 를 다시 올리는 판에서는 75-deploy.sh 에서**"
  printf '%s\n' "      **통째로 되살리세요**(「왜 없는가」 ①)."
  [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && exit 0
  exit 1
fi

if [ "$MODE" = "--check" ]; then
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s   · 단계 %s · DB %s · 안 바뀌는 셋 %s\n' \
    "$PASS" "$FAIL" "$UNK" "$PHASE" "${DBPHASE:-?}" "$DBKEEP"
  printf '\n%s\n' "🔵 --check 는 **아무것도 안 바꿨습니다.**"
  printf '%s\n' "   다음: tar **하나**를 보낸 뒤"
  printf '%s\n' "         --preload → --check → **--env-keys** → --go"
  printf '%s\n' "   🔵 **--migrate 와 --portal-name 은 건너뜁니다** — 도구가 0개라 --migrate 가"
  printf '%s\n' "      할 일이 없고, --portal-name 은 이 판에서 바로 나갑니다."
  printf '%s\n' "   🔵 **--count 도 건너뛰어도 됩니다** — 이 판은 바뀌는 수가 하나도 없고,"
  printf '%s\n' "      목적물은 --go 의 7-ㄹ 이 **통로를 두드려** 바로 봅니다."
  printf '%s\n' "   🔴🔴 **차례가 뜻을 갖습니다 — 설정이 앱보다 먼저입니다:**"
  printf '%s\n' "      · 설정 파일은 **컨테이너가 뜰 때** 읽힙니다. 앱을 먼저 갈면 토큰 없이"
  printf '%s\n' "        떠서 **인수번호 조회가 503** 이 되고, 그 뒤에 심어도 **다시 띄워야** 듣습니다."
  printf '%s\n' "      · 🔴 **그 토큰은 as.env 에서 옮깁니다 — 새로 만들지 마세요.**"
  printf '%s\n' "        A/S 의 문지기가 **그 한 값만** 비교해 다르면 **401 로 거절**합니다."
  printf '%s\n' "   🔵 **포털은 이 판에 없습니다** — 로그인은 내내 살아 있습니다."
  printf '%s\n' "   🔵 **묶음도 양식도 없습니다** — 이번 범위에 A/S 가 없습니다."
  printf '%s\n' "   🔴 ✗ 가 났으면 **검사가 틀렸나를 먼저 보세요** — 이 판에서 난 ✗ 는"
  printf '%s\n' "      **셋 다 스크립트 결함**이었고 구운 이미지는 처음부터 맞았습니다."
  [ "$FAIL" = "0" ] && [ "$UNK" = "0" ] && exit 0
  exit 1
fi

# 🔴 여기부터는 **바꾸는 모드**다. ✗ 가 있으면 가지 않는다.
if [ "$FAIL" != "0" ]; then
  stop "✗ 가 ${FAIL}개 있습니다. 위를 보세요 — **아무것도 안 바꿨습니다.**"
fi

# ══════════════════════════════════════════════════════════════════════
# ── --env-keys : 🔴 **설정 셋을 심는다** (30-deploy.sh 에서 되살렸다)
# ══════════════════════════════════════════════════════════════════════
#   🔴 이 모드가 **쓰는** 것은 둘뿐이다: rf-trouble.env 한 줄 · leave.env 두 줄.
#   🔴🔴 **값이 다르면(DIFF) · 두 줄 이상이면(DUP) 안 덮어쓰고 멈춘다.**
#   🔴 **값을 한 글자도 안 찍는다** — 길이와 「같다/다르다」까지만.
#   🔴🔴 **rf-trouble.env 를 손대는 것이 그 집을 깨뜨릴 수 있는 유일한 자리다** —
#      그래서 **손대기 전후로 SSO_ 넷의 줄 수와 중복을 센다.**
if [ "$MODE" = "--env-keys" ]; then
  step "설정 셋을 심는다 (✍ 쓰는 단계 · 🔴 값은 안 찍는다)"
  say "🔴 **--go 보다 먼저 돌려야 합니다** — 설정 파일은 **컨테이너가 뜰 때** 읽힙니다."
  [ -f "$TR_ENV" ] || stop "rf-trouble.env 가 없습니다 — $TR_ENV"
  [ -f "$LV_ENV" ] || stop "leave.env 가 없습니다 — $LV_ENV"

  # ── ① 손대기 **전**의 모습을 값으로 적어 둔다
  say ""
  say "── ① 손대기 **전**의 모습 (🔴 끝에서 이 수와 맞댄다)"
  TR_LINES0=$(grep -c '^[A-Z_][A-Z0-9_]*=' "$TR_ENV" 2>/dev/null || true)
  LV_LINES0=$(grep -c '^[A-Z_][A-Z0-9_]*=' "$LV_ENV" 2>/dev/null || true)
  TR_DUP0=$(grep -oE '^[A-Z_][A-Z0-9_]*=' "$TR_ENV" 2>/dev/null | sort | uniq -d | wc -l | tr -d ' ')
  LV_DUP0=$(grep -oE '^[A-Z_][A-Z0-9_]*=' "$LV_ENV" 2>/dev/null | sort | uniq -d | wc -l | tr -d ' ')
  printf '      rf-trouble.env — 설정 줄 %s · 중복 키 %s (기대 중복 0)\n' "${TR_LINES0:-?}" "${TR_DUP0:-?}"
  printf '      leave.env      — 설정 줄 %s · 중복 키 %s (기대 중복 0)\n' "${LV_LINES0:-?}" "${LV_DUP0:-?}"
  if [ "${TR_DUP0:-1}" = "0" ] && [ "${LV_DUP0:-1}" = "0" ]; then
    ok "두 파일에 중복 키가 없다 (덧붙여도 아래가 이기는 일이 없다)"
  else
    bad "중복 키가 있다 — rf-trouble ${TR_DUP0:-?} · leave ${LV_DUP0:-?}. 🔴 **먼저 고치세요**"
    stop "설정을 한 글자도 안 바꿨습니다."
  fi
  # 🔴🔴 **SSO_ 넷이 손대기 전에 온전한가** — 하나라도 비면 그 집이 502 가 된다.
  TRK_OK=0; TRK_SEEN=0
  for k in $TR_KEEP_KEYS; do
    TRK_SEEN=$((TRK_SEEN+1))
    n=$(env_count_of "$TR_ENV" "$k")
    v=$(env_val_of "$TR_ENV" "$k")
    printf '      rf-trouble.env %-20s %s줄 (기대 1) · 값 길이 %s자 (🔴 값은 안 찍는다)\n' "$k" "${n:-?}" "${#v}"
    if [ "${n:-0}" = "1" ] && [ "${#v}" -ge 1 ]; then TRK_OK=$((TRK_OK+1))
    else bad "🔴 $k 가 ${n:-?}줄 · ${#v}자다 — **비면 그 집이 제 안 127.0.0.1 에만 열고 502 가 된다**"; fi
  done
  say "SSO_ 넷 — 본 키 ${TRK_SEEN} · 온전한 키 ${TRK_OK} (기대 $TR_KEEP_KEYS_WANT · $TR_KEEP_KEYS_WANT)"
  if [ "$TRK_SEEN" = "$TR_KEEP_KEYS_WANT" ] && [ "$TRK_OK" = "$TR_KEEP_KEYS_WANT" ]; then
    ok "🔴 **SSO_ 넷이 손대기 전에 온전하다** (덧붙여도 그 집이 안 깨진다)"
  else
    bad "SSO_ 넷이 ${TRK_OK}/${TR_KEEP_KEYS_WANT} 개다 — 🔴 **덧붙이기 전에 사람이 보세요**"
    stop "설정을 한 글자도 안 바꿨습니다."
  fi

  # ── ② 토큰을 **A/S 의 as.env 에서 읽어 온다**
  #   🔴🔴 **76번과 정반대다.** 거기서는 NAS 에서 **새로 만들었다** — 그 토큰은
  #      휴가↔RF이슈 **둘만의** 것이라 어느 쪽에도 없던 값을 새로 만드는 게 맞았다.
  #   🔴 **이 판의 토큰은 A/S 가 이미 들고 있는 값이다**(`as.env` 의 AS_API_TOKEN).
  #      재고관리도 같은 값을 쓴다(`inventory.env` 의 AS_LOOKUP_TOKEN). 새로 만들면
  #      **A/S 가 401 로 거절한다** — 문지기가 그 한 값만 비교하기 때문이다
  #      (RF_Service_System/src/lib/api/shared-token.ts · timingSafeEqual).
  #   🔵 **그래서 읽어서 옮긴다** — 사람 손도 로그도 안 거치므로 양쪽이 다를 수가 없다.
  #      🔴 **값은 한 글자도 안 찍는다.** 길이만 찍는다.
  say ""
  say "── ② 🔴 **토큰을 as.env 에서 읽어 옮긴다** (🔴 새로 만들지 않는다)"
  say "🔴 **76번과 정반대입니다** — 거기서는 새로 만들었습니다. 그 토큰은 휴가↔RF이슈"
  say "   **둘만의** 것이었고, 이 판의 토큰은 **A/S 가 이미 들고 있는 값**입니다."
  say "   🔴 새로 만들면 **A/S 가 401 로 거절합니다** — 문지기가 그 한 값만 비교합니다."
  say "🔵 **사람 손도 로그도 안 거칩니다** — 그래서 양쪽이 다를 수가 없습니다."
  [ -f "$AS_ENV" ] || stop "as.env 가 없습니다 — $AS_ENV"
  V_TOKEN=$(env_val_of "$AS_ENV" AS_API_TOKEN)
  ta=$(env_val_of "$TR_ENV" AS_API_TOKEN)
  if [ -z "${V_TOKEN:-}" ]; then
    bad "🔴 as.env 의 AS_API_TOKEN 이 **비어 있다** — A/S 쪽 통로가 닫혀 있습니다(503)"
    say "      🔵 그 값을 먼저 채우고 A/S 를 다시 띄우세요. 이 모드는 **읽기만** 합니다."
    stop "설정을 한 글자도 안 바꿨습니다."
  fi
  if [ -n "${ta:-}" ] && [ "${ta:-}" = "${V_TOKEN:-}" ]; then
    ok "rf-trouble.env 에 **이미 같은 값이 있다** (${#V_TOKEN}자 · 덧붙일 것이 없다 · 🔴 값은 안 찍는다)"
  elif [ -n "${ta:-}" ]; then
    bad "🔴 rf-trouble.env 에 **as.env 와 다른 토큰**이 있다 (${#ta}자 vs ${#V_TOKEN}자)"
    say "      🔴 덮어쓰지 않습니다 — 그 줄을 지우고 다시 돌리거나, 사람이 맞추세요."
    stop "설정을 한 글자도 안 바꿨습니다."
  else
    ok "as.env 에서 토큰을 읽었다 (${#V_TOKEN}자 · 🔴 값은 한 글자도 안 찍는다)"
  fi
  if [ "${#V_TOKEN}" != "$TOKEN_LEN" ]; then
    bad "토큰이 ${#V_TOKEN}자다 — ${TOKEN_LEN}자를 기대했다"
    say "      🔵 48자가 아니어도 **틀린 것은 아닙니다** — 다만 이 판이 전제한 길이와 다릅니다."
    doubt
  fi

  # ── ③ 덧붙인다 — 🔴 **DIFF·DUP 이면 멈추고 안 덮어쓴다**
  say ""
  say "── ③ 덧붙인다 (🔴 값이 다르거나 두 줄 이상이면 **안 덮어쓰고 멈춘다**)"
  say "🔴 **주소는 여기서 안 심습니다** — config.json 의 asApi.baseUrl 이고, 그것은"
  say "   **사람이 먼저 넣습니다**(2026-12-17). 1절이 그 값이 들어 있는지 값으로 쟀습니다."
  say "   🔴 그 주소에는 **/api/v1 을 붙이면 안 됩니다** — 코드가 /api/v1/intakes/ 를 제가"
  say "      붙입니다(tools/intake-lookup.js:24). 재고관리의 AS_API_BASE_URL 과 **모양이 다릅니다**."
  append_env_keys "$TR_ENV" "rf-trouble.env" "$TR_NEW_KEYS" "A/S 통로의 자격(as.env 에서 옮김)" \
    || stop "rf-trouble.env 가 기대한 모습이 아닙니다. **앱도 DB 도 그대로입니다.**"
  # 🔵 **leave.env 는 안 건드린다** — 76번은 거기 두 줄을 심었지만 이 판의 통로는
  #    RF이슈 ↔ A/S 다. 🔴 **절을 안 지웠다** — ④ 가 그 파일의 줄 수를 전후로 맞대
  #    「한 글자도 안 바뀌었다」를 값으로 보인다.

  # ── ④ 손댄 **뒤**를 다시 잰다 — 겉이 아니라 결과
  say ""
  say "── ④ 손댄 **뒤**를 다시 잰다 (🔴 겉이 아니라 결과)"
  TR_LINES1=$(grep -c '^[A-Z_][A-Z0-9_]*=' "$TR_ENV" 2>/dev/null || true)
  LV_LINES1=$(grep -c '^[A-Z_][A-Z0-9_]*=' "$LV_ENV" 2>/dev/null || true)
  TR_DUP1=$(grep -oE '^[A-Z_][A-Z0-9_]*=' "$TR_ENV" 2>/dev/null | sort | uniq -d | wc -l | tr -d ' ')
  LV_DUP1=$(grep -oE '^[A-Z_][A-Z0-9_]*=' "$LV_ENV" 2>/dev/null | sort | uniq -d | wc -l | tr -d ' ')
  printf '      rf-trouble.env — 설정 줄 %s → %s (기대 +0 또는 +1) · 중복 %s → %s (기대 0)\n' \
    "${TR_LINES0:-?}" "${TR_LINES1:-?}" "${TR_DUP0:-?}" "${TR_DUP1:-?}"
  printf '      leave.env      — 설정 줄 %s → %s (🔴 **기대 +0** — 이 판은 안 건드린다) · 중복 %s → %s (기대 0)\n' \
    "${LV_LINES0:-?}" "${LV_LINES1:-?}" "${LV_DUP0:-?}" "${LV_DUP1:-?}"
  if [ "${TR_DUP1:-1}" = "0" ] && [ "${LV_DUP1:-1}" = "0" ]; then
    ok "덧붙인 뒤에도 **중복 키가 0 이다** (아래가 이기는 줄이 안 생겼다)"
  else
    bad "🔴 덧붙인 뒤 중복 키가 생겼다 — rf-trouble ${TR_DUP1:-?} · leave ${LV_DUP1:-?}. **사람이 고치세요**"
    doubt
  fi
  # 🔴🔴 **SSO_ 넷이 그대로인가** — 이 모드가 그 집을 깨뜨리지 않았다는 증거다.
  TRK1=0
  for k in $TR_KEEP_KEYS; do
    n=$(env_count_of "$TR_ENV" "$k")
    v=$(env_val_of "$TR_ENV" "$k")
    [ "${n:-0}" = "1" ] && [ "${#v}" -ge 1 ] && TRK1=$((TRK1+1))
  done
  printf '      SSO_ 넷이 그대로인가: %s/%s (기대 %s)\n' "$TRK1" "$TR_KEEP_KEYS_WANT" "$TR_KEEP_KEYS_WANT"
  if [ "$TRK1" = "$TR_KEEP_KEYS_WANT" ]; then
    ok "🔴 **SSO_ 넷이 그대로다** (이 모드가 RF이슈를 안 깨뜨렸다)"
  else
    bad "🔴🔴 **SSO_ 넷이 ${TRK1}/${TR_KEEP_KEYS_WANT} 다 — 그 집이 502 가 된다.** 즉시 되돌리세요"
    doubt
  fi
  # 🔴 두 파일의 토큰이 **글자까지 같은가** — 다르면 휴가가 401 을 받는다.
  ta=$(env_val_of "$TR_ENV" TRIPS_API_TOKEN)
  tb=$(env_val_of "$LV_ENV" TRIPS_API_TOKEN)
  if [ -n "${ta:-}" ] && [ "$ta" = "$tb" ]; then
    ok "두 파일의 TRIPS_API_TOKEN 이 **글자까지 같다** (${#ta}자 · 🔴 값은 안 찍는다)"
  else
    bad "🔴 두 파일의 토큰이 다르거나 비었다 (${#ta}자 · ${#tb}자) — 휴가가 **401** 을 받는다"
    doubt
  fi
  # 🔴 주소가 **그 값 그대로** 들어갔는가 (비밀이 아니라 찍는다)
  bu=$(env_val_of "$LV_ENV" TRIPS_API_BASE_URL)
  printf '      leave.env 의 TRIPS_API_BASE_URL = [%s] (기대 [%s])\n' "${bu:-없음}" "$TRIPS_BASE_URL"
  [ "${bu:-x}" = "$TRIPS_BASE_URL" ] && ok "주소가 **컨테이너 이름 DNS** 로 들어갔다" \
    || { bad "주소가 [${bu:-없음}] 다 — [$TRIPS_BASE_URL] 을 기대했다"; doubt; }
  # 🔴 주인·모드를 **되읽는다**(「주인과 모드를 둘 다 되읽을 것」)
  for f in "$TR_ENV" "$LV_ENV"; do
    printf '      %s — 주인 %s · 모드 %s (기대 root:root · 600)\n' \
      "$(basename "$f")" "$(stat -c '%U:%G' "$f" 2>/dev/null)" "$(stat -c %a "$f" 2>/dev/null)"
  done

  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s · ✗ %s · ? %s\n' "$PASS" "$FAIL" "$UNK"
  if [ "$FAIL" = 0 ]; then
    printf '%s\n' "✅ 설정 셋이 들어갔습니다. 🔴 **값은 한 글자도 안 찍었습니다.**"
    printf '%s\n' "🔵 **아직 안 듣습니다** — 설정은 **컨테이너가 뜰 때** 읽힙니다. --go 가 띄웁니다."
    printf '%s\n' "🔴 다음: bash $0 --go   (🔵 --portal-name 은 이 판에서 바로 나갑니다)"
    printf '%s\n' "🔴 **되돌리려면 손으로 그 줄을 지우세요** — --rollback 은 설정을 안 되돌립니다:"
    printf '%s\n' "     sed -i '/^AS_API_TOKEN=/d' $TR_ENV"
    printf '%s\n' "🔴🔴 **leave.env 는 이 판이 한 글자도 안 건드렸습니다** — 거기 TRIPS_ 두 줄은"
    printf '%s\n' "     76번이 심은 **지금 쓰이고 있는 값**입니다. 🔴 지우면 휴가가 401 을 받습니다."
  else
    printf '%s\n' "🔴 위 ✗ 를 보세요. 🔴🔴 **SSO_ 넷이 ✗ 면 RF이슈가 502 가 됩니다 — 즉시 되돌리세요.**"
  fi
  printf '%s\n' "────────────────────────────────────────────────────────────"
  exit $([ "$FAIL" = 0 ] && echo 0 || echo 1)
fi

# ══════════════════════════════════════════════════════════════════════
# ── --portal-name : 🔴 **포털 DB 의 한 줄을 고친다**
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **13-leave-client.sh 를 통째로 다시 돌리지 않는다** — 그 UPSERT 가
#      주소·아이콘·차례·requires_grant·available_roles 까지 **그 파일의 값으로
#      되돌린다.** 그 사이 포털 화면에서 누가 고친 것이 있으면 말없이 사라진다
#      (그 파일 21-24줄이 그 경고를 적어 두었다).
#   🔴 **고치기 전 값을 먼저 읽어 보여 주고, 고친 뒤 다시 읽어 맞댄다.**
#   🔵 **그 칸은 비밀이 아니다** — 값을 찍어 사람이 눈으로 본다.
if [ "$MODE" = "--portal-name" ]; then
  step "🔵 **이 판에는 할 일이 없습니다** — 포털 DB 를 한 글자도 안 고칩니다"
  say "🔴 **76번의 모드입니다.** 거기서는 휴가의 이름을 「DSS 휴가 관리」에서"
  say "   「DSS 휴가/외근 관리」로 바꾸느라 포털 DB 의 clients.name 을 고쳤습니다."
  say "🔵 **이 판은 RF 이슈관리 한 집뿐이고 이름이 안 바뀝니다** — 고칠 줄이 없습니다."
  say "🔴 **절을 안 지웠습니다** — 이름을 바꾸는 판이 다시 오면 아래가 그대로 돕니다."
  say "   🔴 그때 PORTAL_CLIENT · PORTAL_NAME_OLD · PORTAL_NAME_NEW 셋을 먼저 고치세요."
  printf '\n%s\n' "🔵 **아무것도 안 바꿨습니다.** 다음은 --go 입니다."
  exit 0
  # ── 🔴 아래는 **안 돈다**(위에서 나간다). 되살릴 때 쓸 몸통이라 지우지 않았다.
  say "🔴 **--go 보다 먼저 돌립니다**(2026-12-02 사용자 결정) — 어긋나 보이는 창이 짧습니다."
  say "🔴🔴 **13-leave-client.sh 를 돌리지 마세요** — UPSERT 가 주소·아이콘·차례·권한까지"
  say "   되돌립니다. 여기서는 **name 과 updated_at 두 칸만** 고칩니다."

  # ── ① 🔴 한글이 psql 까지 글자 그대로 가는가 — **고치기 전에** 잰다
  say ""
  say "── ① 🔴🔴 **한글이 psql 까지 글자 그대로 가는가** (고치기 **전에** 잰다)"
  say "🔴 이 모드가 보내는 SQL 에는 한글이 들어 있습니다. 경계가 깨지면 **엉뚱한 글자가**"
  say "   **저장됩니다** — 그러면 되돌리기도 어렵습니다."
  KOSQL=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select '$PORTAL_NAME_NEW'::text")
  printf '      보낸 [%s] → 받은 [%s]\n' "$PORTAL_NAME_NEW" "${KOSQL:-못 읽음}"
  if [ "${KOSQL:-x}" = "$PORTAL_NAME_NEW" ]; then
    ok "🔴 **한글이 psql 을 글자 그대로 왕복한다** (UPDATE 를 믿을 수 있다)"
  else
    bad "🔴🔴 **한글이 psql 경계에서 달라졌다** — 받은 [${KOSQL:-못 읽음}]"
    say "      🔴 **이대로 UPDATE 하면 엉뚱한 글자가 저장됩니다.** 멈추세요."
    doubt
    stop "DB 를 한 글자도 안 바꿨습니다."
  fi

  # ── ② 🔴 고치기 **전** 값을 읽어 보여 준다
  say ""
  say "── ② 🔴 고치기 **전** 값 (🔵 그 칸은 비밀이 아니다)"
  N0=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  NAME0=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select name from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  printf '      %s 줄 수 %s (기대 1) · 이름 [%s]\n' "$PORTAL_CLIENT" "${N0:-?}" "${NAME0:-못 읽음}"
  pgrows "$PORTAL_BOX" "$PORTAL_DB" "select client_id || ' | ' || name || ' | ' || launcher_url || ' | ' || sort_order from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'" | sed 's/^/        /'
  if [ "${N0:-x}" != "1" ]; then
    bad "그 줄이 ${N0:-?}개다 — 1 을 기대했다. 🔴 **고칠 줄이 없거나 여럿이다**"
    stop "DB 를 한 글자도 안 바꿨습니다."
  fi
  if [ "${NAME0:-x}" = "$PORTAL_NAME_NEW" ]; then
    ok "이미 새 이름이다 ([$PORTAL_NAME_NEW]) — **할 일이 없다**"
    printf '\n%s\n' "✅ 바꿀 것이 없습니다. 다음은 --go 입니다."
    exit 0
  fi
  if [ "${NAME0:-x}" != "$PORTAL_NAME_OLD" ]; then
    hm "지금 이름이 [${NAME0:-못 읽음}] 입니다 — 옛 이름 [$PORTAL_NAME_OLD] 이 아닙니다"
    say "      🔴 **누가 포털 화면에서 따로 고친 것**일 수 있습니다. 그대로 돌리면 **덮어씁니다.**"
    say "      🔵 그래도 바꿀 값은 [$PORTAL_NAME_NEW] 하나이고, 다른 칸은 안 건드립니다."
  fi
  # 🔵 **다른 칸을 적어 둔다** — 고친 뒤 그대로인지 맞댄다(UPSERT 사고를 가르는 자리).
  URL0=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select launcher_url from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  SORT0=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select sort_order::text from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  ROLES0=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select array_to_string(available_roles, ',') from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  GRANT0=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select requires_grant::text from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  CNT0=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE")
  printf '      다른 칸(고친 뒤 그대로여야 한다) — 주소 [%s] · 차례 [%s] · 권한 [%s] · 명단필요 [%s] · clients 전체 %s줄\n' \
    "${URL0:-?}" "${SORT0:-?}" "${ROLES0:-?}" "${GRANT0:-?}" "${CNT0:-?}"

  # ── ③ ✍ 고친다 — **name 과 updated_at 두 칸만**
  say ""
  say "── ③ ✍ **고친다** — name 과 updated_at **두 칸만**"
  "$DOCKER" exec "$PORTAL_BOX" sh -c "psql -U \"\$POSTGRES_USER\" -d $PORTAL_DB -v ON_ERROR_STOP=1 -c \"update $PORTAL_TABLE set name = '$PORTAL_NAME_NEW', updated_at = now() where client_id = '$PORTAL_CLIENT'\"" </dev/null 2>&1 | sed 's/^/      /'
  RC=${PIPESTATUS[0]}
  say "(종료 코드 ${RC:-?} — 기대 0)"
  if [ "${RC:-1}" != "0" ]; then
    bad "UPDATE 가 0 이 아니다 (${RC:-?})"
    stop "사람이 보세요. 위 글에 까닭이 있습니다."
  fi

  # ── ④ 🔴 고친 뒤 **다시 읽어 맞댄다** — 겉이 아니라 결과
  say ""
  say "── ④ 🔴 고친 뒤 **다시 읽어 맞댄다** (겉이 아니라 결과)"
  NAME1=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select name from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  URL1=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select launcher_url from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  SORT1=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select sort_order::text from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  ROLES1=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select array_to_string(available_roles, ',') from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  GRANT1=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select requires_grant::text from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  CNT1=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE")
  printf '      이름 [%s] → [%s] (기대 [%s])\n' "${NAME0:-?}" "${NAME1:-?}" "$PORTAL_NAME_NEW"
  printf '      주소 [%s] → [%s] · 차례 [%s] → [%s]\n' "${URL0:-?}" "${URL1:-?}" "${SORT0:-?}" "${SORT1:-?}"
  printf '      권한 [%s] → [%s] · 명단필요 [%s] → [%s] · clients 전체 %s → %s줄\n' \
    "${ROLES0:-?}" "${ROLES1:-?}" "${GRANT0:-?}" "${GRANT1:-?}" "${CNT0:-?}" "${CNT1:-?}"
  pgrows "$PORTAL_BOX" "$PORTAL_DB" "select client_id || ' | ' || name from $PORTAL_TABLE order by sort_order, client_id" | sed 's/^/        /'
  if [ "${NAME1:-x}" = "$PORTAL_NAME_NEW" ]; then
    ok "🟢 **이름이 새 이름이 됐다** ([$PORTAL_NAME_NEW])"
  else
    bad "이름이 [${NAME1:-못 읽음}] 다 — [$PORTAL_NAME_NEW] 을 기대했다"
    doubt
  fi
  # 🔴🔴 **다른 칸이 그대로인가** — UPSERT 사고를 가르는 자리다.
  SAME=0
  [ "${URL1:-x}" = "${URL0:-y}" ] && SAME=$((SAME+1)) || bad "🔴 launcher_url 이 달라졌다 — 이 모드가 건드릴 칸이 아니다"
  [ "${SORT1:-x}" = "${SORT0:-y}" ] && SAME=$((SAME+1)) || bad "🔴 sort_order 가 달라졌다"
  [ "${ROLES1:-x}" = "${ROLES0:-y}" ] && SAME=$((SAME+1)) || bad "🔴 available_roles 가 달라졌다"
  [ "${GRANT1:-x}" = "${GRANT0:-y}" ] && SAME=$((SAME+1)) || bad "🔴 requires_grant 가 달라졌다"
  [ "${CNT1:-x}" = "${CNT0:-y}" ] && SAME=$((SAME+1)) || bad "🔴 clients 의 줄 수가 달라졌다 — 줄이 늘거나 줄었다"
  printf '      그대로인 칸 %s / 5 (기대 5)\n' "$SAME"
  if [ "$SAME" = "5" ]; then
    ok "🔴 **다른 칸 다섯이 전부 그대로다** (13-leave-client.sh 의 UPSERT 사고가 안 났다)"
  else
    bad "그대로인 칸이 ${SAME}/5 다 — 🔴 **이 모드가 건드리면 안 되는 칸을 건드렸다**"
    doubt
  fi

  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s · ✗ %s · ? %s\n' "$PASS" "$FAIL" "$UNK"
  if [ "$FAIL" = 0 ]; then
    printf '%s\n' "✅ 포털 DB 의 이름 한 줄이 바뀌었습니다."
    printf '%s\n' "🔵 **앱을 안 내려도 바뀝니다** — 런처와 메뉴바가 그 칸을 읽습니다."
    printf '%s\n' "🔴 다음: bash $0 --go   ⏱ 앱 **하나** (🔵 포털은 이 판에 없습니다)"
    printf '%s\n' "🔴 **되돌리려면 손으로** — --rollback 은 이 줄을 안 되돌립니다:"
    printf '%s\n' "     $DOCKER exec $PORTAL_BOX sh -c 'psql -U \"\$POSTGRES_USER\" -d $PORTAL_DB -c \"update $PORTAL_TABLE set name = '\\''$PORTAL_NAME_OLD'\\'' where client_id = '\\''$PORTAL_CLIENT'\\''\"'"
  else
    printf '%s\n' "🔴 위 ✗ 를 보세요."
  fi
  printf '%s\n' "────────────────────────────────────────────────────────────"
  exit $([ "$FAIL" = 0 ] && echo 0 || echo 1)
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 이미지 안을 재는 길 (--preload 가 쓴다) ═══════════════════════════
# ══════════════════════════════════════════════════════════════════════
#   🔴 **세 갈래다**: Next 앱(**번들**) · RF이슈 앱(🔴 **날소스**) · 도구(소스 그대로).
#   🔴🔴 **drizzle 의 기대값이 A/S 와 정반대다** — A/S 도구는 **0장**이어야 했고
#      이 셋은 **5·4·11장**이어야 한다. 한 잣대로 뭉뚱그리면 가짜 ✗ 가 난다.
bundle_count() { # 1 태그 2 글자 → "server static"
  "$DOCKER" run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s %s\n" "$(grep -rlF "$M" /app/.next/server 2>/dev/null | wc -l)" "$(grep -rlF "$M" /app/.next/static 2>/dev/null | wc -l)"' </dev/null 2>/dev/null | tr -d '\r'
}
# 🔵 **RF이슈 전용** — 그 이미지는 날소스라 /app 을 통째로 센다.
raw_count() { # 1 태그 2 글자 → "파일수 0"
  "$DOCKER" run --rm -e M="$2" --entrypoint sh "$1" -c \
    'printf "%s 0\n" "$(grep -rlF "$M" /app/server.js /app/tools /app/public 2>/dev/null | wc -l)"' </dev/null 2>/dev/null | tr -d '\r'
}
# 🔴 갈래에 따라 「있어야 한다」와 「없어야 한다」가 뒤집힌다.
mark_in_image() { # 1 태그 2 갈래(-|raw) 3 kind 4 글자 5 사람이 읽을 말
  local v s t sum
  if [ "$2" = "raw" ]; then v=$(raw_count "$1" "$4"); else v=$(bundle_count "$1" "$4"); fi
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  if ! isnum "${s:-}" || ! isnum "${t:-}"; then
    printf '        [%s] — 못 읽었다 (받은 값 [%s])\n' "$4" "${v:-}"
    bad "$5 — **못 쟀다**"
    return
  fi
  sum=$((s + t))
  if [ "$2" = "raw" ]; then printf '        [%s] — /app 안 %s개 (날소스)\n' "$4" "$s"
  else printf '        [%s] — server %s개 · static %s개 (합 %s)\n' "$4" "$s" "$t" "$sum"; fi
  case "$3" in
    gone)
      if [ "$sum" = "0" ]; then ok "$5 — **없다**(옛 이름이 사라졌다)"
      else
        bad "$5 — **아직 ${sum}개 있다.** 이름이 덜 바뀐 판이다"
        say "      🔵 **@dss/ui 에는 그 글자가 없습니다**[실측 2026-12-02 · 주석 둘뿐] —"
        say "         그러니 그 수는 **이 집의 코드**에서 온 것입니다."
      fi ;;
    *)
      if [ "$sum" -ge 1 ]; then ok "$5"
      else
        bad "$5 — **없다.** 올리지 마세요"
        say "      🔵 **검사 자신을 먼저 의심하세요.** 🔴 **이 파일의 표식은 번들에서 한 번도**"
        say "         **안 세어 봤습니다** — 89-build.sh 가 굽기 전에 쓰였고 **--preload 가 처음** 셉니다."
        say "      🔴 **그 글자가 한글이면 1-ㅂ 절부터 보세요** — ASCII 표식(tripsFeed ·"
        say "         TRIPS_FEED_PATH · \"unreachable\")이 ✓ 인데 **한글만 0** 이면 **검사 탓**입니다."
        say "      🔴 **포털은 번들에 1건뿐입니다**(kinds.ts:101) — 나머지 37 은 주석·시험이라"
        say "         지워집니다. 그 집의 진짜 판정은 **도구 이미지**가 합니다."
        say "      🔴 **코드 줄에서 따온 글자는 번들에 안 남습니다** — 지역 이름은 minify 가"
        say "         갈아 치우고 export 이름은 웹팩이 줄입니다(71번의 그 실물)."
      fi ;;
  esac
}
mark_note() { # 1 태그 2 갈래 3 글자 4 말
  local v s t
  if [ "$2" = "raw" ]; then v=$(raw_count "$1" "$3"); else v=$(bundle_count "$1" "$3"); fi
  s=$(printf '%s' "$v" | awk '{print $1}'); t=$(printf '%s' "$v" | awk '{print $2}')
  printf '        [%s] — %s / %s (🔵 **판정에 안 씀** — %s)\n' "$3" "${s:-?}" "${t:-?}" "$4"
}
# 🔴 목록 하나를 이미지 안에서 한 장씩 묻는다 — **없는 경로 하나를 함께** 묻는다.
#    🔴 set -f 로 글롭을 끈다. **휴가 목록에는 괄호가 든 경로가 둘 있다.**
ask_files() { # 1 태그 2 목록 3 기대 수 4 말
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
key_files() { # 1 열쇠
  case "$1" in
    trouble)           printf '%s' "$TROUBLE_KEY_FILES" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES" ;;
    improvementstools) printf '%s' "$IMP_KEY_FILES" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES" ;;
  esac
}
key_files_want() { # 1 열쇠
  case "$1" in
    trouble)           printf '%s' "$TROUBLE_KEY_FILES_WANT" ;;
    leavetools)        printf '%s' "$LEAVE_KEY_FILES_WANT" ;;
    improvementstools) printf '%s' "$IMP_KEY_FILES_WANT" ;;
    authtools)         printf '%s' "$AUTH_KEY_FILES_WANT" ;;
  esac
}

preload_inside() {
  step "🔎 들여온 이미지 **안**을 센다 — 겉이 아니라 결과"
  say "🔴 「실었다」와 「쓸 만한 이미지다」는 다른 말입니다."
  say "🔵 **75번은 앱 1 · 도구 1 이었습니다** — 🔴 **이번이 그 고리가 일하는 판입니다**"
  say "   (앱 4 · 도구 3). 고리가 한 바퀴만 돌면 끝의 단언에서 바로 드러납니다."
  PRE_APP_SEEN=0; PRE_TOOL_SEEN=0
  # ── 앱 넷
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); NEW=$(field "$r" 4); NAME=$(field "$r" 8)
    PRE_APP_SEEN=$((PRE_APP_SEEN+1))
    if [ "$K" = "trouble" ]; then KIND=raw; else KIND=-; fi
    printf '\n    ── %s  %s (앱 · %s)\n' "$NAME" "$NEW" "$([ "$KIND" = raw ] && printf '🔴 **날소스**' || printf '**번들**')"
    if ! "$DOCKER" image inspect "$NEW" >/dev/null 2>&1; then bad "$NAME — $NEW 가 안 실렸다"; continue; fi
    v=$(dock "$NEW" -c "test -f /app/server.js && echo yes || echo no")
    printf '        /app/server.js: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME 의 server.js 가 있다" \
      || bad "$NAME 에 /app/server.js 가 없다 — **엉뚱한 것을 구웠다**"
    if [ "$KIND" = "raw" ]; then
      # 🔴 **package.json 이 없어야 한다** — 그것이 이 집의 생김새다(도구가 없는 까닭).
      v=$(dock "$NEW" -c "test -f /app/package.json && echo yes || echo no")
      printf '        /app/package.json: %s (🔴 **기대 no** — 외부 패키지가 0개인 집이다)\n' "${v:-못 읽음}"
      [ "${v:-}" = "no" ] && ok "$NAME 에 package.json 이 없다 (도구 이미지가 없는 까닭 — 전제 그대로)" \
        || bad "$NAME 에 package.json 이 **있다** — 이 집의 전제가 바뀌었다. 사람이 보세요"
      v=$(dock "$NEW" -c "ls -1 /app/tools 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
      printf '        /app/tools 안 파일: %s개 (기대 30 이상)\n' "${v:-?}"
      if isnum "${v:-}" && [ "${v:-0}" -ge 30 ]; then ok "$NAME 의 tools/ 가 통째로 담겼다 (${v}개)"
      else bad "$NAME 의 tools/ 가 ${v:-?}개다 — .dockerignore 가 막았거나 COPY 가 어긋났다"; fi
      # 🔴🔴 **data/ 가 이미지에 들어가면 안 된다** — 운영에서는 볼륨이 붙는다.
      v=$(dock "$NEW" -c "ls -1 /app/data 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
      printf '        /app/data 안 파일: %s개 (🔴 **기대 0** — 운영에서는 볼륨이 붙는다)\n' "${v:-?}"
      if isnum "${v:-}" && [ "${v:-1}" = "0" ]; then
        ok "$NAME 의 data/ 가 비어 있다 (볼륨이 정본이다)"
        say "      🟢 **운영의 그 볼륨은 이 배포가 안 덮습니다**(/volume1/dss/rf-trouble-data) —"
        say "         🔴 trips.json 과 .session-secret 이 거기 있습니다. 그 폴더가 사라지면"
        say "         **로그인한 사람이 한꺼번에 풀립니다.**"
      else bad "$NAME 의 /app/data 에 ${v:-?}개가 들어 있다 — 업무 자료가 구워졌다. 올리지 마세요"; fi
    fi
    # 🔴🔴 **public/ 의 기대값이 집마다 다르다** — 휴가·개선요청은 **비어 보이는 것이 정상**이다.
    PR=$(row_by_key "$PUBLIC_WANT" "$K"); PW=$(field "$PR" 2); PNW=$(field "$PR" 3); PMIN=$(field "$PR" 4)
    v=$(dock "$NEW" -c 'if [ -d /app/public ]; then printf "yes %s\n" "$(ls -1 /app/public 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    pst=$(printf '%s' "$v" | awk '{print $1}'); pn=$(printf '%s' "$v" | awk '{print $2}')
    printf '        /app/public: %s (파일 %s개 · 기대 %s · 참고 %s개 · 판정 최솟값 %s)\n' \
      "${pst:-못 읽음}" "${pn:-?}" "${PW:-?}" "${PNW:-?}" "${PMIN:-?}"
    if [ "${pst:-}" != "${PW:-}" ]; then
      bad "$NAME 의 /app/public 이 ${pst:-못 읽음} 다 — ${PW:-?} 를 기대했다"
      say "      🔵 없으면 정적 파일이 404 가 되고 COPY 가 멈춘 것입니다."
    elif [ "${pn:-0}" -ge "${PMIN:-1}" ] 2>/dev/null; then
      if [ "${PMIN:-1}" = "0" ]; then
        ok "$NAME public/ 폴더가 있다 (${pn}개 — 🔵 **이 집은 비어 보이는 것이 정상**이다)"
        say "      🔵 .gitkeep 한 장뿐이고 ls -1 은 숨은 파일을 안 셉니다 — 포털의 6개를"
        say "         여기 들이대면 **가짜 ✗** 가 납니다(69-deploy.sh 의 그 자리)."
      else
        ok "$NAME public/ 이 담겼다 (${pn}개 · 참고 ${PNW:-?}개)"
      fi
    else
      bad "$NAME public/ 은 있는데 파일이 ${pn:-?}개다 — ${PMIN:-1}개 이상(참고 ${PNW:-?})을 기대했다"
    fi
    # 🔴 표식 — 그 집 몫만 고리로 돈다.
    MKRAN=0
    MW=$(field "$(row_by_key "$MARKS_JUDGE" "$K")" 2)
    while IFS='|' read -r R KD M N; do
      [ -n "${R:-}" ] || continue
      [ "$R" = "$K" ] || continue
      case "$KD" in
        feature) MKRAN=$((MKRAN+1)); mark_in_image "$NEW" "$KIND" feature "$M" "$NAME 에 **이번 판의 글자**가 있다 ($N)" ;;
        gone)    MKRAN=$((MKRAN+1)); mark_in_image "$NEW" "$KIND" gone    "$M" "$NAME 에서 **옛 이름이 사라졌다** ($N)" ;;
        keep)    MKRAN=$((MKRAN+1)); mark_in_image "$NEW" "$KIND" keep    "$M" "$NAME 에 **지난 판이 올린 글자**가 그대로 있다 ($N)" ;;
        side)    mark_note "$NEW" "$KIND" "$M" "$N" ;;
      esac
    done <<ENDBM
$(rows_of "$APPMARKS")
ENDBM
    printf '        이 집에서 **판정에 쓴 표식** %s개 (기대 %s)\n' "$MKRAN" "${MW:-?}"
    if [ "$MKRAN" = "${MW:-x}" ]; then
      ok "$NAME 표식 ${MW}개를 다 돌았다 (표본이 비지 않았다)"
    else
      bad "$NAME 표식을 ${MKRAN}개만 돌았다 — ${MW:-?}개를 기대했다. APPMARKS 표가 깨졌다"
    fi
    # 🔵 RF이슈는 **날소스**라 핵심 파일도 앱 이미지에서 묻는다(도구가 없다).
    if [ "$KIND" = "raw" ]; then
      ask_files "$NEW" "$(key_files "$K")" "$(key_files_want "$K")" "$NAME 의 핵심 파일"
      say "      🔵 **이 집은 minify 가 없습니다** — 소스에서 센 수와 이미지에서 센 수가"
      say "         **같아야** 합니다(89-build.sh 5-ㅂ 의 수와 맞대 보세요)."
    fi
  done <<ENDPRE1
$(rows_of "$SITES")
ENDPRE1
  # ── 도구 셋
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); NEW=$(field "$r" 3); NAME=$(field "$r" 6)
    RK=$(repo_key_of "$K")
    PRE_TOOL_SEEN=$((PRE_TOOL_SEEN+1))
    printf '\n    ── %s  %s (도구 · **소스가 글자 그대로**)\n' "$NAME" "$NEW"
    if ! "$DOCKER" image inspect "$NEW" >/dev/null 2>&1; then bad "$NAME — $NEW 가 안 실렸다"; continue; fi
    v=$(dock "$NEW" -c "test -f /app/package.json && echo yes || echo no")
    printf '        /app/package.json: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME tools 스테이지가 맞다" \
      || bad "$NAME 에 /app/package.json 이 없다 — **runner 를 구웠다**(--target tools 를 빠뜨렸다)"
    v=$(dock "$NEW" -c "test -d /app/node_modules/drizzle-kit && echo yes || echo no")
    printf '        /app/node_modules/drizzle-kit: %s (기대 yes)\n' "${v:-못 읽음}"
    [ "${v:-}" = "yes" ] && ok "$NAME 에 drizzle-kit 이 있다 (db:migrate 가 이것으로 돈다)" \
      || bad "$NAME 에 drizzle-kit 이 없다 — db:migrate 가 그 자리에서 죽는다"
    # 🔴🔴 **drizzle 안 .sql 수 — A/S 와 정반대다.**
    W=$(field "$(row_by_key "$MIGS" "$RK")" 9)
    v=$(dock "$NEW" -c "ls /app/drizzle/*.sql 2>/dev/null | wc -l"); v=$(printf '%s' "$v" | tr -d ' ')
    j=$(dock "$NEW" -c "grep -o '\"idx\"' /app/drizzle/meta/_journal.json 2>/dev/null | wc -l"); j=$(printf '%s' "$j" | tr -d ' ')
    printf '        /app/drizzle 안 .sql: %s장 · idx %s개 (기대 %s · %s — 🔴 **이미지가 정본이다**)\n' "${v:-?}" "${j:-?}" "${W:-?}" "${W:-?}"
    if [ "${v:-x}" = "${W:-y}" ] && [ "${j:-x}" = "${W:-y}" ]; then
      ok "$NAME 의 마이그레이션 ${W}장이 **이미지 안에** 구워졌다 (목록도 ${W}개다)"
      say "      🔴 **A/S 는 여기가 0장이어야 했습니다**(볼륨이 정본) — 한 잣대로 뭉뚱그리면"
      say "         둘 중 하나가 반드시 **가짜 ✗** 입니다(69-deploy.sh 의 그 경고)."
    else
      bad "$NAME 의 .sql 이 ${v:-?}장 · idx ${j:-?}개다 — ${W:-?} 를 기대했다"
      say "      🔴 .dockerignore 가 drizzle/ 을 막으면 **빈 폴더가 담기고** 적용이 0건으로"
      say "         조용히 끝납니다. 🔴 수가 다르면 **옛 소스를 구운 것**입니다."
    fi
    # 🔴 도구 표식 — 이 이미지 몫만 고리로 돈다.
    TMRAN=0
    TMW=$(field "$(row_by_key "$TOOLMARKS_PER" "$K")" 2)
    while IFS='|' read -r TK TMK TMF TMNOW; do
      [ -n "${TK:-}" ] || continue
      [ "$TK" = "$K" ] || continue
      TMRAN=$((TMRAN+1))
      v=$("$DOCKER" run --rm -e M="$TMK" -e F="$TMF" --entrypoint sh "$NEW" -c \
        'p="/app/$F"; if [ -f "$p" ]; then printf "hit %s\n" "$(grep -cF -- "$M" "$p")"; else printf "missing 0\n"; fi' </dev/null 2>/dev/null | tr -d '\r')
      tst=$(printf '%s' "$v" | awk '{print $1}'); tn=$(printf '%s' "$v" | awk '{print $2}')
      printf '        도구 표식 [%s] in %s — 파일 %s · 그 글자 %s줄 (기대 hit · %s)\n' \
        "$TMK" "$TMF" "${tst:-못 읽음}" "${tn:-?}" "${TMNOW:-1}"
      if [ "${tst:-}" = "hit" ] && [ "${tn:-0}" -ge 1 ] 2>/dev/null; then
        ok "$NAME — **그 갈래의 코드가 담겼다** (${tn}줄)"
        [ "${tn}" = "${TMNOW:-1}" ] || hm "그 글자가 ${tn}줄입니다 — ${TMNOW:-1} 을 기대했습니다. 사람이 보세요"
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
    printf '        이 이미지에서 돈 도구 표식 %s개 (기대 %s)\n' "$TMRAN" "${TMW:-?}"
    if [ "$TMRAN" = "${TMW:-x}" ]; then
      ok "도구 표식 ${TMW}개를 다 돌았다"
      if [ "$K" = "authtools" ]; then
        say "      🔴🔴 **포털은 여기가 진짜 판정 자리입니다** — 번들에는 1건뿐이지만"
        say "         도구에는 38건이 글자 그대로 있습니다. 🔵 **런타임 리터럴이 든 kinds.ts 와**"
        say "         **주석만 든 sources.ts 를 둘 다** 물었습니다(한쪽만 재면 「주석만 바뀐"
        say "         판」과 못 가릅니다)."
      fi
    else
      bad "도구 표식을 ${TMRAN}개만 돌았다 — ${TMW:-?}개를 기대했다. **한 자리가 아무 검사도 안 받았다**"
    fi
    ask_files "$NEW" "$(key_files "$K")" "$(key_files_want "$K")" "$NAME 의 핵심 파일"
    # 🔴🔴 **vendor 기대값이 집마다 정반대다.**
    v=$(dock "$NEW" -c 'if [ -d /app/vendor/dss-ui/src ]; then printf "yes %s\n" "$(ls -1 /app/vendor/dss-ui/src 2>/dev/null | wc -l)"; else printf "no 0\n"; fi')
    vst=$(printf '%s' "$v" | awk '{print $1}'); vn=$(printf '%s' "$v" | awk '{print $2}')
    case "$K" in
      leavetools)
        printf '        /app/vendor/dss-ui/src: %s (파일 %s개 · 🔴 **휴가 도구는 담아야 한다**)\n' "${vst:-못 읽음}" "${vn:-?}"
        if [ "${vst:-}" = "yes" ] && [ "${vn:-0}" -ge 1 ] 2>/dev/null; then
          ok "휴가 도구에 @dss/ui 가 담겼다 (src 가 그것을 import 한다)"
        else
          bad "휴가 도구에 vendor/dss-ui 가 **없다** — Cannot find module 이 난다"
        fi ;;
      *)
        printf '        /app/vendor/dss-ui/src: %s (🔴 **이 집은 없는 것이 정상이다**)\n' "${vst:-못 읽음}"
        if [ "${vst:-}" = "no" ]; then
          ok "$NAME 은 vendor 를 안 담았다 (그 도구가 타는 길에 @dss/ui 가 없다[실측])"
        else
          hm "$NAME 에 vendor 가 담겼다 — 이 집 Dockerfile 에는 그 COPY 가 없습니다. 사람이 보세요"
        fi ;;
    esac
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
# ── 5. --preload : tar **하나**을 들여놓는다 ─────────────────────────────
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--preload" ]; then
  step "5. --preload — tar **하나**을 싣는다 (🔴 **아직 안 갈아 끼운다**)"
  say "🔵 쓰는 것: NAS 의 도커 이미지 저장소뿐입니다. compose 도 DB 도 설정도 안 건드립니다."
  say "🔵 **이번 판에는 풀 묶음도 옮길 양식도 없습니다** — 이번 범위에 A/S 가 없습니다."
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
  printf '\n%s\n' "✅ 일곱을 다 실었고 안도 온전합니다. **아직 아무것도 안 갈아 끼웠습니다.**"
  printf '%s\n' "   다음: --check 로 다시 재고 → --migrate → --env-keys → --portal-name → --go"
  printf '%s\n' "   🔵 **--migrate 는 DB 를 한 글자도 안 바꿉니다** — 도구 태그 셋을 갈고"
  printf '%s\n' "      db:migrate 가 **import 까지 가는지**만 잽니다(올릴 것이 0건입니다)."
  exit 0
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 덤프 · compose 사본 ═══════════════════════════════════════════════
# ══════════════════════════════════════════════════════════════════════
#   🔴 **셋이 뜬다**(올라가는 집의 DB 셋). 🔵 **이번 판은 DB 를 안 바꾼다** —
#      🔴 **그래도 덤프를 뜬다**: db:migrate 가 「대기 0건이 아니다」로 나오는 날이
#      있을 수 있고(우리가 모르는 .sql 이 이미지에 들어간 경우) 그때 되돌릴 길이다.
#      🔴 **덤프를 빼면 「DB 를 안 바꾸는 판」마다 빠지고, 바꾸는 판에서 그 줄을
#         되살리는 것을 누가 잊는다.**
#   🔵 **RF이슈는 덤프가 없다** — DB 가 없는 집이다. 🔴 대신 그 집의 되돌릴 길은
#      **볼륨**(/volume1/dss/rf-trouble-data)이고 이 배포가 **한 글자도 안 건드린다.**
DUMPS='
dss-pg-app|dss_leave|휴가외근관리
dss-pg-app|dss_improvements|개선요청
dss-pg-auth|dss_auth|통합로그인포털
'
DUMPS_WANT=3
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
  ok "되돌릴 길이 있다 (🔵 이번 판은 DB 를 안 바꾸지만 **그 자리를 빼지 않았다**)"
  return 0
}
backup_compose() {
  mkdir -p "$D/backups" 2>/dev/null
  if cp -a "$CF" "$BK"; then ok "compose 사본을 떴다 — $BK"
  else stop "compose 사본을 못 떴습니다 — **아무것도 안 바꿨습니다.**"; fi
}

# ══════════════════════════════════════════════════════════════════════
# ── 6. --migrate : 🔵 **DB 는 한 글자도 안 바뀐다** · 도구 셋을 간다 ──
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--migrate" ]; then
  step "6. --migrate — 🔵 **DB 가 안 바뀐다**(0건) · 🔴 **도구 셋을 간다**"
  say "🔴 **이 모드를 도는 까닭 셋:**"
  say "     ① 덤프 셋 (되돌릴 길 — DB 를 안 바꿔도 뜹니다)"
  say "     ② **도구 태그 셋을 간다** ← 🔴 **이것이 이번 판에 이 모드를 도는 까닭입니다**"
  say "     ③ 새 도구가 **끝까지 도는가**(import 가 닫혔는가)를 값으로 받는다"
  say "🔴 **모드 이름을 --tools 로 안 바꿨습니다**(66번의 되돌림) — 모드 이름이 판마다"
  say "   바뀌면 차례를 외우는 사람이 틀립니다."
  say "🔴 **도구 태그를 안 갈면** 운영의 도구가 **옛 몸통**으로 돕니다 — 포털의"
  say "   check:notify 는 merge.ts 를, 휴가의 seed:ranks 는 scripts/ 를 그 안에서 읽습니다."
  say "🔵 **RF이슈는 도구가 없습니다** — 부를 npm 명령이 하나도 없습니다."
  if [ "$DBPHASE" = "DONE" ] && [ "$PHASE_TOOL_NEW" = "$TOOLS_WANT" ]; then
    ok "DB 가 이미 기대값이고 도구 셋도 새 판이다 — 바꿀 것이 없다"
    printf '\n%s\n' "✅ 할 일이 없습니다. 다음은 --env-keys 입니다."
    exit 0
  fi

  say ""
  say "── 6-ㄱ. 🔵 되돌릴 길부터 만든다 — **덤프 셋**"
  if ! make_dump; then stop "덤프를 못 떴습니다 — **아무것도 안 바꿨습니다.** 되돌릴 길부터 만드세요."; fi

  say ""
  say "── 6-ㄴ. compose 사본"
  backup_compose

  say ""
  say "── 6-ㄷ. 🔴 **도구 태그 셋을 간다**"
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
  say "── 6-ㄹ. 🔴🔴 **새 도구가 끝까지 도는가** — db:migrate 를 값으로 받는다"
  say "🔴🔴 **db:preflight 가 없습니다** — 그 명령은 **A/S 전용**입니다(이 세 집의"
  say "   package.json 에는 그 줄이 없습니다[실측 2026-12-02])."
  say "🔴 **그 자리를 db:migrate 로 메웠습니다** — 🔴 **다만 아무 때나 안 돌립니다:**"
  say "     · **도구 이미지 안 .sql 수 == 운영 DB 의 수** 일 때만 돌립니다."
  say "       그때는 **틀림없이 0건**이고, 돌려도 DB 가 한 글자도 안 바뀝니다."
  say "     · 수가 다르면 **안 돌립니다** — 그때 돌리면 **우리가 모르는 .sql 이 적용됩니다.**"
  say "🔴 여기서 **Cannot find module** 이 보이면 도구 이미지에 담긴 것이 모자랍니다."
  MIG_RAN=0; MIG_SEEN2=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    K=$(field "$r" 1); BOX=$(field "$r" 2); DB=$(field "$r" 3)
    AFT=$(field "$r" 5); CMDN=$(field "$r" 6); NAME=$(field "$r" 8); IMGSQL=$(field "$r" 9)
    tr2=$(row_by_key "$TOOLS" "${K}tools"); SVC=$(field "$tr2" 2); TAG=$(field "$tr2" 3)
    MIG_SEEN2=$((MIG_SEEN2+1))
    printf '\n    ── %s (%s · %s)\n' "$NAME" "$DB" "$SVC"
    if [ -z "${SVC:-}" ]; then
      bad "$NAME — TOOLS 표에서 ${K}tools 의 서비스 이름을 못 꺼냈다. 표가 깨졌다"
      stop "DB 는 한 글자도 안 바꿨습니다."
    fi
    # 🔴 ① **DB 의 수**와 **이미지 안 .sql 수**를 둘 다 잰다.
    v=$(mig_count "$BOX" "$DB")
    n=$(dock "$TAG" -c "ls /app/drizzle/*.sql 2>/dev/null | wc -l"); n=$(printf '%s' "$n" | tr -d ' ')
    printf '      운영 DB %s건 (기대 %s) · 새 도구 이미지 안 .sql %s장 (기대 %s)\n' \
      "${v:-못 읽음}" "$AFT" "${n:-?}" "$IMGSQL"
    if [ "${v:-x}" != "$AFT" ]; then
      bad "$NAME 의 DB 가 ${v:-?} 다 — $AFT 를 기대했다. **돌리지 않습니다**"
      say "      🔴 **이 배포와 무관한 다른 사고**입니다. 멈추고 사람이 보세요. 덤프: $BKDB"
      stop "DB 는 한 글자도 안 바꿨습니다."
    fi
    if [ "${n:-x}" != "$IMGSQL" ]; then
      bad "$NAME 의 도구 이미지 안 .sql 이 ${n:-?}장이다 — ${IMGSQL}장을 기대했다. **돌리지 않습니다**"
      say "      🔴 **그 수가 DB 보다 많으면 돌리는 순간 우리가 모르는 .sql 이 적용됩니다.**"
      say "      🔵 도구 줄은 이미 갈았습니다. 되돌리려면 compose 사본: $BK"
      stop "DB 는 한 글자도 안 바꿨습니다. 앱도 안 건드렸습니다."
    fi
    if [ "${v:-x}" != "${n:-y}" ]; then
      bad "$NAME 의 DB(${v}) 와 이미지(${n}) 가 다르다 — **돌리지 않습니다**"
      stop "DB 는 한 글자도 안 바꿨습니다."
    fi
    ok "$NAME — DB ${v}건 == 이미지 ${n}장 (🔵 **올릴 것이 0건임이 값으로 확인됐다**)"
    # 🔴 ② 그때만 돌린다 — **import 가 닫혔는가**를 재는 자리다.
    dct run --rm "$SVC" npm run "$CMDN" 2>&1 | sed 's/^/      /'
    RC=${PIPESTATUS[0]}
    say "(종료 코드 ${RC:-?} — 기대 0)"
    if [ "${RC:-1}" = "0" ]; then
      ok "$NAME 의 새 도구가 $CMDN 를 **끝까지 돌았다** (import 가 닫혀 있다)"
    else
      bad "$NAME 의 $CMDN 가 0 이 아니다 (${RC:-?})"
      say "      🔴 **Cannot find module 이 보이면** 도구 이미지에 담긴 것이 모자랍니다"
      say "         (휴가는 vendor/dss-ui 를 **담아야** 하고 포털·개선요청은 **안 담습니다**)."
      say "      🔵 **도구 줄은 이미 갈았습니다.** 되돌리려면 compose 사본: $BK"
      stop "앱은 한 줄도 안 건드렸습니다. 덤프: $BKDB"
    fi
    # 🔴 ③ **수를 다시 센다** — 「종료 코드 0」만으로 끝내지 않는다.
    v=$(mig_count "$BOX" "$DB")
    if [ "${v:-x}" = "$AFT" ]; then
      MIG_RAN=$((MIG_RAN+1)); ok "$NAME 가 **$AFT 그대로다** (🔵 DB 가 한 글자도 안 바뀌었다)"
    else
      bad "$NAME 가 ${v:-?} 다 — $AFT 를 기대했다. 🔴🔴 **DB 가 바뀌었다**"
      doubt
      stop "덤프: $BKDB · 앱은 한 줄도 안 건드렸습니다."
    fi
  done <<ENDMIGRUN
$(rows_of "$MIGS")
ENDMIGRUN
  printf '\n  돈 집 %s / %s (본 줄 %s)\n' "$MIG_RAN" "$MIGS_WANT" "$MIG_SEEN2"
  [ "$MIG_SEEN2" = "$MIGS_WANT" ] && ok "집 ${MIGS_WANT}곳을 다 봤다" \
    || bad "집을 ${MIG_SEEN2}곳만 봤다 — MIGS 표가 깨졌다"
  if [ "$MIG_RAN" != "$MIGS_WANT" ]; then stop "다 못 돌았습니다. 덤프: $BKDB"; fi

  say ""
  say "── 6-ㅁ. 🔴 **안 바뀌어야 하는 일곱 집** — 다시 센다"
  say "🔴 이 모드는 **올라가는 집에만** 썼습니다. 나머지 셋(A/S 포함)이 그대로인지 봅니다."
  POSTK_SEEN=0; POSTK_OK=0
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    BOX=$(field "$r" 2); DB=$(field "$r" 3); WANT=$(field "$r" 4); NAME=$(field "$r" 5)
    POSTK_SEEN=$((POSTK_SEEN+1))
    v=$(mig_count "$BOX" "$DB")
    printf '      %-14s %-18s 지금 %-5s (기대 %s)\n' "$NAME" "$DB" "${v:-못 읽음}" "$WANT"
    if [ "${v:-x}" = "$WANT" ]; then POSTK_OK=$((POSTK_OK+1))
    else bad "$NAME 가 ${v:-?} 다 — $WANT 를 기대했다. **멈추고 알릴 것**"; fi
  done <<ENDPOSTK
$(rows_of "$MIGS_KEEP")
ENDPOSTK
  [ "$POSTK_SEEN" = "$MIGS_KEEP_WANT" ] && [ "$POSTK_OK" = "$MIGS_KEEP_WANT" ] \
    && ok "일곱 집의 마이그레이션 수가 **그대로다** (옆으로 안 샜다 — A/S 도 135 그대로다)" \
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
  printf '\n%s\n' "✅ **도구 셋이 새 판을 가리킵니다.** 🔵 **DB 는 한 글자도 안 바꿨습니다.**"
  printf '%s\n' "   🔵 앱은 아직 옛 판입니다 — 직원이 보는 화면은 그대로입니다."
  printf '%s\n' "   🔴 다음: bash $0 --env-keys   ← **설정 셋을 심습니다**"
  printf '%s\n' "      그다음: --portal-name → --go → --count"
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi

# ══════════════════════════════════════════════════════════════════════
# ══ 앱을 갈아 끼우고 다시 띄우는 길 (--go · --rollback 이 함께 쓴다) ══
# ══════════════════════════════════════════════════════════════════════
#   🔴🔴 **--no-deps 를 쓴다.**
#     [실측 2026-11-18 · NAS] --go 가 끝나고 「dss-pg-app 의 켜진 때가 달라졌다」가
#     ✗ 로 났다. 자료는 멀쩡했지만 **모든 연결이 끊겼다 붙었다.** 까닭은 compose 의
#     depends_on: db-app (condition: service_healthy) 였다 — up 이 **의존 서비스까지
#     손댄다.** 🔴 --no-deps 는 「DB 가 떠 있다」를 compose 에게 안 맡기겠다는 뜻이고,
#     그래서 **아래 go_gate() 가 그것을 직접 값으로 잰다** — 도는가 + **답하는가.**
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
  printf '      상자 %-10s 도는 이미지 %-26s 127.0.0.1:%s → %s (기다린 시간 %s초)\n' \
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
#   🔴 「도는가」만 보면 **안에서 죽은 DB** 를 못 가른다 — select 를 던져 수를 받는다.
#   🔴🔴 **이번 판은 상자 둘에 DB 넷을 묻는다**(dss_leave · dss_improvements · dss_as 는
#      dss-pg-app 안 · dss_auth 는 dss-pg-auth 안). 🔴 **상자가 살아 있어도 그 안의 DB
#      하나가 없어지거나 권한이 닫히면 그 집만 죽는다** — 그래서 **DB 이름마다 따로** 묻는다.
#   🔵 dss_as 를 **뺀 것이 아니라 넣었다** — A/S 는 이번에 안 올라가지만 같은 상자를 쓴다.
go_gate() {
  local s v w
  say "── 🔴 **--no-deps 관문** — 의존 서비스를 compose 에게 안 맡기므로 직접 잰다"
  GATE_SEEN=0; GATE_OK=0
  for bx in dss-pg-app dss-pg-auth; do
    s=$("$DOCKER" inspect -f '{{.State.Status}}' "$bx" 2>/dev/null)
    printf '      %s 상자: %s (기대 running)\n' "$bx" "${s:-없음}"
    if [ "${s:-}" != running ]; then
      bad "$bx 이 ${s:-없음} 다 — **DB 가 안 돌면 앱이 서도 아무것도 못 합니다**"
      return 1
    fi
    ok "$bx 이 돈다"
  done
  # 🔴 **숫자를 글자로 박지 않는다** — 표에서 꺼낸다(65번은 131 이 두 번 박혀 있었다).
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    GATE_SEEN=$((GATE_SEEN+1))
    bx=$(field "$r" 2); db=$(field "$r" 3); w=$(field "$r" 5); nm=$(field "$r" 8)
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
  # 🔵 **A/S 의 DB 도 같은 상자다** — 안 올라가는 집이지만 거기가 죽으면 A/S 가 멈춘다.
  GATE_SEEN=$((GATE_SEEN+1))
  w=$(field "$(row_by_key "$MIGS_KEEP" as)" 4)
  v=$(mig_count dss-pg-app dss_as)
  printf '      %-14s %-18s 가 **답하는가**: %s (기대 %s — 안 바뀐다)\n' "A/S관리" "dss_as" "${v:-못 읽음}" "${w:-135}"
  if [ "${v:-x}" = "${w:-135}" ]; then GATE_OK=$((GATE_OK+1)); ok "dss_as 가 **실제로 답한다** (${v})"
  else
    bad "dss_as 가 답을 안 하거나 수가 다르다 (${v:-못 읽음})"
    say "      🔴 **A/S 는 이번에 안 올라갑니다** — 수가 다르면 다른 사고입니다."
    return 1
  fi
  # 🔴🔴 **기대값을 표에서 꺼낸다** — 바로 위 2704 의 주석이 그렇게 적어 놓고도
  #    정작 **4 가 두 군데 글자로 박혀 있었다**(2026-12-17 · 76번은 MIGS 가 3줄이라
  #    3 + A/S 1 = 4 였다). 이 판은 MIGS 가 **0줄**이라 **0 + 1 = 1** 이 맞다.
  #    🔵 MIGS 표에 줄이 생기는 날 이 수가 **저절로** 따라온다.
  GATE_WANT=$(( ${MIGS_WANT:-0} + 1 ))
  printf '      본 DB %s / %s · 답하는 DB %s (표본이 비지 않았다)\n' "$GATE_SEEN" "$GATE_WANT" "$GATE_OK"
  [ "$GATE_SEEN" = "$GATE_WANT" ] && [ "$GATE_OK" = "$GATE_WANT" ] \
    || { bad "DB 를 ${GATE_SEEN}개 보고 ${GATE_OK}개가 답했다 — ${GATE_WANT} · ${GATE_WANT} 를 기대했다"; return 1; }
  return 0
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
  say "── 🔴 옆으로 안 샜는가 — **안 건드리는 여섯을 1절의 값과 맞댄다**"
  say "🔴 **도는가만** 보지 않습니다 — **이미지와 켜진 때까지** 맞댑니다."
  say "🔵 **A/S 와 재고관리가 둘 다 이 목록에 있습니다** — 🔴 **그 둘이 여기서 달라지면**"
  say "   **이 배포가 옆으로 샌 것**입니다."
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
    && ok "안 건드리는 여섯이 **이미지도 켜진 때도 그대로다** (A/S·재고 포함)" \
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
  fi
  if [ "${b:-x}" = "${DBSTART_BEFORE2:-y}" ]; then ok "dss-pg-auth 가 **안 멈췄다**"
  else
    bad "dss-pg-auth 의 켜진 때가 달라졌다 — **DB 가 다시 떴다**"
    say "      🔴 **이번 판은 포털 앱을 갈지만 그 DB 는 안 건드립니다.**"
  fi
  say ""
  say "── 🔴 RF이슈의 공유폴더 둘과 건강 통로 (40-deploy.sh 에서 되살린 자리)"
  for d in "$NAS7" "$NAS1"; do
    c=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "ls -1 $d 2>/dev/null | wc -l" </dev/null 2>/dev/null | tr -d ' \r')
    printf '      %s 안 %s개 (기대 1 이상)\n' "$d" "${c:-못 쟀음}"
    if isnum "${c:-}" && [ "${c:-0}" -gt 0 ] 2>/dev/null; then ok "$d 가 **다시 띄운 뒤에도 열린다**"
    else bad "$d 가 비었거나 못 읽는다 — 🔴 **볼륨 줄이 사라졌을 수 있다**"; fi
  done
  HJ=$("$DOCKER" exec "$TROUBLE_APP_CN" sh -c "wget -qO- http://127.0.0.1:7331$HEALTH_PATH" </dev/null 2>/dev/null)
  say "$HEALTH_PATH → ${HJ:-응답 없음}"
  printf '%s' "$HJ" | grep -q '"ok":true' && ok "RF이슈의 건강 통로가 ok 다" \
    || bad "RF이슈의 건강 통로가 ok 가 아니다 — ${HJ:-응답 없음}"
  PC=$(curl -s -o /dev/null -w '%{http_code}' -m 10 "$TROUBLE_PROXY" 2>/dev/null)
  say "$TROUBLE_PROXY → ${PC:-없음}"
  case "${PC:-}" in
    2??|3??) ok "리버스 프록시를 통한 접속이 된다 ($PC)" ;;
    *) bad "🔴 $TROUBLE_PROXY → ${PC:-없음} — 🔴 **SSO_ 넷이 비면 502 가 됩니다**(4-ㄹ 을 보세요)" ;;
  esac
  say ""
  say "── 🔴 compose 의 image: 줄을 **통째로** 찍는다 (사람이 눈으로 본다)"
  grep -n '^ *image:' "$CF" | sed 's/^/        /'
}

# ══════════════════════════════════════════════════════════════════════
# ── 7. --go : 앱 **하나**를 갈아 끼운다 ────────────────────────────────────
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--go" ]; then
  step "7. --go — 앱 **하나**를 갈아 끼운다 ⏱ 정지 창"
  say "🔵 **올라가는 집이 RF이슈 하나입니다** — 76번은 넷이었고 차례가 뜻을 가졌습니다."
  say "   🔵 **포털은 이 판에 없습니다** — 로그인은 내내 살아 있습니다."
  say "   🔴 **그래도 RF 이슈관리에는 비상구가 없습니다**(팀 공용 비밀번호 길이 2026-10-21 에"
  say "      걷혔습니다) — 이 집이 안 서면 **포털로도 못 들어갑니다.**"
  say "🔴 **안 서면 거기서 멈춥니다** — 그때는 --rollback 으로 되돌리세요."

  # 🔴 관문 ① — DB 가 기대값인가
  if [ "$DBPHASE" != "DONE" ]; then
    bad "DB 단계가 $DBPHASE 다 — DONE 이어야 한다"
    say "      🔵 **이번 판은 DB 를 한 글자도 안 바꿉니다** — 그래서 이 수는 **처음부터**"
    say "         기대값이어야 합니다. 다르면 **이 배포와 무관한 사고**입니다."
    stop "**아무것도 안 바꿨습니다.** 사람이 보세요."
  fi
  ok "올라가는 집의 DB 가 기대값이다 (🔵 전도 뒤도 같은 수다)"
  if [ "$DBKEEP" != "KEEP" ]; then
    bad "안 바뀌는 일곱 집의 상태가 $DBKEEP 다 — KEEP 이어야 한다 (A/S 135 · 재고 28 · 계측기 3)"
    stop "**아무것도 안 바꿨습니다.** 사람이 보세요."
  fi
  ok "안 바뀌는 일곱 집이 전과 같다 (A/S 도 135 그대로다)"

  # 🔴 관문 ② — 도구 셋이 새 판인가(--migrate 가 돌았는가)
  if [ "$PHASE_TOOL_NEW" != "$TOOLS_WANT" ]; then
    bad "도구가 ${PHASE_TOOL_NEW}/${TOOLS_WANT} 만 새 판이다 — --migrate 가 안 돌았다"
    say "      🔴 --migrate 가 **덤프 셋을 뜨고** · **compose 사본을 뜨고** · **도구 태그"
    say "         셋을 갈고** · 새 도구로 **db:migrate 가 끝까지 도는지** 봅니다."
    stop "먼저 --migrate 를 돌리세요. **아무것도 안 바꿨습니다.**"
  fi
  ok "도구 셋이 새 판이다 (--migrate 가 돌았다)"

  # 🔴🔴 관문 ③ — **설정 셋이 심겼는가.** 안 심으면 이 배포의 목적물이 안 돈다.
  say ""
  say "── 🔴🔴 **설정 셋이 심겼는가** — 안 심으면 통로가 **503** 이고 달력이 비어 보인다"
  ta=$(env_val_of "$TR_ENV" TRIPS_API_TOKEN)
  tb=$(env_val_of "$LV_ENV" TRIPS_API_TOKEN)
  bu=$(env_val_of "$LV_ENV" TRIPS_API_BASE_URL)
  na=$(env_count_of "$TR_ENV" TRIPS_API_TOKEN); nb=$(env_count_of "$LV_ENV" TRIPS_API_TOKEN)
  nu=$(env_count_of "$LV_ENV" TRIPS_API_BASE_URL)
  printf '      rf-trouble.env TRIPS_API_TOKEN %s줄 (기대 1) · leave.env %s줄 (기대 1) · TRIPS_API_BASE_URL %s줄 (기대 1)\n' \
    "${na:-?}" "${nb:-?}" "${nu:-?}"
  printf '      두 토큰이 글자까지 같은가: %s (🔴 값은 안 찍는다 · %s자 · %s자)\n' \
    "$([ -n "${ta:-}" ] && [ "${ta:-}" = "${tb:-}" ] && printf '같다' || printf '아니다')" "${#ta}" "${#tb}"
  printf '      TRIPS_API_BASE_URL = [%s] (기대 [%s])\n' "${bu:-없음}" "$TRIPS_BASE_URL"
  if [ "${na:-0}" = "1" ] && [ "${nb:-0}" = "1" ] && [ "${nu:-0}" = "1" ] \
     && [ -n "${ta:-}" ] && [ "${ta}" = "${tb:-}" ] && [ "${bu:-x}" = "$TRIPS_BASE_URL" ]; then
    ok "🔴 **설정 셋이 다 심겨 있다** (--env-keys 가 돌았다)"
  else
    bad "설정 셋이 안 갖춰졌다 — 🔴 **먼저 --env-keys 를 돌리세요**"
    say "      🔴 **지금 띄우면 통로가 503(not_configured) 이 되고** 휴가 달력에"
    say "         「통로가 설정되지 않았다」 한 줄이 섭니다 — 깨지지는 않지만 **목적물이 안 돕니다.**"
    say "      🔴 **설정은 컨테이너가 뜰 때 읽힙니다** — 나중에 심으면 **다시 띄워야** 듣습니다."
    stop "**아무것도 안 바꿨습니다.**"
  fi

  # ⚠️ 관문 ④ — **포털 DB 의 이름**. 🔵 **막지는 않는다**(그 칸은 겉모습이다).
  say ""
  say "── ⚠️ **포털 DB 의 이름** — 🔵 **막지는 않습니다**(그 칸은 겉모습입니다)"
  say "🔴 **왜 ✗ 가 아닌가**: 그 칸은 런처에 뜨는 **이름 한 칸**이고, 안 고쳐도 앱은"
  say "   멀쩡히 돕니다. 코드 배포 전체를 겉모습 한 칸으로 막는 것은 **값이 안 맞습니다.**"
  say "   🔴 **다만 차례가 뜻을 가지므로**(사용자 결정) 여기서 크게 적어 둡니다."
  PN=$(pgtxt "$PORTAL_BOX" "$PORTAL_DB" "select name from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  PNR=$(pgn "$PORTAL_BOX" "$PORTAL_DB" "select count(*) from $PORTAL_TABLE where client_id = '$PORTAL_CLIENT'")
  printf '      %s 의 이름 [%s] · 줄 수 %s (기대 [%s] · 1)\n' "$PORTAL_CLIENT" "${PN:-못 읽음}" "${PNR:-?}" "$PORTAL_NAME_NEW"
  if [ "${PNR:-x}" != "1" ]; then
    bad "clients 에 $PORTAL_CLIENT 줄이 ${PNR:-?}개다 — 🔴 **그 시스템이 포털에 등록돼 있지 않습니다**"
    say "      🔴 그러면 **그 집의 로그인이 안 됩니다.** 멈추고 사람이 보세요."
    stop "**아무것도 안 바꿨습니다.**"
  elif [ "${PN:-x}" = "$PORTAL_NAME_NEW" ]; then
    ok "포털 DB 의 이름이 **이미 새 이름이다** (--portal-name 이 돌았다)"
  else
    hm "🔴 포털 DB 의 이름이 아직 [${PN:-못 읽음}] 입니다 — **--portal-name 을 먼저 돌리세요**"
    say "      🔵 **막지 않습니다** — 그대로 가면 런처만 옛 이름으로 남습니다."
    say "      🔴 **--go 뒤에 돌려도 듣습니다**(앱을 안 내려도 바뀝니다) — 잊지 마세요."
  fi

  # 🔴 관문 ⑤ — **--no-deps 를 쓰므로 DB 를 직접 잰다**
  say ""
  if ! go_gate; then stop "**아무것도 안 바꿨습니다.** DB 부터 보세요."; fi

  say ""
  say "── 7-ㄱ. compose 사본"
  backup_compose

  say ""
  say "── 7-ㄴ. 🔴 image: 줄 **하나**을 바꾼다 (아직 안 띄운다)"
  BEFORE_LINES=$(grep -c '^ *image:' "$CF" || true)
  # 🔵 **공유폴더 두 줄**도 적어 둔다 — compose 를 건드리는 배포의 공통 검사다(40번).
  C7_0=$(grep -cE '^[[:space:]]*- .*:/mnt/nas7:ro' "$CF" || true)
  C1_0=$(grep -cE '^[[:space:]]*- .*:/mnt/nas1:ro' "$CF" || true)
  if ! swap_apps new; then
    bad "앱 줄을 다 못 바꿨다 — 되돌립니다"
    cp -a "$BK" "$CF" && say "compose 를 사본으로 되돌렸습니다: $BK"
    stop "**컨테이너는 하나도 안 건드렸습니다.**"
  fi
  AFTER_LINES=$(grep -c '^ *image:' "$CF" || true)
  C7_1=$(grep -cE '^[[:space:]]*- .*:/mnt/nas7:ro' "$CF" || true)
  C1_1=$(grep -cE '^[[:space:]]*- .*:/mnt/nas1:ro' "$CF" || true)
  printf '  image: 줄 수 — 전 %s · 후 %s (같아야 한다)\n' "${BEFORE_LINES:-?}" "${AFTER_LINES:-?}"
  printf '  공유폴더 줄 — nas7 %s → %s · nas1 %s → %s (같아야 한다)\n' "${C7_0:-?}" "${C7_1:-?}" "${C1_0:-?}" "${C1_1:-?}"
  [ "${BEFORE_LINES:-x}" = "${AFTER_LINES:-y}" ] && ok "image: 줄 수가 그대로다 (줄을 더하거나 지우지 않았다)" \
    || bad "image: 줄 수가 달라졌다 — 사람이 보세요"
  [ "${C7_0:-x}" = "${C7_1:-y}" ] && [ "${C1_0:-x}" = "${C1_1:-y}" ] \
    && ok "RF이슈의 공유폴더 두 줄이 그대로다 (40-deploy.sh 에서 되살린 검사)" \
    || bad "공유폴더 줄이 달라졌다 — 🔴 **우리가 건드릴 자리가 아니다**"
  if dcu config >/dev/null 2>&1; then ok "compose 가 아직 읽힌다"
  else
    bad "compose 가 **안 읽힌다** — 되돌립니다"
    cp -a "$BK" "$CF" && say "compose 를 사본으로 되돌렸습니다: $BK"
    stop "**컨테이너는 하나도 안 건드렸습니다.**"
  fi

  say ""
  say "── 7-ㄷ. ⏱ **여기서부터 정지 창** — 앱 **하나**를 띄운다 (🔵 40~60초를 봅니다)"
  say "🔵 **포털은 이 판에 없습니다** — 로그인은 내내 살아 있습니다."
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
      say "      🔴 되돌리려면: bash $0 --rollback"
      say "      🔵 **DB 는 되돌릴 것이 없습니다** — 이번 판은 DB 를 한 글자도 안 바꿨습니다."
      say "      🔴🔴 **포털이 안 섰으면 로그인이 멈춘 상태입니다** — 즉시 --rollback 하세요."
      stop "compose 사본: $BK · 덤프: $BKDB"
    fi
  done <<ENDUP
$(rows_of "$SITES")
ENDUP
  T1=$(date +%s)
  printf '\n  ⏱ 정지 창 약 %s초 (앱 %s곳 · 본 것 %s)\n' "$((T1 - T0))" "$UP_N" "$UP_SEEN"
  [ "$UP_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 띄웠다 (표본이 비지 않았다)" \
    || bad "앱을 ${UP_SEEN}곳만 띄웠다"

  # 🔴🔴 **목적물이 실제로 도는가** — 통로의 상태 코드로 잰다.
  say ""
  say "── 7-ㄹ. 🔴🔴 **목적물이 실제로 도는가** — 통로를 **앱이 쓰는 그 길**로 두드린다"
  say "🔴 **Authorization 을 안 붙입니다** — 비밀값을 한 글자도 안 씁니다."
  HS=$(trips_probe_env "$LEAVE_APP_CN" "$TRIPS_BASE_URL$HEALTH_PATH")
  TS=$(trips_probe_env "$LEAVE_APP_CN" "$TRIPS_BASE_URL$TRIPS_PATH")
  printf '      휴가 상자 → %s%s : %s (기대 200)\n' "$TRIPS_BASE_URL" "$HEALTH_PATH" "${HS:-못 읽음}"
  printf '      휴가 상자 → %s%s : %s (🔴 **기대 401**)\n' "$TRIPS_BASE_URL" "$TRIPS_PATH" "${TS:-못 읽음}"
  [ "${HS:-x}" = "200" ] && ok "휴가 상자에서 RF이슈 상자가 **이름으로 닿는다**" \
    || bad "건강 통로가 ${HS:-못 읽음} 다 — 망이나 이름풀이를 보세요"
  case "${TS:-}" in
    401) ok "🟢 **401 — 통로가 열렸고 자격 없이는 한 줄도 안 나간다** (이 배포의 목적물이 돈다)" ;;
    503) bad "🔴 **503 — 토큰이 안 심겼다.** --env-keys 를 돌리고 **이 앱을 다시 띄우세요**"
         say "      🔵 설정은 **컨테이너가 뜰 때** 읽힙니다 — 심기만 해서는 안 듣습니다." ;;
    404) bad "🔴 **404 — 옛 판이 돌고 있다.** 앱이 안 갈렸다" ;;
    200) bad "🔴🔴 **200 이다 — 자격 없이 열려 있다.** 즉시 멈추고 알리세요"; doubt ;;
    *)   bad "통로가 ${TS:-못 읽음} 다 — 401 을 기대했다" ;;
  esac

  final_checks
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '\n%s\n' "══════════════════════════════════════════════════════════════"
  printf '%s\n' "🔴 **배포 뒤에 눈으로 볼 곳**"
  printf '%s\n' "══════════════════════════════════════════════════════════════"
  printf '%s\n' "  🔵 **--count 는 이 판에서 건너뛰어도 됩니다** — 그 모드의 기대값이 76번 것이고,"
  printf '%s\n' "     이 판의 목적물은 7-ㄹ 이 **통로를 실제로 두드려** 이미 401 로 확인했습니다."
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄱ) 인수번호 조회가 되는가** (이 배포의 목적물 ①)"
  printf '%s\n' "  ① **RF 이슈관리 → [출장 일정]** 에서 **인수번호**를 넣어 보세요."
  printf '%s\n' "     거래처·제품명·L/N·S/N 이 뜨면 🟢 **통로가 끝까지 선 것**입니다."
  printf '%s\n' "  ② **「자격을 거절했습니다」** → 401. 토큰 **글자**가 as.env 와 다릅니다."
  printf '%s\n' "     🔴 길이는 같아도 글자가 다를 수 있습니다 — --env-keys 를 다시 돌리세요."
  printf '%s\n' "  ③ **「연결이 설정되지 않았습니다」** → 503. 토큰이 **안 읽힌** 것입니다"
  printf '%s\n' "     (--env-keys 를 안 돌렸거나, 돌린 뒤 **앱을 안 다시 띄웠습니다**)."
  printf '%s\n' "  ④ **「못 찾았습니다」만 계속** → 404. config.json 의 asApi.baseUrl 을 보세요"
  printf '%s\n' "     — 🔴 거기에 **/api/v1 이 붙어 있으면 안 됩니다**(코드가 제가 붙입니다)."
  printf '%s\n' ""
  printf '%s\n' "  🔴 **ㄴ) 출장 일정의 날짜가 내자 납품일을 따라가는가** (목적물 ②)"
  printf '%s\n' "  ⑤ 🔴 **이 기능은 전에 늘 500 이었습니다** — tools/trips-api.js 의 require 가"
  printf '%s\n' "     빠져 있었고, **모든 검사를 통과한 채** 그 통로만 죽어 있었습니다."
  printf '%s\n' "     🔵 눌러서 날짜가 바뀌면 그 결함이 실제로 고쳐진 것입니다."
  printf '%s\n' ""
  printf '%s\n' "  🔵 ⑥ **지난 판들이 그대로인지도 보세요**(뒷걸음 눈 확인) —"
  printf '%s\n' "     ㄱ) RF이슈에서 **로그아웃 → 다시 로그인** 왕복이 끝까지 가는가(서른일곱째)."
  printf '%s\n' "     ㄴ) 휴가·포털의 **결재권 위임** 화면이 그대로 서는가(쉰여덟째)."
  printf '%s\n' "     ㄷ) 네 집의 **메뉴바와 알림 종**이 그대로 뜨는가(@dss/ui)."
  printf '%s\n' ""
  printf '%s\n' "🔴 **되돌리기**: bash $0 --rollback  (앱 **하나**를 옛 태그로 되돌립니다)"
  printf '%s\n' "   🔵 도구는 새 판 그대로 둡니다(39·41~75번과 같은 판단)."
  printf '%s\n' "   🔵 **DB 는 되돌릴 것이 없습니다** — 마이그레이션이 0건입니다."
  printf '%s\n' "   🔴🔴 **설정 줄은 자동으로 안 되돌립니다** — 손으로 하세요:"
  printf '%s\n' "        sed -i '/^AS_API_TOKEN=/d' $TR_ENV"
  printf '%s\n' "   🔴🔴 **leave.env 는 이 판이 한 글자도 안 건드렸습니다** — 거기 TRIPS_ 두 줄은"
  printf '%s\n' "      76번이 심은 **지금 쓰이고 있는 값**입니다. 🔴 지우면 휴가가 401 을 받습니다."
  printf '%s\n' "   🔵 **포털 이름도 이 판은 안 고쳤습니다** — --portal-name 이 바로 나갑니다."
  printf '%s\n' "   🔵 **옛 코드 + 새 설정은 안 어긋납니다** — 옛 RF이슈(0.4)에는 그 키를 읽는"
  printf '%s\n' "      코드가 없어 그냥 안 쓰입니다. 인수번호 조회 칸이 안 뜰 뿐입니다."
  printf '%s\n' "   🔵 덤프: $BKDB · compose 사본: $BK"
  printf '%s\n' "  다음: bash $0 --count  ← 올린 뒤 수를 재어 앞의 수와 맞대세요"
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi

# ══════════════════════════════════════════════════════════════════════
# ── 8. --rollback : 앱 **하나**를 함께 되돌린다 ───────────────────────────
# ══════════════════════════════════════════════════════════════════════
if [ "$MODE" = "--rollback" ]; then
  step "8. --rollback — 앱 **하나**을 옛 태그로 되돌린다"
  say "🔵 **도구는 새 판 그대로 둡니다**(39·41~75번과 같은 판단) — profiles: [tools] 라"
  say "   평소에 뜨지 않고, 옛 앱이 도구를 부르는 일도 없습니다."
  say "🔵 **DB 는 되돌릴 것이 없습니다** — 이번 판은 한 글자도 안 바꿨습니다(0건)."
  say "   🔴 **이 줄을 지우지 마세요** — 74번에는 되돌릴 enum 값이 있었고, 1건이 생기는"
  say "      날 그 경고가 다시 필요합니다."
  say "🔴🔴 **설정 줄과 포털 DB 의 이름은 자동으로 안 되돌립니다.**"
  say "   🔵 **설정은 그대로 둬도 안 어긋납니다** — 옛 RF이슈에는 그 주소가 없어 404 가"
  say "      되고, 휴가 달력에 「못 가져왔다」 한 줄이 설 뿐입니다(깨지지 않습니다)."
  say "   🔵 **포털 이름도 그대로 둬도 안 깨집니다** — 런처 글자만 새 이름으로 남습니다."
  say "   🔴 그래도 **되돌리고 싶으면** 꼬리말의 명령을 쓰세요."
  say "🔴 **되돌리면 이 판의 기능이 통째로 사라집니다** — 코드에만 있는 것입니다:"
  say "   ㄱ) 출장 통로가 없어집니다(404) — 휴가 달력에 출장이 안 그려집니다."
  say "   ㄴ) 세 집의 화면 이름이 다시 [휴가 관리] 로 돌아갑니다."
  say "🔴 **--no-deps 로 띄웁니다** — 되돌릴 때도 DB 를 Recreate 하면 안 됩니다."
  say ""
  if ! go_gate; then stop "**아무것도 안 바꿨습니다.** DB 부터 보세요."; fi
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
  # 🔴 **되돌릴 때는 차례를 뒤집는다** — 포털을 **먼저** 되돌려 로그인을 빨리 살린다.
  #    🔵 --go 는 포털이 맨 마지막이었다. 🔴 되돌리기는 **반대**가 맞다:
  #       멈춰 있는 것을 빨리 살리는 쪽이 먼저다.
  T0=$(date +%s); RB_N=0; RB_SEEN=0
  RBROWS=$(rows_of "$SITES" | sed '1!G;h;$!d')
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    SVC=$(field "$r" 2); CN=$(field "$r" 3); OLD=$(field "$r" 5)
    PORT=$(field "$r" 7); NAME=$(field "$r" 8)
    RB_SEEN=$((RB_SEEN+1))
    printf '\n    ── %s/%s  %s\n' "$RB_SEEN" "$SITES_WANT" "$NAME"
    up_one "$SVC" "$CN" "$PORT" "$NAME" "$OLD" && RB_N=$((RB_N+1))
  done <<ENDRB
$RBROWS
ENDRB
  T1=$(date +%s)
  printf '\n  ⏱ 약 %s초 · 되돌린 집 %s / %s (본 것 %s)\n' "$((T1 - T0))" "$RB_N" "$SITES_WANT" "$RB_SEEN"
  [ "$RB_SEEN" = "$SITES_WANT" ] && ok "앱 ${SITES_WANT}곳을 다 봤다 (🔵 **차례를 뒤집어 포털을 먼저** 살렸다)" \
    || bad "앱을 ${RB_SEEN}곳만 봤다 — SITES 표가 깨졌다"
  final_checks
  printf '\n%s\n' "────────────────────────────────────────────────────────────"
  printf '  ✓ %s   ✗ %s   ? %s\n' "$PASS" "$FAIL" "$UNK"
  printf '%s\n' "🔵 앱 **하나**를 옛 판으로 되돌렸습니다. 도구 셋은 새 판 그대로입니다."
  printf '%s\n' "   🔴 **1절의 단계는 MID 로 보입니다** — --migrate 만 돌린 상태와 같은 모양입니다."
  printf '%s\n' "      🔵 **DB 로는 그 둘을 못 가릅니다** — 가르려면 **로그 파일 이름**을 보세요."
  printf '%s\n' "   🔵 **DB 는 되돌릴 것이 없습니다** — 이번 판은 한 글자도 안 바꿨습니다."
  printf '%s\n' "   🔵 **설정 줄은 그대로 둬도 안 어긋납니다** — 옛 RF이슈(0.4)에는 그 키를"
  printf '%s\n' "      읽는 코드가 없어 그냥 안 쓰입니다. 🔴 지우고 싶으면 **이 한 줄만**:"
  printf '%s\n' "        sed -i '/^AS_API_TOKEN=/d' $TR_ENV"
  printf '%s\n' "   🔴🔴 **leave.env 의 TRIPS_ 두 줄은 지우지 마세요** — 76번이 심은 값이고"
  printf '%s\n' "      지금 휴가↔RF이슈 통로가 그 값으로 서 있습니다."
  printf '%s\n' "   🔵 **포털 이름도 그대로 둬도 안 깨집니다** — 되돌리려면:"
  printf '%s\n' "        $DOCKER exec $PORTAL_BOX sh -c 'psql -U \"\$POSTGRES_USER\" -d $PORTAL_DB -c \"update $PORTAL_TABLE set name = '\\''$PORTAL_NAME_OLD'\\'' where client_id = '\\''$PORTAL_CLIENT'\\''\"'"
  [ "$FAIL" = "0" ] && exit 0
  exit 1
fi
