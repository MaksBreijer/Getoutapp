create schema if not exists private;

create table private.admin_users (
  email text primary key,
  created_at timestamptz not null default now(),
  constraint admin_users_normalized_email check (email = lower(btrim(email)))
);

comment on table private.admin_users is
  'Allowlist for GetOut dashboard administrators. Kept outside the Data API.';

insert into private.admin_users (email)
values
  ('mswitkamp@gmail.com'),
  ('maksbreijer@gmail.com');

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.admin_users
    where email = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on schema private from public, anon, authenticated;
revoke all on all tables in schema private from public, anon, authenticated;
revoke all on function private.is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;

alter table public.waitlist_signups
  add column marketing_consent_at timestamptz not null default now(),
  add column consent_source text not null default 'founding_drop'
    check (consent_source in ('founding_drop', 'admin_import'));

comment on column public.waitlist_signups.marketing_consent_at is
  'When the visitor explicitly requested GetOut launch and product news.';

drop policy if exists "Public visitors can join the waitlist"
  on public.waitlist_signups;

revoke all on table public.waitlist_signups from anon, authenticated;
grant insert on table public.waitlist_signups to anon, authenticated;
grant select on table public.waitlist_signups to authenticated;

create policy "Visitors can join the founding list"
  on public.waitlist_signups
  for insert
  to anon, authenticated
  with check (
    marketing_consent_at is not null
    and consent_source = 'founding_drop'
  );

create policy "Admins can view waitlist signups"
  on public.waitlist_signups
  for select
  to authenticated
  using ((select private.is_admin()));

create table public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  subject text not null,
  message text not null,
  status text not null default 'new'
    check (status in ('new', 'read', 'replied', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint contact_messages_name_length
    check (char_length(btrim(name)) between 2 and 100),
  constraint contact_messages_email_format check (
    email = lower(btrim(email))
    and char_length(email) between 3 and 254
    and email ~ '^[a-z0-9.!#$%&''*+/=?^_`{|}~-]+@[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$'
  ),
  constraint contact_messages_subject_length
    check (char_length(btrim(subject)) between 2 and 160),
  constraint contact_messages_message_length
    check (char_length(btrim(message)) between 10 and 5000)
);

comment on table public.contact_messages is
  'Messages submitted through the public GetOut contact form.';

alter table public.contact_messages enable row level security;
revoke all on table public.contact_messages from anon, authenticated;
grant insert on table public.contact_messages to anon, authenticated;
grant select, update on table public.contact_messages to authenticated;

create policy "Visitors can send contact messages"
  on public.contact_messages
  for insert
  to anon, authenticated
  with check (status = 'new');

create policy "Admins can view contact messages"
  on public.contact_messages
  for select
  to authenticated
  using ((select private.is_admin()));

create policy "Admins can update contact messages"
  on public.contact_messages
  for update
  to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  mollie_payment_id text not null unique,
  email text,
  amount_cents bigint not null check (amount_cents >= 0),
  currency text not null default 'EUR'
    check (currency ~ '^[A-Z]{3}$'),
  status text not null
    check (status in ('open', 'pending', 'authorized', 'paid', 'failed', 'canceled', 'expired', 'refunded', 'charged_back')),
  description text not null,
  paid_at timestamptz,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint orders_email_format check (
    email is null
    or (
      email = lower(btrim(email))
      and char_length(email) between 3 and 254
    )
  )
);

comment on table public.orders is
  'Server-verified Mollie payment snapshots used by the GetOut dashboard.';

alter table public.orders enable row level security;
revoke all on table public.orders from anon, authenticated;
grant select on table public.orders to authenticated;

create policy "Admins can view orders"
  on public.orders
  for select
  to authenticated
  using ((select private.is_admin()));

create index contact_messages_status_created_at_idx
  on public.contact_messages (status, created_at desc);

create index orders_status_created_at_idx
  on public.orders (status, created_at desc);
