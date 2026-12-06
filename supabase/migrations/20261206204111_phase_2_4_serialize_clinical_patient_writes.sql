create function private.lock_active_clinical_patient() returns trigger language plpgsql security definer set search_path='' as $$
declare ids uuid[]; target uuid; patient_active boolean;
begin
if tg_op='INSERT' then ids=array[new.patient_id];
elsif tg_op='DELETE' then ids=array[old.patient_id];
else ids=array[old.patient_id,new.patient_id]; end if;
for target in select distinct x from unnest(ids) as t(x) order by x loop
select p.active into patient_active from public.patients p where p.id=target for share;
if not found or patient_active is distinct from true then raise exception 'Clinical write requires active patient' using errcode='23514'; end if;
end loop;
if tg_op='DELETE' then return old; end if;
return new;
end $$;
revoke all on function private.lock_active_clinical_patient() from public,anon,authenticated;
create trigger lock_active_clinical_patient before insert or update or delete on public.medications for each row execute function private.lock_active_clinical_patient();
create trigger lock_active_clinical_patient before insert or update or delete on public.appointments for each row execute function private.lock_active_clinical_patient();
