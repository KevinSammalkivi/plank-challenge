-- ============================================
-- PLANK CHALLENGE - Supabase SQL Setup
-- Kopeeri see Supabase SQL Editorisse ja vajuta "Run"
-- ============================================

-- 1. Osalejate tabel
create table participants (
  id uuid default gen_random_uuid() primary key,
  name text not null unique,
  name_lower text not null unique,
  pin_hash text not null,
  created_at timestamptz default now()
);

-- 2. Plangu sissekanded (mitu korda päevas lubatud!)
create table plank_entries (
  id uuid default gen_random_uuid() primary key,
  participant_id uuid references participants(id) on delete cascade,
  day_index int not null check (day_index >= 0 and day_index < 14),
  seconds int not null check (seconds > 0 and seconds <= 3600),
  photo_url text,
  created_at timestamptz default now()
);

-- 3. Fotode bucket
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict do nothing;

-- 4. Storage policies
create policy "Anyone can upload photos"
on storage.objects for insert
with check (bucket_id = 'photos');

create policy "Anyone can view photos"
on storage.objects for select
using (bucket_id = 'photos');

-- 5. RLS
alter table participants enable row level security;
alter table plank_entries enable row level security;

create policy "Anyone can read participants"
on participants for select using (true);

create policy "Anyone can insert participants"
on participants for insert with check (true);

create policy "Anyone can read entries"
on plank_entries for select using (true);

create policy "Anyone can insert entries"
on plank_entries for insert with check (true);

create policy "Anyone can delete own entries"
on plank_entries for delete using (true);
