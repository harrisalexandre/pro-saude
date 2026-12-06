create schema private;
create role anon;
create role authenticated;
create table public.patients(id uuid primary key,active boolean not null);
create table public.medications(id integer primary key,patient_id uuid references public.patients);
create table public.appointments(id integer primary key,patient_id uuid references public.patients);
insert into public.patients values('00000000-0000-4000-8000-000000000001',true);
\i supabase/migrations/20261206204111_phase_2_4_serialize_clinical_patient_writes.sql
