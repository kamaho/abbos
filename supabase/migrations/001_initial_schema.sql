-- Abbos: Initial Schema
-- Profiles, Subscriptions, Payment Events with RLS

create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  display_name text,
  email text,
  premium_status text default 'free' check (premium_status in ('free', 'premium', 'cancelled')),
  premium_expires_at timestamptz,
  stripe_customer_id text unique,
  notification_preferences jsonb default '{"days_before": 1, "weekly_summary": true}'::jsonb,
  preferred_currency text default 'NOK',
  device_token text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile" on public.profiles
  for select using (auth.uid() = id);

create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

create policy "Users can insert own profile" on public.profiles
  for insert with check (auth.uid() = id);

create table public.subscriptions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  name text not null,
  brand text,
  category text not null default 'other',
  price decimal(10,2) not null,
  currency text default 'NOK',
  cadence text not null check (cadence in ('weekly', 'biweekly', 'monthly', 'quarterly', 'biannually', 'yearly')),
  next_payment_date date not null,
  first_payment_date date,
  status text default 'active' check (status in ('active', 'paused', 'cancelled', 'trial')),
  trial_end_date date,
  notes text,
  manage_url text,
  color_hex text default '#0A84FF',
  icon_name text,
  notify_days_before int default 1,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.subscriptions enable row level security;

create policy "Users can CRUD own subscriptions" on public.subscriptions
  for all using (auth.uid() = user_id);

create table public.payment_events (
  id uuid default gen_random_uuid() primary key,
  subscription_id uuid references public.subscriptions(id) on delete cascade not null,
  user_id uuid references public.profiles(id) on delete cascade not null,
  date date not null,
  amount decimal(10,2) not null,
  currency text default 'NOK',
  status text default 'scheduled' check (status in ('scheduled', 'paid', 'skipped', 'failed')),
  notes text,
  created_at timestamptz default now()
);

alter table public.payment_events enable row level security;

create policy "Users can CRUD own payment events" on public.payment_events
  for all using (auth.uid() = user_id);

-- Indexes
create index idx_subscriptions_user on public.subscriptions(user_id);
create index idx_subscriptions_next_payment on public.subscriptions(next_payment_date);
create index idx_subscriptions_status on public.subscriptions(status);
create index idx_payment_events_subscription on public.payment_events(subscription_id);
create index idx_payment_events_date on public.payment_events(date);

-- Auto-update updated_at
create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger subscriptions_updated_at
  before update on public.subscriptions
  for each row execute function update_updated_at();

create trigger profiles_updated_at
  before update on public.profiles
  for each row execute function update_updated_at();

-- Auto-create profile on new auth user
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1))
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
