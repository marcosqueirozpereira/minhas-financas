-- Proteções extras para o app aberto a qualquer pessoa.
-- Rode depois do schema.sql. Pode rodar de novo sem problema.

-- Limites de tamanho: impedem que alguém encha o banco com registros gigantes.
alter table public.registros drop constraint if exists registros_id_tam;
alter table public.registros add constraint registros_id_tam check (char_length(id) between 1 and 64);
alter table public.registros drop constraint if exists registros_doc_tam;
alter table public.registros add constraint registros_doc_tam check (pg_column_size(doc) <= 16384 and jsonb_typeof(doc) = 'object');
alter table public.config drop constraint if exists config_doc_tam;
alter table public.config add constraint config_doc_tam check (pg_column_size(doc) <= 262144 and jsonb_typeof(doc) = 'object');

-- Limite de registros por pessoa (bem acima do uso normal: ~400 por mês).
create or replace function public.limite_registros() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.registros where user_id = new.user_id) >= 50000 then
    raise exception 'Limite de registros atingido';
  end if;
  return new;
end $$;
revoke all on function public.limite_registros() from public, anon, authenticated;
drop trigger if exists limite_registros on public.registros;
create trigger limite_registros before insert on public.registros
  for each row execute function public.limite_registros();

-- Data de atualização sempre do servidor.
create or replace function public.marca_atualizado() returns trigger
language plpgsql set search_path = '' as $$
begin new.atualizado := now(); return new; end $$;
revoke all on function public.marca_atualizado() from public, anon, authenticated;
drop trigger if exists marca_atualizado on public.registros;
create trigger marca_atualizado before insert or update on public.registros
  for each row execute function public.marca_atualizado();
drop trigger if exists marca_atualizado on public.config;
create trigger marca_atualizado before insert or update on public.config
  for each row execute function public.marca_atualizado();
