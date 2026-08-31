-- AI Face Analyzer — Supabase schema
-- Run this once in: Supabase Dashboard -> SQL Editor -> New query -> paste -> Run
-- This script is completely SAFE and IDEMPOTENT. You can run it multiple times without losing data.

-- ─────────────────────────────────────────────────────────────────
-- 1. profiles (one row per user, extends auth.users)
-- ─────────────────────────────────────────────────────────────────
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default '',
  avatar_url text,
  is_pro boolean not null default false,
  created_at timestamptz not null default now()
);

-- Safely add columns in case the table already existed without them
alter table public.profiles add column if not exists is_pro boolean not null default false;
alter table public.profiles add column if not exists name text not null default '';
alter table public.profiles add column if not exists avatar_url text;

alter table public.profiles enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles for select using (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles for insert with check (auth.uid() = id);

-- Prevent unauthorized client-side tampering with is_pro
create or replace function public.prevent_is_pro_client_update()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.is_pro <> old.is_pro and current_user not in ('service_role', 'postgres') then
    raise exception 'Unauthorized: is_pro can only be modified by secure server procedures.';
  end if;
  return new;
end;
$$;

drop trigger if exists lock_is_pro_trigger on public.profiles;
create trigger lock_is_pro_trigger
  before update on public.profiles
  for each row execute function public.prevent_is_pro_client_update();

-- Auto-create a profiles row whenever someone signs up
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', ''),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─────────────────────────────────────────────────────────────────
-- 2. scan_results
-- ─────────────────────────────────────────────────────────────────
create table if not exists public.scan_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  image_path text,
  scanned_at timestamptz not null default now(),
  overall_score double precision,
  overall_label text,
  overall_summary text,
  age jsonb,
  gender jsonb,
  celebrity_match jsonb,
  face_shape jsonb,
  resemblance jsonb,
  symmetry jsonb,
  beauty_score jsonb,
  is_saved boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.scan_results add column if not exists is_saved boolean not null default false;

alter table public.scan_results enable row level security;

drop policy if exists "scan_results_select_own" on public.scan_results;
create policy "scan_results_select_own" on public.scan_results for select using (auth.uid() = user_id);

drop policy if exists "scan_results_insert_own" on public.scan_results;
create policy "scan_results_insert_own" on public.scan_results for insert with check (auth.uid() = user_id);

drop policy if exists "scan_results_update_own" on public.scan_results;
create policy "scan_results_update_own" on public.scan_results for update using (auth.uid() = user_id);

drop policy if exists "scan_results_delete_own" on public.scan_results;
create policy "scan_results_delete_own" on public.scan_results for delete using (auth.uid() = user_id);

create index if not exists scan_results_user_id_idx on public.scan_results(user_id);
create index if not exists scan_results_saved_idx on public.scan_results(user_id, is_saved) where is_saved = true;

-- ─────────────────────────────────────────────────────────────────
-- 3. usage_limits
-- ─────────────────────────────────────────────────────────────────
create table if not exists public.usage_limits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  feature text not null,
  count int not null default 0 check (count >= 0),
  week_start date not null,
  unique (user_id, feature, week_start)
);

alter table public.usage_limits enable row level security;

drop policy if exists "usage_limits_select_own" on public.usage_limits;
create policy "usage_limits_select_own" on public.usage_limits for select using (auth.uid() = user_id);

drop policy if exists "usage_limits_insert_own" on public.usage_limits;
create policy "usage_limits_insert_own" on public.usage_limits for insert with check (auth.uid() = user_id);

drop policy if exists "usage_limits_update_own" on public.usage_limits;
create policy "usage_limits_update_own" on public.usage_limits for update using (auth.uid() = user_id);

create index if not exists usage_limits_user_feature_idx on public.usage_limits(user_id, feature, week_start);

-- ─────────────────────────────────────────────────────────────────
-- 4. feedbacks
-- ─────────────────────────────────────────────────────────────────
create table if not exists public.feedbacks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  category text not null,
  message text not null,
  rating int check (rating >= 1 and rating <= 5),
  created_at timestamptz not null default now()
);

alter table public.feedbacks enable row level security;

drop policy if exists "feedbacks_insert_own" on public.feedbacks;
create policy "feedbacks_insert_own" on public.feedbacks for insert with check (auth.uid() = user_id or user_id is null);

drop policy if exists "feedbacks_select_own" on public.feedbacks;
create policy "feedbacks_select_own" on public.feedbacks for select using (auth.uid() = user_id);

