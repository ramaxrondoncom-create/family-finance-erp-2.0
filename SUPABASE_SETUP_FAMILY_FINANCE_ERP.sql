-- FAMILY FINANCE ERP 7.0 — Supabase / PostgreSQL
-- Execute no SQL Editor do projeto Supabase.
-- A tabela armazena um documento JSON por usuário autenticado.
-- RLS impede que um usuário leia ou altere os dados de outro usuário.

create table if not exists public.family_finance_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  version bigint not null default 1,
  updated_at timestamptz not null default now(),
  constraint family_finance_payload_object check (jsonb_typeof(payload) = 'object'),
  constraint family_finance_version_positive check (version > 0)
);

alter table public.family_finance_data enable row level security;

drop policy if exists "Users can read own finance data" on public.family_finance_data;
create policy "Users can read own finance data"
  on public.family_finance_data for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own finance data" on public.family_finance_data;
create policy "Users can insert own finance data"
  on public.family_finance_data for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own finance data" on public.family_finance_data;
create policy "Users can update own finance data"
  on public.family_finance_data for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own finance data" on public.family_finance_data;
create policy "Users can delete own finance data"
  on public.family_finance_data for delete
  to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.family_finance_data to authenticated;

-- Habilita eventos UPDATE para atualização em tempo real entre dispositivos.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'family_finance_data'
  ) then
    alter publication supabase_realtime add table public.family_finance_data;
  end if;
end $$;
