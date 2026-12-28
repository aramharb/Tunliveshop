#!/usr/bin/env bash
# Applies every migration to a fresh database and runs the SQL tests.
# Usage: supabase/tests/run.sh  (PGHOST, PGPORT, PGUSER as for psql; the
# database named by TEST_DB, default souk_test, is dropped and recreated).
set -euo pipefail
cd "$(dirname "$0")/.."
db="${TEST_DB:-souk_test}"
psql_q=(psql -q -v ON_ERROR_STOP=1)

"${psql_q[@]}" -d postgres -c "drop database if exists $db" -c "create database $db"
"${psql_q[@]}" -d "$db" -f tests/00_local_auth_stub.sql >/dev/null
for f in migrations/*.sql; do
  "${psql_q[@]}" -1 -d "$db" -f "$f" >/dev/null || { echo "migration failed: $f"; exit 1; }
done
echo "migrations: $(ls migrations/*.sql | wc -l) applied"
failed=0
for t in tests/*_test.sql; do
  if "${psql_q[@]}" -d "$db" -f "$t" >/dev/null 2>/tmp/sql_test_err; then
    echo "ok   $t"
  else
    echo "FAIL $t"; cat /tmp/sql_test_err; failed=1
  fi
done
# Last: it commits rows, and needs two sessions at once.
if TEST_DB="$db" bash tests/direct_sales_race.sh; then
  echo "ok   tests/direct_sales_race.sh"
else
  echo "FAIL tests/direct_sales_race.sh"; failed=1
fi
exit $failed
