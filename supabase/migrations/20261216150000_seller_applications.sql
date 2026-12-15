-- P2-08: seller verification (scope 2.1, 4.5). A buyer applies to sell with a
-- shop name, a phone, a governorate, photos of their ID card and, for a
-- company, its name and registration number. The owner reviews each
-- application by hand in the database dashboard (section 18.2) with
-- review_seller_application; an approval makes the user a seller and opens
-- their shop.
create type public.seller_application_status as enum ('pending', 'approved', 'refused');
create type public.business_kind as enum ('individual', 'company');

create table public.seller_applications (
  id uuid primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  shop_name text not null check (char_length(btrim(shop_name)) between 2 and 60),
  phone text not null check (phone ~ '^\+216[234579][0-9]{7}$'),
  governorate public.governorate not null,
  business_kind public.business_kind not null default 'individual',
  business_name text check (char_length(business_name) <= 100),
  registration_number text check (char_length(registration_number) <= 30),
  -- Paths in the private seller-documents bucket, under the user's own folder.
  id_front_path text not null check (char_length(id_front_path) between 1 and 300),
  id_back_path text not null check (char_length(id_back_path) between 1 and 300),
  selfie_path text check (char_length(selfie_path) <= 300),
  status public.seller_application_status not null default 'pending',
  owner_note text check (char_length(owner_note) <= 500),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  check (
    business_kind = 'individual'
    or (business_name is not null and registration_number is not null)
  )
);

create unique index seller_applications_one_pending
  on public.seller_applications (user_id) where status = 'pending';
create index seller_applications_user on public.seller_applications (user_id, created_at desc);

alter table public.seller_applications enable row level security;
create policy "own applications readable" on public.seller_applications
  for select to authenticated using (user_id = auth.uid());
grant select on public.seller_applications to authenticated;

-- Submitted through the seller-application function. Idempotent on p_id.
create function public.submit_seller_application(
  p_id uuid,
  p_user_id uuid,
  p_shop_name text,
  p_phone text,
  p_governorate public.governorate,
  p_business_kind public.business_kind,
  p_business_name text,
  p_registration_number text,
  p_id_front_path text,
  p_id_back_path text,
  p_selfie_path text
) returns public.seller_applications
language plpgsql security definer set search_path = public as $$
declare
  v_app public.seller_applications;
  v_folder text := p_user_id::text || '/';
  v_company boolean := p_business_kind = 'company';
begin
  select * into v_app from seller_applications where id = p_id;
  if found then
    if v_app.user_id <> p_user_id then perform rule_error('notFound'); end if;
    return v_app;
  end if;
  perform 1 from profiles where id = p_user_id for update;
  if is_seller(p_user_id) then perform rule_error('alreadySeller'); end if;
  if exists (
    select 1 from seller_applications where user_id = p_user_id and status = 'pending'
  ) then
    perform rule_error('applicationOpen');
  end if;
  if char_length(btrim(coalesce(p_shop_name, ''))) not between 2 and 60
    or coalesce(p_phone, '') !~ '^\+216[234579][0-9]{7}$'
    or p_governorate is null
    or coalesce(p_id_front_path, '') not like v_folder || '_%'
    or coalesce(p_id_back_path, '') not like v_folder || '_%'
    or (p_selfie_path is not null and p_selfie_path not like v_folder || '_%')
    or (v_company and (
      char_length(btrim(coalesce(p_business_name, ''))) not between 2 and 100
      or char_length(btrim(coalesce(p_registration_number, ''))) not between 3 and 30
    ))
  then
    perform rule_error('invalidRequest');
  end if;
  insert into seller_applications (
    id, user_id, shop_name, phone, governorate, business_kind, business_name,
    registration_number, id_front_path, id_back_path, selfie_path
  ) values (
    p_id, p_user_id, btrim(p_shop_name), p_phone, p_governorate,
    coalesce(p_business_kind, 'individual'),
    case when v_company then btrim(p_business_name) end,
    case when v_company then btrim(p_registration_number) end,
    p_id_front_path, p_id_back_path, p_selfie_path
  ) returning * into v_app;
  return v_app;
end;
$$;

-- Run by the owner in the dashboard's SQL editor (service role). A refusal
-- needs a note telling the applicant why.
create function public.review_seller_application(
  p_id uuid,
  p_approve boolean,
  p_note text default null
) returns public.seller_applications
language plpgsql security definer set search_path = public as $$
declare
  v_app public.seller_applications;
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
begin
  select * into v_app from seller_applications where id = p_id for update;
  if not found then perform rule_error('notFound'); end if;
  if v_app.status <> 'pending' then perform rule_error('invalidRequest'); end if;
  if not p_approve and v_note is null then perform rule_error('invalidRequest'); end if;
  update seller_applications
    set status = case when p_approve then 'approved' else 'refused' end
          :: public.seller_application_status,
        owner_note = v_note,
        reviewed_at = now()
    where id = p_id
    returning * into v_app;
  if p_approve then
    update profiles set is_seller = true where id = v_app.user_id;
    insert into shops (seller_id, name, contact_phone, governorate)
      values (v_app.user_id, v_app.shop_name, v_app.phone, v_app.governorate)
      on conflict (seller_id) do nothing;
  end if;
  return v_app;
end;
$$;

revoke execute on function public.submit_seller_application(
  uuid, uuid, text, text, public.governorate, public.business_kind, text, text, text, text, text
) from public, anon, authenticated;
grant execute on function public.submit_seller_application(
  uuid, uuid, text, text, public.governorate, public.business_kind, text, text, text, text, text
) to service_role;
revoke execute on function public.review_seller_application(uuid, boolean, text)
  from public, anon, authenticated;
grant execute on function public.review_seller_application(uuid, boolean, text)
  to service_role;

-- ID photos stay private: a Supabase Storage bucket only the applicant and
-- the owner (service role) can read, never the public media bucket.
do $$
begin
  if exists (select 1 from pg_namespace where nspname = 'storage') then
    insert into storage.buckets (id, name, public)
      values ('seller-documents', 'seller-documents', false)
      on conflict (id) do nothing;
    execute $p$
      create policy "own seller documents upload" on storage.objects
        for insert to authenticated
        with check (
          bucket_id = 'seller-documents'
          and (storage.foldername(name))[1] = auth.uid()::text
        )
    $p$;
    execute $p$
      create policy "own seller documents read" on storage.objects
        for select to authenticated
        using (
          bucket_id = 'seller-documents'
          and (storage.foldername(name))[1] = auth.uid()::text
        )
    $p$;
  end if;
end;
$$;
