-- Pulso: aportaciones revisadas, créditos y desbloqueos permanentes.
-- Aditiva: no modifica ni elimina datos existentes.

create table if not exists public.case_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 5 and 140),
  specialty text not null check (char_length(btrim(specialty)) between 2 and 80),
  summary text not null check (char_length(btrim(summary)) between 20 and 1600),
  content_path text not null check (content_path like user_id::text || '/%'),
  status text not null default 'pending'
    check (status in ('pending','approved','rejected')),
  reviewer_note text check (reviewer_note is null or char_length(reviewer_note) <= 2000),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint case_submissions_review_state check (
    (status = 'pending' and reviewed_by is null and reviewed_at is null)
    or (status in ('approved','rejected') and reviewed_by is not null and reviewed_at is not null)
  )
);

create index if not exists case_submissions_user_created_idx
  on public.case_submissions(user_id, created_at desc);
create index if not exists case_submissions_status_created_idx
  on public.case_submissions(status, created_at);

create table if not exists public.contribution_credits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  submission_id uuid not null unique references public.case_submissions(id),
  status text not null default 'available' check (status in ('available','redeemed')),
  redeemed_case_key text references public.case_catalog(case_key),
  created_at timestamptz not null default now(),
  redeemed_at timestamptz,
  constraint contribution_credit_redemption_state check (
    (status = 'available' and redeemed_case_key is null and redeemed_at is null)
    or (status = 'redeemed' and redeemed_case_key is not null and redeemed_at is not null)
  )
);
create index if not exists contribution_credits_user_status_idx
  on public.contribution_credits(user_id, status, created_at);

create table if not exists public.case_entitlements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  case_key text not null references public.case_catalog(case_key),
  source text not null check (source in ('contribution','manual')),
  submission_id uuid unique references public.case_submissions(id),
  granted_at timestamptz not null default now(),
  constraint case_entitlement_source_submission check (
    (source = 'contribution' and submission_id is not null)
    or (source = 'manual' and submission_id is null)
  ),
  constraint case_entitlement_user_case_unique unique(user_id, case_key)
);
create index if not exists case_entitlements_user_idx
  on public.case_entitlements(user_id, granted_at desc);

alter table public.case_submissions enable row level security;
alter table public.contribution_credits enable row level security;
alter table public.case_entitlements enable row level security;

drop policy if exists premium_case_catalog_metadata_read on public.case_catalog;
create policy premium_case_catalog_metadata_read
  on public.case_catalog for select to anon, authenticated
  using (is_published = true and access_tier = 'premium');

drop policy if exists case_submissions_read_own_or_admin on public.case_submissions;
create policy case_submissions_read_own_or_admin
  on public.case_submissions for select to authenticated
  using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid()) and p.is_admin = true
    )
  );

drop policy if exists case_submissions_insert_own_pending on public.case_submissions;
create policy case_submissions_insert_own_pending
  on public.case_submissions for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and status = 'pending'
    and reviewed_by is null
    and reviewed_at is null
    and reviewer_note is null
  );

drop policy if exists contribution_credits_read_own on public.contribution_credits;
create policy contribution_credits_read_own
  on public.contribution_credits for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists case_entitlements_read_own on public.case_entitlements;
create policy case_entitlements_read_own
  on public.case_entitlements for select to authenticated
  using (user_id = (select auth.uid()));

grant select, insert on public.case_submissions to authenticated;
grant select on public.contribution_credits, public.case_entitlements to authenticated;

-- Bucket privado: el usuario sólo puede subir y consultar sus propios archivos.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('case-submissions', 'case-submissions', false, 5242880, array['application/json','text/plain'])
on conflict (id) do nothing;

drop policy if exists case_submission_upload_own_folder on storage.objects;
create policy case_submission_upload_own_folder
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'case-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists case_submission_read_own_folder on storage.objects;
create policy case_submission_read_own_folder
  on storage.objects for select to authenticated
  using (
    bucket_id = 'case-submissions'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or exists (select 1 from public.profiles p where p.id = (select auth.uid()) and p.is_admin = true)
    )
  );

