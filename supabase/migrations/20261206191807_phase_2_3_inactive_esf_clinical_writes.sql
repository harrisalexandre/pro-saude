create function private.can_write_clinical_patient(target_patient uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.patients p join public.esfs e on e.id=p.esf_id where p.id=target_patient and e.active and private.can_read_patient_row(p.esf_id,p.doctor_id)) $$;
revoke all on function private.can_write_clinical_patient(uuid) from public,anon;
grant execute on function private.can_write_clinical_patient(uuid) to authenticated;
alter policy "assigned staff create appointments" on public.appointments with check (private.can_write_clinical_patient(patient_id));
alter policy "assigned staff update appointments" on public.appointments using (private.can_write_clinical_patient(patient_id)) with check (private.can_write_clinical_patient(patient_id));
alter policy "assigned staff delete appointments" on public.appointments using (private.can_write_clinical_patient(patient_id));
alter policy "assigned staff manage medications" on public.medications with check (private.can_write_clinical_patient(patient_id));
alter policy "assigned staff update medications" on public.medications using (private.can_write_clinical_patient(patient_id)) with check (private.can_write_clinical_patient(patient_id));
alter policy "assigned staff delete medications" on public.medications using (private.can_write_clinical_patient(patient_id));