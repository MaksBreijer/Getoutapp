create table public.waitlist_signups (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  created_at timestamptz not null default now(),
  constraint waitlist_signups_email_format check (
    email = lower(btrim(email))
    and char_length(email) between 3 and 254
    and email ~ '^[a-z0-9.!#$%&''*+/=?^_`{|}~-]+@[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$'
  )
);

comment on table public.waitlist_signups is
  'Email addresses submitted through the public GetOut launch form.';

alter table public.waitlist_signups enable row level security;

revoke all on table public.waitlist_signups from anon, authenticated;
grant insert on table public.waitlist_signups to anon;

create policy "Public visitors can join the waitlist"
  on public.waitlist_signups
  for insert
  to anon
  with check (true);
