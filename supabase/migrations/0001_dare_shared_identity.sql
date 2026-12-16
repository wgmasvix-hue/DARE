-- DARE shared identity foundation
-- Apply only to the canonical DARE Supabase project after reviewing policies.
-- Supabase Auth remains the identity authority; never store passwords here.

create table if not exists public.dare_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  preferred_language text not null default 'en',
  country_code text,
  learner_stage text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.dare_app_access (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  app_key text not null check (app_key in ('schools','library','higher-learning','skills','bernice')),
  role text not null default 'learner' check (role in ('learner','teacher','institution_admin','content_editor','platform_admin')),
  status text not null default 'active' check (status in ('active','pending','suspended')),
  created_at timestamptz not null default now(),
  unique (user_id, app_key)
);

create table if not exists public.dare_learning_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  app_key text not null check (app_key in ('schools','library','higher-learning','skills','bernice')),
  course_key text,
  learning_item_key text not null,
  progress_percent numeric(5,2) not null default 0 check (progress_percent between 0 and 100),
  status text not null default 'in_progress' check (status in ('not_started','in_progress','completed')),
  last_activity_at timestamptz not null default now(),
  metadata jsonb not null default '{}'::jsonb,
  unique (user_id, app_key, learning_item_key)
);

create table if not exists public.dare_learning_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  app_key text not null check (app_key in ('schools','library','higher-learning','skills','bernice')),
  event_type text not null,
  resource_key text,
  occurred_at timestamptz not null default now(),
  metadata jsonb not null default '{}'::jsonb
);

create index if not exists dare_learning_progress_user_app_idx
  on public.dare_learning_progress(user_id, app_key);
create index if not exists dare_learning_events_user_time_idx
  on public.dare_learning_events(user_id, occurred_at desc);

alter table public.dare_profiles enable row level security;
alter table public.dare_app_access enable row level security;
alter table public.dare_learning_progress enable row level security;
alter table public.dare_learning_events enable row level security;

-- Learners can read and update only their own profile.
drop policy if exists "Learners read own DARE profile" on public.dare_profiles;
create policy "Learners read own DARE profile"
  on public.dare_profiles for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Learners create own DARE profile" on public.dare_profiles;
create policy "Learners create own DARE profile"
  on public.dare_profiles for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Learners update own DARE profile" on public.dare_profiles;
create policy "Learners update own DARE profile"
  on public.dare_profiles for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Learners read own app access" on public.dare_app_access;
create policy "Learners read own app access"
  on public.dare_app_access for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Learners read own progress" on public.dare_learning_progress;
create policy "Learners read own progress"
  on public.dare_learning_progress for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Learners create own progress" on public.dare_learning_progress;
create policy "Learners create own progress"
  on public.dare_learning_progress for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Learners update own progress" on public.dare_learning_progress;
create policy "Learners update own progress"
  on public.dare_learning_progress for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Learners read own learning events" on public.dare_learning_events;
create policy "Learners read own learning events"
  on public.dare_learning_events for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Learners record own learning events" on public.dare_learning_events;
create policy "Learners record own learning events"
  on public.dare_learning_events for insert to authenticated
  with check (auth.uid() = user_id);

grant select, insert, update on public.dare_profiles to authenticated;
grant select on public.dare_app_access to authenticated;
grant select, insert, update on public.dare_learning_progress to authenticated;
grant select, insert on public.dare_learning_events to authenticated;
