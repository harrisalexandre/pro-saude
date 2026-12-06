create table public.esf_members(esf_id uuid not null,user_id uuid not null,role text not null,primary key(esf_id,user_id));
create table public.patients(id uuid primary key,esf_id uuid not null,doctor_id uuid);
\i supabase/migrations/20261206195844_phase_2_3_unique_doctor_membership.sql
alter table public.patients add constraint patients_doctor_membership_fk foreign key(esf_id,doctor_id) references public.esf_members(esf_id,user_id) on update restrict on delete restrict;
insert into public.esf_members values('00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000003','doctor');
