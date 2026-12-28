-- Shop page (2026-12-28): whether the seller sells new products, used ones or
-- both (scope 2.2). Existing shops keep an empty list: the seller has not said.
alter table public.shops
  add column conditions public.item_condition[] not null default '{}'
    check (cardinality(conditions) <= 2 and array_position(conditions, null) is null);

comment on column public.shops.conditions is
  'What the shop sells: brand_new, second_hand, both, or empty when the seller has not said.';
