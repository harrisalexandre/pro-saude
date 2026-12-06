create schema private;
create schema auth;
create role anon;
create role authenticated;
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
create table public.profiles(id uuid primary key,role text not null,active boolean not null);
create table public.esfs(id uuid primary key,active boolean not null);
create table public.esf_members(esf_id uuid,user_id uuid,role text not null,primary key(esf_id,user_id));
create table public.patients(id uuid primary key,active boolean not null,esf_id uuid,doctor_id uuid);
create table public.medications(id integer primary key,patient_id uuid references public.patients);
create table public.appointments(id integer primary key,patient_id uuid references public.patients,status text default 'scheduled');
insert into profiles values('00000000-0000-4000-8000-000000000002','doctor',true);
insert into esfs values('00000000-0000-4000-8000-000000000003',true);
insert into esf_members values('00000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000002','doctor');
insert into patients values('00000000-0000-4000-8000-000000000001',true,'00000000-0000-4000-8000-000000000003','00000000-0000-4000-8000-000000000002');
\i supabase/migrations/20261206204111_phase_2_4_serialize_clinical_patient_writes.sql
\i supabase/migrations/20261206231917_phase_2_5_lock_clinical_authorization.sql
grant usage on schema auth to authenticated;
grant select,insert,update on medications,appointments to authenticated;
