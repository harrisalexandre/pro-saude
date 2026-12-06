alter table public.profiles drop constraint profiles_role_check;
alter table public.profiles add constraint profiles_role_check check(role in ('admin','esf','doctor','caregiver','elderly'));
create table private.elderly_accounts(patient_id uuid primary key references public.patients(id) on delete restrict, profile_id uuid not null unique references public.profiles(id) on delete restrict, created_by uuid not null references public.profiles(id) on delete restrict, created_at timestamptz not null default now());
alter table private.elderly_accounts enable row level security;
revoke all on private.elderly_accounts from public,anon,authenticated,service_role;
create function private.register_elderly_profile(actor uuid, new_user uuid, target_patient uuid) returns void language plpgsql security definer set search_path='' as $$
declare patient_name text; unit_id uuid;
begin
 perform 1 from public.profiles where id=actor and role='admin' and active for share;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 select full_name,esf_id into patient_name,unit_id from public.patients where id=target_patient and active for update;
 if not found then raise exception 'Patient unavailable' using errcode='23514'; end if;
 perform 1 from public.esfs where id=unit_id and active for share;
 if not found then raise exception 'Unit unavailable' using errcode='23514'; end if;
 insert into public.profiles(id,full_name,role,active) values(new_user,patient_name,'elderly',true);
 insert into private.elderly_accounts(patient_id,profile_id,created_by) values(target_patient,new_user,actor);
end $$;
create function public.register_elderly_profile(actor uuid,new_user uuid,target_patient uuid) returns void language sql security invoker set search_path='' as $$ select private.register_elderly_profile(actor,new_user,target_patient) $$;
revoke all on function private.register_elderly_profile(uuid,uuid,uuid),public.register_elderly_profile(uuid,uuid,uuid) from public,anon,authenticated,service_role;
grant execute on function private.register_elderly_profile(uuid,uuid,uuid),public.register_elderly_profile(uuid,uuid,uuid) to service_role;
grant usage on schema private to service_role;
