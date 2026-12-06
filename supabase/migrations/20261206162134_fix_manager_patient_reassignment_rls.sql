create function private.can_assign_esf_doctor(target_esf uuid, target_doctor uuid) returns boolean language sql stable security definer set search_path = '' as $$
 select auth.uid() is not null and private.is_esf_manager(target_esf) and (target_doctor is null or exists(select 1 from public.profiles d join public.esf_members dm on dm.user_id=d.id where d.id=target_doctor and d.role='doctor' and d.active and dm.esf_id=target_esf and dm.role='doctor'));
$$;
revoke all on function private.can_assign_esf_doctor(uuid,uuid) from public,anon,authenticated;
grant execute on function private.can_assign_esf_doctor(uuid,uuid) to authenticated;
alter policy "staff update patients" on public.patients with check (public.is_admin() or private.can_assign_esf_doctor(esf_id,doctor_id) or (doctor_id=(select auth.uid()) and exists(select 1 from public.esf_members em where em.esf_id=patients.esf_id and em.user_id=(select auth.uid()) and em.role='doctor')));
