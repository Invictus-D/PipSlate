-- Run after SUPABASE_SCHEMA.sql. Old tables remain available for reading.
create table if not exists public.journal_records (
  user_id uuid not null references auth.users(id) on delete cascade,
  record_key text not null,
  updated_at timestamptz not null,
  payload jsonb not null,
  primary key (user_id,record_key)
);
alter table public.journal_records enable row level security;
drop policy if exists own_journal_records on public.journal_records;
create policy own_journal_records on public.journal_records
for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
grant select, insert, update, delete on public.journal_records to authenticated;

create or replace function public.guard_journal_update() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.updated_at <= old.updated_at then
    raise exception 'A newer journal record exists. Sync again.';
  end if;
  return new;
end;
$$;
drop trigger if exists protect_journal_updates on public.journal_records;
create trigger protect_journal_updates before update on public.journal_records
for each row execute function public.guard_journal_update();
