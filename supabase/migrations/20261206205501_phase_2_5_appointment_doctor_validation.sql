create function private.guard_appointment_doctor() returns trigger language plpgsql security definer set search_path='' as $$
begin
if tg_op='UPDATE' then if new.doctor_id is not distinct from old.doctor_id and new.patient_id is not distinct from old.patient_id then return new; end if; end if;
if new.doctor_id is not null and not exists(select 1 from public.patients p join public.esf_members m on m.esf_id=p.esf_id and m.user_id=new.doctor_id and m.role='doctor' join public.profiles d on d.id=m.user_id and d.role='doctor' and d.active where p.id=new.patient_id) then raise exception 'Invalid appointment doctor' using errcode='23514'; end if;
return new; end $$;
revoke all on function private.guard_appointment_doctor() from public,anon,authenticated;
create trigger guard_appointment_doctor before insert or update of doctor_id,patient_id on public.appointments for each row execute function private.guard_appointment_doctor();
