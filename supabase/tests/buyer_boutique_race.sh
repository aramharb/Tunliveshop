#!/usr/bin/env bash
# ADR 0022: a buyer with 4 items on sale puts two more up at the same time.
# Called by run.sh, which sets TEST_DB to the freshly migrated test database.
#   (a) two new items; (b) one put back on sale and one restocked:
#       one passes, the other gets buyerItemLimit, and 5 are on sale;
#   (c) approved as a seller meanwhile: the waiting item passes, the 6th.
# The first session keeps its transaction open for a second, so the second
# one really waits on the profile row.
set -euo pipefail
db="${TEST_DB:?set TEST_DB}"
q=(psql -qAt -v ON_ERROR_STOP=1 -d "$db")
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
me=00000000-0000-0000-0000-0000000bce01

"${q[@]}" >/dev/null <<SQL
insert into auth.users (id) values ('$me');
insert into public.profiles (id, display_name, is_seller) values ('$me', 'Race buyer', false);
insert into public.items (seller_id, title, category, price_millimes, stock, status, governorate)
select '$me', 'R' || n, 'racebuyer', 1000, 1, 'active', 'gabes' from generate_series(1, 4) n;
insert into public.items (seller_id, title, category, price_millimes, stock, status, governorate) values
  ('$me', 'Off', 'racebuyer', 1000, 1, 'inactive', 'gabes'),
  ('$me', 'Empty', 'racebuyer', 1000, 0, 'active', 'gabes');
SQL

# as_me <sql> <hold seconds>
as_me() {
  "${q[@]}" 2>&1 <<SQL
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', '$me', true);
$1;
select pg_sleep($2);
commit;
SQL
}
as_owner() { "${q[@]}" -c "begin; $1; select pg_sleep($2); commit;" 2>&1; }
# race <first> <first sql> <second sql> -- the second starts while the first holds the row.
race() {
  "$1" "$2" 1 >"$out/1" & local first=$!
  sleep 0.4
  local start; start=$(date +%s%N)
  as_me "$3" 0 >"$out/2" || true
  waited=$((($(date +%s%N) - start) / 1000000))
  wait "$first"
}
on_sale() {
  "${q[@]}" -c "select count(*) from items where seller_id = '$me' and status = 'active' and stock > 0" | tr -d '\r'
}
fail() { echo "race: $1"; cat "$out/1" "$out/2"; exit 1; }
add() {
  echo "insert into public.items (seller_id, title, category, price_millimes, governorate) values ('$me', '$1', 'racebuyer', 1000, 'gabes')"
}

race as_me "$(add A)" "$(add B)"
[ "$waited" -ge 300 ] || fail "the second did not wait ($waited ms)"
grep -q buyerItemLimit "$out/2" || fail "two added: second not refused"
[ "$(on_sale)" = 5 ] || fail "two added: $(on_sale) on sale"

"${q[@]}" -c "delete from items where seller_id = '$me' and title = 'A'"
race as_me "update public.items set status = 'active' where seller_id = '$me' and title = 'Off'" \
  "update public.items set stock = 1 where seller_id = '$me' and title = 'Empty'"
grep -q buyerItemLimit "$out/2" || fail "put back and restocked: second not refused"
[ "$(on_sale)" = 5 ] || fail "put back and restocked: $(on_sale) on sale"

race as_owner "update public.profiles set is_seller = true where id = '$me'" "$(add C)"
[ "$(on_sale)" = 6 ] || fail "approved meanwhile: $(on_sale) on sale"
