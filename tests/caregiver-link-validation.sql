create schema private;
create role anon;
create role authenticated;
create role service_role;
create table public.profiles(id uuid primary key, role text constraint profiles_role_check check(role in ('admin','esf','doctor')),active boolean);
create table public.patients(id uuid primary key);
\i supabase/migrations/20261206233030_phase_2_6_caregiver_identity_foundation.sql
\i supabase/migrations/20261206233326_phase_2_6_caregiver_link_integrity.sql
do $$
declare a uuid:=gen_random_uuid(); c uuid:=gen_random_uuid(); d uuid:=gen_random_uuid(); p uuid:=gen_random_uuid(); q uuid:=gen_random_uuid(); l uuid;
begin
insert into profiles values(a,'admin',true),(c,'caregiver',true),(d,'doctor',true);
insert into patients values(p),(q);
insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(p,c,'family',a) returning id into l;
begin insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(p,c,'family',a); raise exception 'duplicate accepted'; exception when unique_violation then null; end;
insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(q,c,'caregiver',a);
begin update private.caregiver_links set status='active' where id=l; raise exception 'activation accepted without consent'; exception when check_violation then null; end;
begin update private.caregiver_links set authorized_at=created_at-interval '1 second' where id=l; raise exception 'invalid chronology accepted'; exception when check_violation then null; end;
update private.caregiver_links set authorized_at=now(),accepted_at=now(),status='active' where id=l;
begin update private.caregiver_links set status='pending' where id=l; raise exception 'reversal accepted'; exception when check_violation then null; end;
begin update private.caregiver_links set relationship='caregiver' where id=l; raise exception 'identity change accepted'; exception when check_violation then null; end;
begin update private.caregiver_links set authorized_at=now()+interval '1 second' where id=l; raise exception 'history change accepted'; exception when check_violation then null; end;
update profiles set active=false where id=c;
update private.caregiver_links set status='revoked',revoked_at=now() where id=l;
begin update private.caregiver_links set status='active',revoked_at=null where id=l; raise exception 'reopen accepted'; exception when check_violation then null; end;
begin delete from private.caregiver_links where id=l; raise exception 'delete accepted'; exception when check_violation then null; end;
begin insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(p,c,'family',a); raise exception 'inactive caregiver accepted'; exception when check_violation then null; end;
update profiles set active=true where id=c;
insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(p,c,'family',a);
if (select count(*) from private.caregiver_links)<>3 then raise exception 'history missing'; end if;
end $$;
select 'PASS: lifecycle and integrity regression' as result;
