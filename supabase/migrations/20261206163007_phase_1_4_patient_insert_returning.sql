create function private.can_read_patient_row(target_esf uuid,target_doctor uuid) returns boolean language sql stable security definer set search_path='' as $$
select auth.uid() is not null and (private.is_admin() or exists(select 1 from public.profiles p join public.esf_members m on m.user_id=p.id where p.id=auth.uid() and p.active and m.esf_id=target_esf and ((p.role='esf' and m.role='manager') or (p.role='doctor' and m.role='doctor' and target_doctor=p.id))));
$$;
revoke all on function private.can_read_patient_row(uuid,uuid) from public,anon,authenticated;
grant execute on function private.can_read_patient_row(uuid,uuid) to authenticated;
alter policy "users read patients they manage" on public.patients using (private.can_read_patient_row(esf_id,doctor_id));