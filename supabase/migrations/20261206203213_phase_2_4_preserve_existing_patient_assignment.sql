alter policy "staff update patients" on public.patients with check (private.is_admin() or private.is_esf_manager(esf_id));
create or replace function private.guard_patient_scope() returns trigger language plpgsql set search_path='' as $$
begin
if current_user='authenticated' then
if new.id is distinct from old.id or new.created_by is distinct from old.created_by then raise exception 'Protected patient identity' using errcode='42501'; end if;
if not private.is_admin() and new.esf_id is distinct from old.esf_id then raise exception 'Protected patient scope' using errcode='42501'; end if;
if new.esf_id is distinct from old.esf_id or new.doctor_id is distinct from old.doctor_id then
if not private.valid_patient_assignment(new.esf_id,new.doctor_id) then raise exception 'Invalid patient assignment' using errcode='23514'; end if;
end if;
if new.active and not old.active and not exists(select 1 from public.esfs e where e.id=new.esf_id and e.active) then raise exception 'Inactive ESF' using errcode='23514'; end if;
end if;
return new;
end $$;
