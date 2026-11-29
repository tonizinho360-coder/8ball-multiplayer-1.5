-- Execute no SQL Editor do Supabase para criar o armazenamento permanente das ligas.
create table if not exists public.eightball_leagues (
  id text primary key,
  leagues jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
-- Atualiza timestamp a cada gravação/upsert.
create or replace function public.touch_eightball_leagues_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;
drop trigger if exists eightball_leagues_touch on public.eightball_leagues;
create trigger eightball_leagues_touch before update on public.eightball_leagues
for each row execute function public.touch_eightball_leagues_updated_at();
-- O servidor usa Service Role Key. Não exponha essa chave no HTML/app.
