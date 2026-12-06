-- Lectures en ligne (PLAN_V6 phase 49) : séries lues en ligne (scans, webtoons),
-- hors collection. Seules les adresses partagées par l'utilisateur sont gardées
-- (dernière adresse lue, motif appris : domaine + chemin de la série).
-- Mêmes règles que les autres tables (trigger, RLS par user_id).
-- À appliquer AVANT d'installer la version de l'appli qui synchronise cette table :
-- sinon la synchro échoue (table inconnue).

create table if not exists public.online_reads (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  server_updated_at timestamptz not null default now(),
  title text not null,
  kind text not null default 'manga'
    check (kind in ('manga', 'manhwa', 'manhua', 'webtoon')),
  last_chapter text,
  read_at timestamptz,
  status text not null default 'reading'
    check (status in ('reading', 'caught_up', 'paused', 'dropped')),
  last_url text,
  url_pattern text,
  anilist_id text,
  manga_updates_id text,
  latest_chapter text,
  series_id uuid,
  notes text
);

create index if not exists online_reads_user_sync_idx
  on public.online_reads (user_id, server_updated_at);

drop trigger if exists online_reads_sync on public.online_reads;
create trigger online_reads_sync before insert or update on public.online_reads
  for each row execute function public.dupe_sync_row();

alter table public.online_reads enable row level security;

drop policy if exists "own online reads: read" on public.online_reads;
create policy "own online reads: read" on public.online_reads
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "own online reads: insert" on public.online_reads;
create policy "own online reads: insert" on public.online_reads
  for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "own online reads: update" on public.online_reads;
create policy "own online reads: update" on public.online_reads
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

revoke all on public.online_reads from anon;
grant select, insert, update on public.online_reads to authenticated;
