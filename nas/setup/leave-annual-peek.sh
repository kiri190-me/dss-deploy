#!/bin/sh
# 운영 휴가 DB 에서 **연차 계산에 쓰는 자료만** 뽑는다 (2026-12-09).
#
# 🔴 읽기만 한다. INSERT·UPDATE·DELETE 가 한 줄도 없다 — 아래를 눈으로 확인할 수 있다.
#
# 왜 필요한가: 연차 기준일이 **입사 기념일 → 1월 1일**로 바뀌는 판을 올리기 전에,
# 운영에서 **누구의 연차가 몇 일 달라지는지**를 미리 보려는 것이다. 잔액을 DB 에
# 저장하지 않고 매번 계산하는 구조라 마이그레이션이 없고, 그래서 배포하는 순간
# 숫자가 바뀐다. 뽑은 값으로 개발 PC 에서 전·후를 계산해 표를 만든다.
#
# 쓰는 법 (NAS 에서):
#   sudo sh /volume1/dss/setup/leave-annual-peek.sh
set -eu

DOCKER=/usr/local/bin/docker
BOX=dss-pg-app
DB=dss_leave

run() { "$DOCKER" exec "$BOX" sh -c "psql -U \$POSTGRES_USER -d $DB -At -F'|' -c \"$1\""; }

echo "=== 1. 규모 ==="
run "select '직원(안지움) '||count(*) from web_employees where is_deleted=false"
run "select '그중 재직 '||count(*) from web_employees where is_deleted=false and is_active=true"
run "select '근속 표 줄 '||count(*) from web_tenure_rules where is_deleted=false"

echo ""
echo "=== 2. 근속 표 (from_year|to_year|days) ==="
run "select from_year||'|'||coalesce(to_year::text,'-')||'|'||days from web_tenure_rules where is_deleted=false order by from_year"

echo ""
echo "=== 3. 재직자의 입사일 (이름|입사일) ==="
run "select name||'|'||hire_date from web_employees where is_deleted=false and is_active=true order by hire_date"

echo ""
echo "=== 4. 올해 쓴 연차 (이름|일수) — 숫자가 줄면 모자람이 생기는지 보려고 ==="
run "select e.name||'|'||coalesce(sum(r.days),0) from web_employees e left join web_leave_requests r on r.employee_id=e.id and r.is_deleted=false and r.deducts=true and r.status='APPROVED' and r.start_date >= date_trunc('year', current_date) where e.is_deleted=false and e.is_active=true group by e.name having coalesce(sum(r.days),0) > 0 order by 1"

echo ""
echo "=== 끝 ==="
