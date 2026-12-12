-- Minhas Finanças: tabelas e regras de segurança.
-- Rode uma vez no Supabase: SQL Editor > New query > cole tudo > Run.

create table if not exists public.registros (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  col        text not null check (col in ('lanc', 'fixas', 'metas')),
  id         text not null,
  doc        jsonb not null,
  atualizado timestamptz not null default now(),
  primary key (user_id, col, id)
);

create table if not exists public.config (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  doc        jsonb not null,
  atualizado timestamptz not null default now()
);

-- Cada pessoa só vê e altera os próprios dados.
alter table public.registros enable row level security;
alter table public.config    enable row level security;

drop policy if exists "dono le registros"   on public.registros;
drop policy if exists "dono grava registros" on public.registros;
drop policy if exists "dono altera registros" on public.registros;
drop policy if exists "dono apaga registros" on public.registros;
create policy "dono le registros"     on public.registros for select to authenticated using (user_id = auth.uid());
create policy "dono grava registros"  on public.registros for insert to authenticated with check (user_id = auth.uid());
create policy "dono altera registros" on public.registros for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "dono apaga registros"  on public.registros for delete to authenticated using (user_id = auth.uid());

drop policy if exists "dono le config"    on public.config;
drop policy if exists "dono grava config" on public.config;
drop policy if exists "dono altera config" on public.config;
create policy "dono le config"     on public.config for select to authenticated using (user_id = auth.uid());
create policy "dono grava config"  on public.config for insert to authenticated with check (user_id = auth.uid());
create policy "dono altera config" on public.config for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.registros, public.config to authenticated;
revoke all on public.registros, public.config from anon;
