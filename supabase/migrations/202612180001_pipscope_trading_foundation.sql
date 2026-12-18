create extension if not exists pgcrypto;

create type public.bridge_status as enum ('unpaired','pairing','connected','stale','disconnected','revoked');
create type public.trade_order_status as enum ('draft','pending_approval','rejected','expired','approved','claimed','submitting','executed','partially_filled','failed','unknown_requires_reconciliation','cancelled');

create table public.trading_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  broker text not null default 'deriv_mt5',
  account_login text not null,
  account_server text not null,
  account_currency text not null,
  environment text not null check (environment in ('demo','real')),
  created_at timestamptz not null default now(),
  unique(user_id, account_login, account_server)
);

create table public.bridge_devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid not null references public.trading_accounts(id) on delete cascade,
  device_name text not null,
  token_hash text not null unique,
  status public.bridge_status not null default 'unpaired',
  last_seen_at timestamptz,
  terminal_version text,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

create table public.instruments (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.trading_accounts(id) on delete cascade,
  broker_symbol text not null,
  display_name text,
  category text,
  digits integer,
  point_size numeric,
  tick_size numeric,
  tick_value numeric,
  contract_size numeric,
  volume_min numeric,
  volume_max numeric,
  volume_step numeric,
  stops_level integer,
  trade_mode integer,
  observed_at timestamptz not null default now(),
  metadata jsonb not null default '{}'::jsonb,
  unique(account_id, broker_symbol)
);

create table public.trade_signals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid references public.trading_accounts(id) on delete set null,
  broker_symbol text not null,
  direction text not null check (direction in ('buy','sell','wait')),
  timeframe text not null,
  strategy_id text not null,
  strategy_version text not null,
  confluence_score numeric,
  rationale jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.trade_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid not null references public.trading_accounts(id) on delete cascade,
  signal_id uuid references public.trade_signals(id) on delete set null,
  broker_symbol text not null,
  side text not null check (side in ('buy','sell')),
  order_type text not null,
  volume numeric not null check (volume > 0),
  requested_price numeric,
  stop_loss numeric,
  take_profit numeric,
  max_deviation_points integer not null default 20,
  risk_amount numeric,
  risk_currency text,
  status public.trade_order_status not null default 'draft',
  idempotency_key uuid not null default gen_random_uuid(),
  approval_expires_at timestamptz,
  approved_at timestamptz,
  claimed_by uuid references public.bridge_devices(id),
  claim_expires_at timestamptz,
  broker_order_ticket bigint,
  broker_deal_ticket bigint,
  broker_position_ticket bigint,
  broker_retcode integer,
  fill_price numeric,
  filled_volume numeric,
  failure_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(idempotency_key)
);

create table public.open_positions (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.trading_accounts(id) on delete cascade,
  broker_ticket bigint not null,
  broker_symbol text not null,
  side text not null,
  volume numeric not null,
  entry_price numeric,
  current_price numeric,
  stop_loss numeric,
  take_profit numeric,
  profit numeric,
  updated_at timestamptz not null default now(),
  unique(account_id, broker_ticket)
);

create table public.execution_logs (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid references public.trading_accounts(id) on delete set null,
  order_id uuid references public.trade_orders(id) on delete set null,
  device_id uuid references public.bridge_devices(id) on delete set null,
  event_type text not null,
  broker_retcode integer,
  detail jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.risk_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  max_risk_percent numeric not null default 0.5 check (max_risk_percent > 0 and max_risk_percent <= 2),
  max_daily_loss_percent numeric not null default 2 check (max_daily_loss_percent > 0 and max_daily_loss_percent <= 5),
  max_open_positions integer not null default 3 check (max_open_positions between 1 and 20),
  max_spread_points integer not null default 50,
  require_stop_loss boolean not null default true,
  demo_only boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.trading_accounts enable row level security;
alter table public.bridge_devices enable row level security;
alter table public.instruments enable row level security;
alter table public.trade_signals enable row level security;
alter table public.trade_orders enable row level security;
alter table public.open_positions enable row level security;
alter table public.execution_logs enable row level security;
alter table public.risk_settings enable row level security;

create policy "users view own trading accounts" on public.trading_accounts for select using (auth.uid() = user_id);
create policy "users create own trading accounts" on public.trading_accounts for insert with check (auth.uid() = user_id);
create policy "users view own bridge devices" on public.bridge_devices for select using (auth.uid() = user_id);
create policy "users view own instruments" on public.instruments for select using (exists(select 1 from public.trading_accounts a where a.id=account_id and a.user_id=auth.uid()));
create policy "users view own signals" on public.trade_signals for select using (auth.uid() = user_id);
create policy "users create own signals" on public.trade_signals for insert with check (auth.uid() = user_id);
create policy "users view own trade orders" on public.trade_orders for select using (auth.uid() = user_id);
create policy "users create own trade proposals" on public.trade_orders for insert with check (auth.uid() = user_id and status in ('draft','pending_approval'));
-- No browser UPDATE/DELETE policy: approval and execution state transitions belong to trusted Edge Functions only.
create policy "users view own positions" on public.open_positions for select using (exists(select 1 from public.trading_accounts a where a.id=account_id and a.user_id=auth.uid()));
create policy "users view own execution logs" on public.execution_logs for select using (auth.uid() = user_id);
create policy "users view own risk settings" on public.risk_settings for select using (auth.uid() = user_id);
create policy "users create own risk settings" on public.risk_settings for insert with check (auth.uid() = user_id);
create policy "users update own risk settings" on public.risk_settings for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create index trade_orders_claim_idx on public.trade_orders(status, created_at) where status='approved';
create index instruments_account_symbol_idx on public.instruments(account_id, broker_symbol);
create index execution_logs_order_idx on public.execution_logs(order_id, created_at desc);

comment on table public.trade_orders is 'Manual-approval queue. Bridge-only state transitions must be enforced by trusted Edge Functions; never allow browser clients to mark orders executed.';
comment on column public.bridge_devices.token_hash is 'Hash of a high-entropy per-device secret. Raw bridge token must never be stored.';
