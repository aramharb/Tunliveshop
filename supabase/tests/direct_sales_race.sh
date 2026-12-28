#!/usr/bin/env bash
# ADR 0021: two sessions buying at the same time. Called by run.sh, which
# sets TEST_DB to the freshly migrated test database.
#   (a) two buyers on the last piece: one order, one soldOut, stock 0;
#   (b) the same purchase id twice (double tap): one order, stock minus 1.
# The first session keeps its transaction open for a second, so the second
# one really waits on the product lock.
set -euo pipefail
db="${TEST_DB:?set TEST_DB}"
q=(psql -qAt -v ON_ERROR_STOP=1 -d "$db")
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT

"${q[@]}" >/dev/null <<'SQL'
insert into auth.users (id) values
  ('00000000-0000-0000-0000-0000000ace01'), ('00000000-0000-0000-0000-0000000ace02'),
  ('00000000-0000-0000-0000-0000000ace03');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-0000000ace01', 'Race shop', true),
  ('00000000-0000-0000-0000-0000000ace02', 'R2', false),
  ('00000000-0000-0000-0000-0000000ace03', 'R3', false);
insert into public.shops (seller_id, name) values ('00000000-0000-0000-0000-0000000ace01', 'Race');
insert into public.addresses (id, user_id, recipient_name, phone, governorate, delegation, street) values
  ('00000000-0000-0000-0000-0000000ace12', '00000000-0000-0000-0000-0000000ace02', 'R2', '+21622000002', 'ariana', 'A', 'R 2'),
  ('00000000-0000-0000-0000-0000000ace13', '00000000-0000-0000-0000-0000000ace03', 'R3', '+21622000003', 'ariana', 'A', 'R 3');
insert into public.items (id, seller_id, title, category, price_millimes, stock, status) values
  ('00000000-0000-0000-0000-0000000acea1', '00000000-0000-0000-0000-0000000ace01', 'Last', 'hwayej', 10000, 1, 'active'),
  ('00000000-0000-0000-0000-0000000acea2', '00000000-0000-0000-0000-0000000ace01', 'Many', 'hwayej', 10000, 5, 'active');
SQL

# buy <purchase id> <buyer n> <item n> <hold seconds>
buy() {
  "${q[@]}" 2>&1 <<SQL
begin;
select (public.buy_direct('00000000-0000-0000-0000-0000000$1',
  '00000000-0000-0000-0000-0000000ace0$2', '00000000-0000-0000-0000-0000000acea$3',
  '00000000-0000-0000-0000-0000000ace1$2', 10000, 17000)).id;
select pg_sleep($4);
commit;
SQL
}
# both <first args> -- the second starts while the first holds the lock.
race() {
  buy "$1" "$2" "$3" 1 >"$out/1" & local first=$!
  sleep 0.4
  buy "$4" "$5" "$3" 0 >"$out/2" || true
  wait "$first"
}
value() { "${q[@]}" -c "$1" | tr -d '\r'; }
fail() { echo "race: $1"; cat "$out/1" "$out/2"; exit 1; }

race acec1 2 1 acec2 3
grep -q soldOut "$out/2" || fail "second buyer not refused"
[ "$(value "select stock from items where id = '00000000-0000-0000-0000-0000000acea1'")" = 0 ] || fail "stock"
[ "$(value "select count(*) from orders o join purchases p on p.order_id = o.id where p.item_id = '00000000-0000-0000-0000-0000000acea1'")" = 1 ] || fail "one order"

race acec3 2 2 acec3 2
[ "$(tr -d '\r' <"$out/1" | grep -v '^$')" = "$(tr -d '\r' <"$out/2" | grep -v '^$')" ] || fail "same order"
[ "$(value "select stock from items where id = '00000000-0000-0000-0000-0000000acea2'")" = 4 ] || fail "stock taken once"
[ "$(value "select count(*) from orders o join purchases p on p.order_id = o.id where p.item_id = '00000000-0000-0000-0000-0000000acea2'")" = 1 ] || fail "one order for a double tap"
