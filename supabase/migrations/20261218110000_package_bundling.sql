-- P4-05: advanced delivery bundling (scope 15, 3.8). An order checked out
-- while the buyer has another order from the same seller, to the same
-- address, that has not left yet (awaiting the seller, confirmed, preparing
-- or ready), joins that order's package: one delivery fee, paid on the
-- first order of the package (the lead); the joined orders pay none. The
-- seller ships them as one package, and the lead's carrier and tracking
-- number are copied to the joined orders.
-- If the lead goes back to open, is cancelled or expires before it leaves,
-- the oldest joined order becomes the lead and pays the delivery fee.

alter table public.orders
  add column package_lead_id uuid references public.orders (id) on delete set null,
  add check (package_lead_id is distinct from id);
create index orders_package_lead on public.orders (package_lead_id)
  where package_lead_id is not null;

create function public.package_open_status(p_status public.order_status)
returns boolean language sql immutable as $$
  select p_status in ('awaiting_seller', 'confirmed', 'preparing', 'ready')
$$;

create function public.same_delivery_address(a public.orders, b public.orders)
returns boolean language sql immutable as $$
  select a.governorate = b.governorate
    and lower(btrim(a.delegation)) = lower(btrim(b.delegation))
    and lower(btrim(a.street)) = lower(btrim(b.street))
    and btrim(a.phone) = btrim(b.phone)
$$;

-- At checkout (open -> awaiting_seller), joins the package of the buyer's
-- oldest order of this seller to the same address that has not left yet.
-- An order that leaves the package (back to open, cancelled, expired)
-- forgets it.
create function public.orders_join_package()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_lead public.orders;
begin
  if new.status = 'awaiting_seller' and old.status = 'open' then
    select o.* into v_lead from orders o
    where o.id <> new.id
      and o.seller_id = new.seller_id
      and o.buyer_id = new.buyer_id
      and o.package_lead_id is null
      and package_open_status(o.status)
      and same_delivery_address(o, new)
    order by o.checked_out_at, o.number
    limit 1;
    if found then
      new.package_lead_id := v_lead.id;
      new.delivery_fee_millimes := 0;
      new.carrier := coalesce(v_lead.carrier, new.carrier);
      new.tracking_number := coalesce(v_lead.tracking_number, new.tracking_number);
      new.package_count := v_lead.package_count;
    else
      new.package_lead_id := null;
    end if;
  elsif new.status in ('open', 'cancelled', 'expired') then
    new.package_lead_id := null;
  end if;
  return new;
end;
$$;
create trigger orders_join_package
  before update of status on public.orders
  for each row execute function public.orders_join_package();

-- A lead that leaves before the package does hands it to the oldest joined
-- order, which now pays the delivery fee. A lead's shipment goes to the whole
-- package.
create function public.orders_package_after()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_next public.orders;
begin
  if old.package_lead_id is null and package_open_status(old.status)
     and new.status in ('open', 'cancelled', 'expired') then
    select * into v_next from orders
    where package_lead_id = old.id and package_open_status(status)
    order by checked_out_at, number
    limit 1;
    if found then
      update orders set
        package_lead_id = null,
        delivery_fee_millimes = checkout_fee(seller_id, governorate,
          coalesce(confirmed_subtotal_millimes, order_subtotal(id))),
        updated_at = now()
      where id = v_next.id;
      update orders set package_lead_id = v_next.id, updated_at = now()
      where package_lead_id = old.id;
    end if;
  end if;
  if new.package_lead_id is null
     and (new.carrier, new.tracking_number, new.package_count)
       is distinct from (old.carrier, old.tracking_number, old.package_count) then
    update orders set
      carrier = new.carrier,
      tracking_number = new.tracking_number,
      package_count = new.package_count,
      updated_at = now()
    where package_lead_id = new.id;
  end if;
  return null;
end;
$$;
create trigger orders_package_after
  after update on public.orders
  for each row execute function public.orders_package_after();

revoke execute on function public.orders_join_package() from public, anon, authenticated;
revoke execute on function public.orders_package_after() from public, anon, authenticated;
