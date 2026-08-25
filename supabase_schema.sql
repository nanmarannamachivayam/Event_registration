-- Run this in the Supabase SQL Editor.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.event_registrations (
  ticket_id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  event_id text not null,
  event_title text not null,
  student_name text not null,
  student_id text not null,
  email text not null,
  phone text not null,
  department text not null,
  year text not null,
  registered_at timestamptz not null default now(),
  constraint one_registration_per_user_event unique (user_id, event_id)
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.event_registrations enable row level security;

drop policy if exists "Users can read their profile" on public.profiles;
create policy "Users can read their profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "Users can create their profile" on public.profiles;
create policy "Users can create their profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists "Users can update their profile" on public.profiles;
create policy "Users can update their profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "Users can read their registrations" on public.event_registrations;
create policy "Users can read their registrations"
  on public.event_registrations for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their registrations" on public.event_registrations;
create policy "Users can create their registrations"
  on public.event_registrations for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their registrations" on public.event_registrations;
create policy "Users can delete their registrations"
  on public.event_registrations for delete
  to authenticated
  using ((select auth.uid()) = user_id);
    