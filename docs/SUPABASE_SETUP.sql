-- PipSlate Challenge | New Supabase project only
begin;
-- Trading Journal — Phase 8 Supabase Postgres Schema & RLS Policies
-- Matches local offline-first Drift UUID-PK soft-delete tables (`docs/SCHEMA.md`).
-- Run this in Supabase SQL Editor before enabling cloud sync in the app.

create extension if not exists pgcrypto;

-- 1. User Preferences Profile
create table if not exists public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  base_currency text not null default 'INR',
  timezone text not null default 'Asia/Kolkata',
  default_risk_pct double precision not null default 1.0,
  default_brokerage double precision not null default 20.0,
  default_stt_pct double precision not null default 0.025,
  default_gst_pct double precision not null default 18.0,
  default_other_charges double precision not null default 0.0,
  auto_sync_interval text not null default 'manual',
  updated_at timestamptz not null default now()
);

-- 2. Accounts
create table if not exists public.accounts (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  broker text,
  market_type text not null default 'mixed',
  currency text not null default 'INR',
  starting_balance double precision not null default 0,
  daily_loss_limit double precision,
  daily_loss_limit_pct double precision,
  max_trades_per_day integer,
  default_risk_pct double precision not null default 1.0,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- 3. Account Transactions (Deposits / Withdrawals)
create table if not exists public.account_transactions (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id text not null references public.accounts(id) on delete cascade,
  type text not null,
  amount double precision not null,
  note text,
  occurred_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- 4. Playbooks
create table if not exists public.playbooks (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text,
  entry_rules text,
  exit_rules text,
  ideal_conditions text,
  color_hex text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- 5. Trades
create table if not exists public.trades (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id text not null references public.accounts(id) on delete cascade,
  playbook_id text references public.playbooks(id) on delete set null,
  symbol text not null,
  market text not null,
  sector text,
  direction text not null,
  status text not null default 'closed',
  entry_price double precision not null,
  exit_price double precision,
  quantity double precision not null,
  lot_size double precision,
  stop_loss double precision,
  take_profit double precision,
  entry_at timestamptz not null,
  exit_at timestamptz,
  brokerage double precision not null default 0,
  stt double precision not null default 0,
  gst double precision not null default 0,
  other_charges double precision not null default 0,
  slippage double precision not null default 0,
  gross_pnl double precision not null default 0,
  net_pnl double precision not null default 0,
  r_multiple double precision,
  pre_mood text,
  post_mood text,
  discipline_score integer,
  rationale text,
  notes text,
  external_ref text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- 6. Trade Attachments (linked to private Storage bucket `screenshots`)
create table if not exists public.attachments (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trade_id text not null references public.trades(id) on delete cascade,
  kind text not null default 'entry_chart',
  storage_path text not null,
  caption text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- Row Level Security (strict per-user isolation)
alter table public.user_profiles enable row level security;
alter table public.accounts enable row level security;
alter table public.account_transactions enable row level security;
alter table public.playbooks enable row level security;
alter table public.trades enable row level security;
alter table public.attachments enable row level security;

create policy "own_profile" on public.user_profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "own_accounts" on public.accounts
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own_transactions" on public.account_transactions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own_playbooks" on public.playbooks
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own_trades" on public.trades
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own_attachments" on public.attachments
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Private Storage bucket for chart screenshots: `<user_id>/<filename>`
insert into storage.buckets (id, name, public)
values ('screenshots', 'screenshots', false)
on conflict (id) do nothing;

create policy "own_screenshots_storage" on storage.objects
  for all using (
    bucket_id = 'screenshots'
    and auth.uid()::text = (storage.foldername(name))[1]
  )
  with check (
    bucket_id = 'screenshots'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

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

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.user_profiles to authenticated;
grant select, delete on public.accounts, public.account_transactions, public.playbooks, public.trades to authenticated;
commit;
select 'PipSlate setup complete' as status;
