-- Pulso · Sincronización del espacio de trabajo por cuenta
-- Cada usuario solo puede leer y modificar la fila cuyo user_id coincide con auth.uid().

create table if not exists public.user_workspaces (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint user_workspaces_data_object check (jsonb_typeof(data) = 'object')
);

alter table public.user_workspaces enable row level security;
grant select, insert, update on public.user_workspaces to authenticated;

drop policy if exists "user_workspaces_select_self" on public.user_workspaces;
create policy "user_workspaces_select_self" on public.user_workspaces
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "user_workspaces_insert_self" on public.user_workspaces;
create policy "user_workspaces_insert_self" on public.user_workspaces
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "user_workspaces_update_self" on public.user_workspaces;
create policy "user_workspaces_update_self" on public.user_workspaces
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create index if not exists user_workspaces_updated_idx
  on public.user_workspaces(updated_at desc);
