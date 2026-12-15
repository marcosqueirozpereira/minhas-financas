-- Sugestões e erros enviados de dentro do app.
-- Cada pessoa só envia (e vê) as próprias mensagens; o dono do projeto lê todas no Table Editor.
create table if not exists public.feedback (
  id      bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  email   text,
  tipo    text not null check (tipo in ('sugestao', 'erro', 'elogio')),
  texto   text not null check (char_length(texto) between 3 and 2000),
  tela    text check (char_length(tela) <= 40),
  versao  text check (char_length(versao) <= 20),
  agente  text check (char_length(agente) <= 200),
  lido    boolean not null default false,
  criado  timestamptz not null default now()
);
alter table public.feedback enable row level security;
drop policy if exists "envia feedback" on public.feedback;
drop policy if exists "le proprio feedback" on public.feedback;
create policy "envia feedback" on public.feedback for insert to authenticated with check (user_id = (select auth.uid()));
create policy "le proprio feedback" on public.feedback for select to authenticated using (user_id = (select auth.uid()));
grant select, insert on public.feedback to authenticated;
revoke all on public.feedback from anon;

-- Preenche o e-mail, marca como não lido e limita a 20 mensagens por pessoa por dia.
create or replace function public.feedback_antes() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.feedback where user_id = new.user_id and criado > now() - interval '1 day') >= 20 then
    raise exception 'Limite de mensagens por dia atingido';
  end if;
  new.email := (select email from auth.users where id = new.user_id);
  new.lido := false;
  new.criado := now();
  return new;
end $$;
revoke all on function public.feedback_antes() from public, anon, authenticated;
drop trigger if exists feedback_antes on public.feedback;
create trigger feedback_antes before insert on public.feedback
  for each row execute function public.feedback_antes();
