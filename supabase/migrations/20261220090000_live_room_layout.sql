-- Live room layout (2026-12-17): the shop's usual delivery time, shown in the
-- shop and next to the seller's name in a live (scope 2.2).
alter table public.shops
  add column delivery_days smallint
    check (delivery_days between 1 and 15);

comment on column public.shops.delivery_days is
  'Usual days from order to the buyer''s door; null when the seller has not said.';
