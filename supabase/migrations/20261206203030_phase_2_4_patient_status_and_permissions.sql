revoke delete on public.patients from authenticated,anon,public;
drop policy "admins delete patients" on public.patients;
alter policy patients_insert on public.patients with check (created_by=(select auth.uid()) and (private.is_admin() or private.is_esf_manager(esf_id)) and private.valid_patient_assignment(esf_id,doctor_id));
alter policy "staff update patients" on public.patients using (private.is_admin() or private.is_esf_manager(esf_id)) with check ((private.is_admin() or private.is_esf_manager(esf_id)) and private.valid_patient_assignment(esf_id,doctor_id));
create or replace function private.can_write_clinical_patient(target_patient uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.patients p join public.esfs e on e.id=p.esf_id where p.id=target_patient and p.active and e.active and private.can_read_patient_row(p.esf_id,p.doctor_id)) $$;
