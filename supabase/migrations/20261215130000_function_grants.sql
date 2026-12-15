-- P1-14 audit: the order functions take the caller's id as an argument, so
-- they may only run through Edge Functions (service role), which take the id
-- from the verified token. Supabase grants new functions to anon and
-- authenticated by default; revoking from public alone is not enough.
revoke execute on function public.checkout_order(uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.confirm_order(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.cancel_order(uuid, uuid, text) from public, anon, authenticated;
revoke execute on function public.close_order(uuid, public.order_status, text) from public, anon, authenticated;
revoke execute on function public.expire_orders() from public, anon, authenticated;
grant execute on function public.checkout_order(uuid, uuid, uuid) to service_role;
grant execute on function public.confirm_order(uuid, uuid) to service_role;
grant execute on function public.cancel_order(uuid, uuid, text) to service_role;
grant execute on function public.expire_orders() to service_role;

-- Every other rule function already revokes; these were missed for anon.
revoke execute on function public.cancel_live(uuid) from anon;
revoke execute on function public.close_auction(uuid) from anon;

-- Orders are written only by triggers and the functions above.
revoke insert, update, delete on public.orders from anon, authenticated;
revoke usage on sequence public.order_number_seq from anon, authenticated;