drop policy if exists case_submission_delete_own_folder on storage.objects;
create policy case_submission_delete_own_folder
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'case-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Sólo el equipo con profiles.is_admin=true puede resolver una aportación.
-- La revisión y la concesión del crédito se confirman en una sola transacción.
create or replace function public.admin_review_case_submission(
  p_submission_id uuid,
  p_decision text,
  p_reviewer_note text default null
)
returns table(submission_id uuid, submission_status text, credit_id uuid)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin boolean;
  v_user_id uuid;
  v_status text;
  v_credit_id uuid;
begin
  if auth.uid() is null then
    raise exception 'authentication_required' using errcode = '42501';
  end if;
  select p.is_admin into v_admin
  from public.profiles p where p.id = auth.uid();
  if coalesce(v_admin, false) is not true then
    raise exception 'admin_required' using errcode = '42501';
  end if;
  if p_decision not in ('approved','rejected') then
    raise exception 'invalid_decision' using errcode = '22023';
  end if;
  if p_reviewer_note is not null and char_length(p_reviewer_note) > 2000 then
    raise exception 'reviewer_note_too_long' using errcode = '22023';
  end if;

  select s.user_id, s.status into v_user_id, v_status
  from public.case_submissions s
  where s.id = p_submission_id
  for update;

  if not found then
    raise exception 'submission_not_found' using errcode = 'P0002';
  end if;
  if v_status <> 'pending' then
    raise exception 'submission_already_reviewed' using errcode = '22023';
  end if;

  update public.case_submissions
  set status = p_decision,
      reviewer_note = nullif(btrim(p_reviewer_note), ''),
      reviewed_by = auth.uid(),
      reviewed_at = now(),
      updated_at = now()
  where id = p_submission_id;

  if p_decision = 'approved' then
    insert into public.contribution_credits(user_id, submission_id)
    values (v_user_id, p_submission_id)
    returning id into v_credit_id;
  end if;

  return query select p_submission_id, p_decision, v_credit_id;
end;
$$;

-- El usuario consume un crédito disponible para desbloquear un caso premium.
-- El entitlement resultante no caduca aunque la suscripción termine.
create or replace function public.redeem_contribution_credit(p_case_key text)
returns table(entitlement_id uuid, unlocked_case_key text, remaining_credits bigint)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_credit public.contribution_credits%rowtype;
  v_entitlement_id uuid;
begin
  if v_user_id is null then
    raise exception 'authentication_required' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.case_catalog c
    where c.case_key = p_case_key
      and c.is_published = true
      and c.access_tier = 'premium'
  ) then
    raise exception 'premium_case_unavailable' using errcode = '22023';
  end if;

  if exists (
    select 1 from public.case_entitlements e
    where e.user_id = v_user_id and e.case_key = p_case_key
  ) then
    raise exception 'case_already_unlocked' using errcode = '23505';
  end if;

  select * into v_credit
  from public.contribution_credits c
  where c.user_id = v_user_id and c.status = 'available'
  order by c.created_at, c.id
  for update skip locked
  limit 1;

  if not found then
    raise exception 'no_available_credit' using errcode = 'P0001';
  end if;

  insert into public.case_entitlements(user_id, case_key, source, submission_id)
  values (v_user_id, p_case_key, 'contribution', v_credit.submission_id)
  returning id into v_entitlement_id;

  update public.contribution_credits
  set status = 'redeemed', redeemed_case_key = p_case_key, redeemed_at = now()
  where id = v_credit.id;

  return query
    select v_entitlement_id, p_case_key,
      (select count(*) from public.contribution_credits c
       where c.user_id = v_user_id and c.status = 'available');
end;
$$;

revoke all on function public.admin_review_case_submission(uuid,text,text) from public, anon;
grant execute on function public.admin_review_case_submission(uuid,text,text) to authenticated;
revoke all on function public.redeem_contribution_credit(text) from public, anon;
grant execute on function public.redeem_contribution_credit(text) to authenticated;

comment on table public.case_submissions is
  'Aportaciones de casos clínicos pendientes de revisión editorial; el archivo original se conserva privado.';
comment on table public.contribution_credits is
  'Un crédito por aportación aprobada; se consume al desbloquear un caso Premium.';
comment on table public.case_entitlements is
  'Desbloqueos permanentes de casos Premium concedidos por aportación o administración.';
