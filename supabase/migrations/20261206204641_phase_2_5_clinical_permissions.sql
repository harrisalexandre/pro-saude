create function private.can_manage_medication(target uuid) returns boolean language sql stable security definer set search_path='' as $$ select private.can_write_clinical_patient(target) and exists(select 1 from public.patients p join public.profiles d on d.id=p.doctor_id where p.id=target and d.id=auth.uid() and d.role='doctor' and d.active) $$;
revoke all on function private.can_manage_medication(uuid) from public,anon;
grant execute on function private.can_manage_medication(uuid) to authenticated;
alter policy "assigned staff manage medications" on public.medications with check (private.can_manage_medication(patient_id) and created_by=auth.uid());
alter policy "assigned staff update medications" on public.medications using (private.can_manage_medication(patient_id)) with check (private.can_manage_medication(patient_id));
revoke delete on public.medications,public.appointments from authenticated,anon,public;
drop policy "assigned staff delete medications" on public.medications;
drop policy "assigned staff delete appointments" on public.appointments;
create function private.guard_clinical_identity() returns trigger language plpgsql set search_path='' as $$ begin
if current_user='authenticated' and (new.id is distinct from old.id or new.patient_id is distinct from old.patient_id or new.created_by is distinct from old.created_by or new.created_at is distinct from old.created_at) then raise exception 'Protected clinical identity' using errcode='42501'; end if;
return new; end $$;
create trigger guard_clinical_identity before update on public.medications for each row execute function private.guard_clinical_identity();
create trigger guard_clinical_identity before update on public.appointments for each row execute function private.guard_clinical_identity();
alter policy "assigned staff create appointments" on public.appointments with check (private.can_write_clinical_patient(patient_id) and created_by=auth.uid() and (status<>'completed' or private.can_manage_medication(patient_id)));
create function private.guard_appointment_completion() returns trigger language plpgsql set search_path='' as $$ begin
if current_user='authenticated' and new.status is distinct from old.status and (new.status='completed' or old.status='completed') and not private.can_manage_medication(new.patient_id) then raise exception 'Only responsible doctor may change completed status' using errcode='42501'; end if; return new; end $$;
create trigger guard_appointment_completion before update on public.appointments for each row execute function private.guard_appointment_completion();
