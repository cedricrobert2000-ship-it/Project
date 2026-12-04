-- DOPER : une ligne par profil et par compte. À coller une fois dans Supabase → SQL Editor → Run.
create table if not exists public.doper_profiles (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  profile_id text not null,
  name text,
  state jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, profile_id)
);

-- Chacun ne voit et ne modifie que ses propres lignes.
alter table public.doper_profiles enable row level security;

drop policy if exists "doper select own" on public.doper_profiles;
drop policy if exists "doper insert own" on public.doper_profiles;
drop policy if exists "doper update own" on public.doper_profiles;
drop policy if exists "doper delete own" on public.doper_profiles;

create policy "doper select own" on public.doper_profiles
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "doper insert own" on public.doper_profiles
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "doper update own" on public.doper_profiles
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "doper delete own" on public.doper_profiles
  for delete to authenticated using ((select auth.uid()) = user_id);
