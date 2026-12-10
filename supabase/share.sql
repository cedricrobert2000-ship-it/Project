-- DOPER : lien de partage en lecture seule. À coller une fois dans Supabase → SQL Editor → Run
-- (après schema.sql). Un lien par profil ; le supprimer coupe l'accès immédiatement.
create table if not exists public.doper_shares (
  token text primary key default replace(gen_random_uuid()::text, '-', ''),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  profile_id text not null,
  created_at timestamptz not null default now(),
  unique (user_id, profile_id)
);

-- Le propriétaire gère ses liens ; personne d'autre ne peut lister les liens.
alter table public.doper_shares enable row level security;
drop policy if exists "share select own" on public.doper_shares;
drop policy if exists "share insert own" on public.doper_shares;
drop policy if exists "share delete own" on public.doper_shares;
create policy "share select own" on public.doper_shares
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "share insert own" on public.doper_shares
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "share delete own" on public.doper_shares
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Lecture d'un profil partagé, uniquement avec le jeton exact. Aucune écriture possible.
create or replace function public.doper_shared(t text)
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object('name', p.name, 'state', p.state, 'updated_at', p.updated_at)
  from public.doper_shares s
  join public.doper_profiles p on p.user_id = s.user_id and p.profile_id = s.profile_id
  where s.token = t and length(t) >= 32;
$$;
revoke all on function public.doper_shared(text) from public;
grant execute on function public.doper_shared(text) to anon, authenticated;
