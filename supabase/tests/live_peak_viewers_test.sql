-- P2-09: the peak viewer count follows the highest viewer_count reached.
begin;
insert into auth.users (id) values ('00000000-0000-0000-0000-00000000a901');
insert into public.profiles (id, display_name, is_seller) values
  ('00000000-0000-0000-0000-00000000a901', 'Seller', true);
insert into public.lives (id, seller_id, title, category, status) values
  ('00000000-0000-0000-0000-00000000a911', '00000000-0000-0000-0000-00000000a901', 'Fripe', 'women', 'live');
do $$
declare l uuid := '00000000-0000-0000-0000-00000000a911';
begin
  update public.lives set viewer_count = 5 where id = l;
  update public.lives set viewer_count = 12 where id = l;
  update public.lives set viewer_count = 3 where id = l;
  update public.lives set status = 'ended', viewer_count = 0 where id = l;
  if (select peak_viewer_count from public.lives where id = l) <> 12 then
    raise exception 'peak: %', (select peak_viewer_count from public.lives where id = l);
  end if;
end $$;
rollback;
