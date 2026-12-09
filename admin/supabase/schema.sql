-- Aurum admin: run this once in Supabase > SQL Editor.
-- Then add yourself:  insert into admins(email) values ('you@example.com');
-- and create that user in Supabase > Authentication > Users (email + password).

create table if not exists admins (email text primary key);

create or replace function is_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from admins where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;

create table if not exists app_config (key text primary key, value text not null default '');

create table if not exists announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  kind text not null default 'news' check (kind in ('news', 'update', 'tip')),
  link text,
  published boolean not null default false,
  published_at timestamptz not null default now(),
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists metrics_daily (
  date date primary key,
  installs int not null default 0,
  uninstalls int not null default 0,
  active_installs int not null default 0,
  rating_avg numeric,
  ratings_count int not null default 0,
  crashes int not null default 0
);

create table if not exists feedback (
  id uuid primary key default gen_random_uuid(),
  message text not null check (char_length(message) between 3 and 1000),
  contact text check (contact is null or char_length(contact) <= 120),
  app_version text check (app_version is null or char_length(app_version) <= 20),
  resolved boolean not null default false,
  created_at timestamptz not null default now()
);

alter table admins enable row level security;
alter table app_config enable row level security;
alter table announcements enable row level security;
alter table metrics_daily enable row level security;
alter table feedback enable row level security;

-- Admins: full access to everything.
create policy admins_all on admins for all using (is_admin()) with check (is_admin());
create policy config_admin on app_config for all using (is_admin()) with check (is_admin());
create policy ann_admin on announcements for all using (is_admin()) with check (is_admin());
create policy metrics_admin on metrics_daily for all using (is_admin()) with check (is_admin());
create policy feedback_admin on feedback for all using (is_admin()) with check (is_admin());

-- Public: /api/content reads published items and the 4 public config keys only.
create policy config_public on app_config for select using (key in ('min_version', 'latest_version', 'update_url', 'message'));
create policy ann_public on announcements for select using (published and (expires_at is null or expires_at > now()));

-- Public: the app can only INSERT feedback (never read it), and only unresolved rows.
create policy feedback_insert on feedback for insert to anon with check (resolved = false);
