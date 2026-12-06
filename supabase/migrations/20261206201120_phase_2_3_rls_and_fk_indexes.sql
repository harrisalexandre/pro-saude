create index idx_appointments_created_by on public.appointments(created_by);
create index idx_esfs_created_by on public.esfs(created_by);
create index idx_medications_created_by on public.medications(created_by);
create index idx_patients_created_by on public.patients(created_by);
create index idx_patients_membership on public.patients(esf_id,doctor_id);
alter policy "profiles self or admin select" on public.profiles using (id = (select auth.uid()) or public.is_admin() or (role='doctor' and exists(select 1 from public.esf_members m where m.user_id=profiles.id and m.role='doctor' and private.is_esf_manager(m.esf_id))));
alter policy "profiles self update" on public.profiles using (id = (select auth.uid()) or public.is_admin() or (role='doctor' and exists(select 1 from public.esf_members m where m.user_id=profiles.id and m.role='doctor' and private.is_esf_manager(m.esf_id)))) with check (id = (select auth.uid()) or public.is_admin() or (role='doctor' and exists(select 1 from public.esf_members m where m.user_id=profiles.id and m.role='doctor' and private.is_esf_manager(m.esf_id))));
drop policy "profiles manager own doctors select" on public.profiles;
drop policy "manager update own doctors" on public.profiles;