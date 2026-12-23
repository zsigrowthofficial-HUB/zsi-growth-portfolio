-- ZSI Growth — contact-form leads table.
-- Run this once in Supabase Dashboard -> SQL Editor -> New query -> Run.
create table if not exists public.leads (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text check (char_length(name) <= 120),
  service    text check (char_length(service) <= 120),
  message    text check (char_length(message) <= 2000),
  channel    text check (channel in ('whatsapp', 'email')),
  source     text default 'zsi-growth-portfolio'
);

alter table public.leads enable row level security;

-- The public website (anon role) may INSERT a lead only.
-- It cannot read, update or delete leads. You read them in the
-- Supabase Dashboard (Table Editor) while signed in.
drop policy if exists "anon can insert leads" on public.leads;
create policy "anon can insert leads"
  on public.leads
  for insert
  to anon
  with check (true);
