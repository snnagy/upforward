-- UPFORWARD : table du classement en direct (Supabase, offre gratuite)
-- À exécuter une seule fois dans Supabase > SQL Editor (ou via l'API de gestion).

create table if not exists public.scores (
  id         bigint generated always as identity primary key,
  level      text        not null,          -- ex. 'v3-0' … 'v3-39'
  name       text        not null,          -- pseudo du joueur (2 à 12 caractères)
  time_ms    integer     not null,          -- temps du niveau en millisecondes
  gems       integer     not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists scores_level_time on public.scores (level, time_ms);

alter table public.scores enable row level security;

-- Droits du rôle public (les nouveaux projets Supabase ne les donnent plus automatiquement)
grant select, insert on public.scores to anon;

drop policy if exists "lecture publique" on public.scores;
create policy "lecture publique" on public.scores
  for select to anon using (true);

drop policy if exists "envoi de score" on public.scores;
create policy "envoi de score" on public.scores
  for insert to anon with check (
    char_length(name) between 2 and 12
    and name ~ '^[A-Z0-9_ -]+$'
    and time_ms between 5000 and 3600000
    and gems between 0 and 100
    and level ~ '^v3-[0-9]{1,2}$'
  );

-- Meilleur temps de chaque joueur, par niveau (c'est ce que le jeu affiche)
create or replace view public.best_scores as
  select distinct on (level, name) level, name, time_ms, gems, created_at
  from public.scores
  order by level, name, time_ms asc;

grant select on public.best_scores to anon;
