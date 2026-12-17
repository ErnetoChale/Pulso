-- Pulso · Supabase foundation
-- Apply in Supabase SQL Editor. Never put service/secret keys in the browser.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  is_admin boolean not null default false
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_code text not null default 'pro_monthly',
  status text not null default 'pending' check (status in ('pending','active','expired','rejected','cancelled')),
  amount_mxn integer not null check (amount_mxn > 0),
  starts_at timestamptz,
  ends_at timestamptz,
  verified_by uuid references auth.users(id),
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  constraint valid_subscription_dates check (ends_at is null or starts_at is null or ends_at > starts_at)
);
create index if not exists subscriptions_user_status_idx on public.subscriptions(user_id,status,ends_at desc);

create table if not exists public.payment_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subscription_id uuid references public.subscriptions(id) on delete set null,
  reference_code text not null unique default upper(substr(encode(gen_random_bytes(8),'hex'),1,12)),
  amount_mxn integer not null check (amount_mxn > 0),
  proof_path text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references auth.users(id),
  reviewer_note text
);
create index if not exists payment_requests_user_idx on public.payment_requests(user_id,submitted_at desc);

create table if not exists public.case_catalog (
  case_key text primary key,
  title text not null,
  specialty text,
  difficulty text,
  access_tier text not null default 'free' check (access_tier in ('free','premium')),
  content_path text,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists case_catalog_access_idx on public.case_catalog(access_tier,is_published);

create table if not exists public.activity_events (
  id bigint generated always as identity primary key,
  session_id uuid not null,
  user_id uuid references auth.users(id) on delete set null,
  event_type text not null check (event_type in ('case_started','case_completed')),
  case_key text,
  duration_seconds integer check (duration_seconds is null or duration_seconds between 0 and 86400),
  outcome text,
  created_at timestamptz not null default now()
);
create index if not exists activity_events_created_idx on public.activity_events(created_at desc);
create index if not exists activity_events_session_idx on public.activity_events(session_id,created_at);

-- Create a profile automatically; role/admin status is never accepted from the client.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name',''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.subscriptions enable row level security;
alter table public.payment_requests enable row level security;
alter table public.case_catalog enable row level security;
alter table public.activity_events enable row level security;

-- Users can read their own profile; no client-side role changes.
drop policy if exists "profile_select_self" on public.profiles;
create policy "profile_select_self" on public.profiles for select to authenticated using (id = (select auth.uid()));

-- Users can see their own subscription and payment request status.
drop policy if exists "subscriptions_select_self" on public.subscriptions;
create policy "subscriptions_select_self" on public.subscriptions for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "payment_requests_select_self" on public.payment_requests;
create policy "payment_requests_select_self" on public.payment_requests for select to authenticated using (user_id = (select auth.uid()));

-- Users may submit a payment request, but cannot approve it or activate a subscription.
drop policy if exists "payment_requests_insert_self" on public.payment_requests;
create policy "payment_requests_insert_self" on public.payment_requests for insert to authenticated
with check (user_id = (select auth.uid()) and status = 'pending' and reviewed_at is null and reviewed_by is null);

-- Only published free case metadata is visible through the public browser API.
drop policy if exists "free_case_catalog_read" on public.case_catalog;
create policy "free_case_catalog_read" on public.case_catalog for select to anon, authenticated
using (is_published = true and access_tier = 'free');

-- Anonymous and authenticated clients may append minimal usage events only.
drop policy if exists "activity_events_insert" on public.activity_events;
create policy "activity_events_insert" on public.activity_events for insert to anon, authenticated
with check (
  (user_id is null or user_id = (select auth.uid()))
  and event_type in ('case_started','case_completed')
  and (outcome is null or length(outcome) <= 80)
);

-- Private buckets: proof documents and premium case payloads are never public.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values
 ('payment-proofs','payment-proofs',false,5242880,array['image/jpeg','image/png','application/pdf']),
 ('premium-cases','premium-cases',false,10485760,array['application/json'])
on conflict (id) do update set public = false;

drop policy if exists "payment_proof_upload_own_folder" on storage.objects;
create policy "payment_proof_upload_own_folder" on storage.objects for insert to authenticated
with check (
  bucket_id = 'payment-proofs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "payment_proof_read_own_folder" on storage.objects;
create policy "payment_proof_read_own_folder" on storage.objects for select to authenticated
using (
  bucket_id = 'payment-proofs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- No browser policy for premium-cases: Edge Functions with server-side authorization serve them.
-- Admin-only review/approval and premium access are intentionally server-side operations.
