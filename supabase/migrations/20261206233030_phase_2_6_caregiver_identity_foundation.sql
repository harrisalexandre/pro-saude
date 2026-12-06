alter table public.profiles drop constraint profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('admin','esf','doctor','caregiver'));
create table private.caregiver_links (
 id uuid primary key default gen_random_uuid(),
 patient_id uuid not null references public.patients(id) on delete restrict,
 caregiver_id uuid not null references public.profiles(id) on delete restrict,
 relationship text not null check (relationship in ('family','caregiver')),
 status text not null default 'pending' check (status in ('pending','active','revoked')),
 created_by uuid not null references public.profiles(id) on delete restrict,
 created_at timestamptz not null default now(),
 authorized_at timestamptz,
 accepted_at timestamptz,
 revoked_at timestamptz,
 check (status <> 'active' or (authorized_at is not null and accepted_at is not null and revoked_at is null)),
 check (status <> 'revoked' or revoked_at is not null)
);
create unique index caregiver_links_open_pair on private.caregiver_links(patient_id,caregiver_id) where status in ('pending','active');
create index caregiver_links_caregiver_idx on private.caregiver_links(caregiver_id);
create index caregiver_links_patient_idx on private.caregiver_links(patient_id);
create index caregiver_links_creator_idx on private.caregiver_links(created_by);
alter table private.caregiver_links enable row level security;
revoke all on private.caregiver_links from public,anon,authenticated,service_role;
