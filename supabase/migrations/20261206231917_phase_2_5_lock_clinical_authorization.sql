create or replace function private.lock_active_clinical_patient() returns trigger language plpgsql security definer set search_path='' as $$
declare ids uuid[]; target uuid; patient_active boolean; unit_id uuid; responsible uuid; actor_role text; actor_active boolean; unit_active boolean; member_role text; actor uuid:=auth.uid();
begin
if tg_op='INSERT' then ids=array[new.patient_id]; elsif tg_op='DELETE' then ids=array[old.patient_id]; else ids=array[old.patient_id,new.patient_id]; end if;
for target in select distinct x from unnest(ids) as t(x) order by x loop
select p.active,p.esf_id,p.doctor_id into patient_active,unit_id,responsible from public.patients p where p.id=target for share;
if not found or patient_active is distinct from true then raise exception 'Clinical write requires active patient' using errcode='23514'; end if;
if actor is not null then
select p.role,p.active into actor_role,actor_active from public.profiles p where p.id=actor for share;
if not found or actor_active is distinct from true then raise exception 'Clinical authorization revoked' using errcode='42501'; end if;
select e.active into unit_active from public.esfs e where e.id=unit_id for share;
if not found or unit_active is distinct from true then raise exception 'Clinical authorization revoked' using errcode='42501'; end if;
if actor_role <> 'admin' then
select m.role into member_role from public.esf_members m where m.esf_id=unit_id and m.user_id=actor for share;
if not found or not ((actor_role='esf' and member_role='manager') or (actor_role='doctor' and member_role='doctor' and responsible is not distinct from actor)) then raise exception 'Clinical authorization revoked' using errcode='42501'; end if;
end if;
if tg_table_name='medications' and actor_role<>'doctor' then raise exception 'Only responsible doctor may manage medication' using errcode='42501'; end if;
if tg_table_name='appointments' and tg_op<>'DELETE' then
if new.status='completed' and (actor_role<>'doctor' or responsible is distinct from actor) then raise exception 'Only responsible doctor may complete appointment' using errcode='42501'; end if;
end if;
end if;
end loop;
if tg_op='DELETE' then return old; end if; return new;
end $$;
