create function private.valid_patient_assignment(target_esf uuid,target_doctor uuid) returns boolean language sql stable security definer set search_path='' as $$
select auth.uid() is not null and (private.is_admin() or private.is_esf_manager(target_esf) or target_doctor=auth.uid()) and (target_doctor is null or exists(select 1 from public.profiles d join public.esf_members m on m.user_id=d.id where d.id=target_doctor and d.role='doctor' and d.active and m.esf_id=target_esf and m.role='doctor'));
$$;
revoke all on function private.valid_patient_assignment(uuid,uuid) from public,anon,authenticated;
grant execute on function private.valid_patient_assignment(uuid,uuid) to authenticated;
drop policy "admins insert patients" on public.patients;
alter policy patients_insert on public.patients with check (created_by=(select auth.uid()) and private.valid_patient_assignment(esf_id,doctor_id));
drop policy "admins update patients" on public.patients;
alter policy "staff update patients" on public.patients with check (private.valid_patient_assignment(esf_id,doctor_id));
alter policy esfs_update on public.esfs using (private.is_admin() or private.is_esf_manager(id)) with check (private.is_admin() or private.is_esf_manager(id));
create function private.guard_patient_scope() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 if current_user='authenticated' and not private.is_admin() and (new.esf_id is distinct from old.esf_id or new.created_by is distinct from old.created_by or new.id is distinct from old.id) then raise exception 'Protected patient scope' using errcode='42501'; end if;
 return new;
end; $$;
revoke all on function private.guard_patient_scope() from public,anon,authenticated;
create trigger guard_patient_scope before update on public.patients for each row execute function private.guard_patient_scope();