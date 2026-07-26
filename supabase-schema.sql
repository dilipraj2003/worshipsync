-- Run this once in Supabase: Project → SQL Editor → New query → paste → Run.

create table if not exists songs (
  id text primary key,
  payload jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists setlists (
  id text primary key,
  payload jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists members (
  id text primary key,
  payload jsonb not null,
  updated_at timestamptz default now()
);
create table if not exists admin_meta (
  id int primary key default 1,
  payload jsonb not null
);
create table if not exists live_session (
  id int primary key default 1,
  payload jsonb not null
);

alter table songs enable row level security;
alter table setlists enable row level security;
alter table members enable row level security;
alter table admin_meta enable row level security;
alter table live_session enable row level security;

-- ─────────────────────────────────────────────────────────────────
-- IMPORTANT SECURITY NOTE
-- These policies let anyone holding your public anon key read AND
-- write every row. That matches the original app's trust model —
-- the "admin" lock was always just a client-side password prompt,
-- never real server-side auth — but it means a visitor who opens
-- devtools could edit the database directly, bypassing the lock/
-- restrict features entirely. Fine for a small trusted-team app;
-- if that risk matters to you, add Supabase Auth and scope these
-- policies to authenticated users instead of `using (true)`.
-- ─────────────────────────────────────────────────────────────────

create policy "public read songs" on songs for select using (true);
create policy "public write songs" on songs for insert with check (true);
create policy "public update songs" on songs for update using (true);
create policy "public delete songs" on songs for delete using (true);

create policy "public read setlists" on setlists for select using (true);
create policy "public write setlists" on setlists for insert with check (true);
create policy "public update setlists" on setlists for update using (true);
create policy "public delete setlists" on setlists for delete using (true);

create policy "public read members" on members for select using (true);
create policy "public write members" on members for insert with check (true);
create policy "public update members" on members for update using (true);
create policy "public delete members" on members for delete using (true);

create policy "public read admin_meta" on admin_meta for select using (true);
create policy "public write admin_meta" on admin_meta for insert with check (true);
create policy "public update admin_meta" on admin_meta for update using (true);

create policy "public read live_session" on live_session for select using (true);
create policy "public write live_session" on live_session for insert with check (true);
create policy "public update live_session" on live_session for update using (true);

-- Storage bucket for song chart / lyric sheet photos
insert into storage.buckets (id, name, public)
values ('song-images', 'song-images', true)
on conflict (id) do nothing;

create policy "public read song-images" on storage.objects for select
  using (bucket_id = 'song-images');
create policy "public upload song-images" on storage.objects for insert
  with check (bucket_id = 'song-images');
create policy "public update song-images" on storage.objects for update
  using (bucket_id = 'song-images');
