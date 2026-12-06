create or replace function private.guard_appointment_completion() returns trigger language plpgsql set search_path='' as $$ begin
if current_user='authenticated' then
if tg_op='INSERT' then
if new.status is distinct from 'scheduled' then raise exception 'New appointment must be scheduled' using errcode='23514'; end if;
else
if old.status in ('completed','cancelled') and new is distinct from old then raise exception 'Final appointment is read only' using errcode='23514'; end if;
if new.status is distinct from old.status then
if not ((old.status='scheduled' and new.status in ('confirmed','completed','cancelled')) or (old.status='confirmed' and new.status in ('completed','cancelled'))) then raise exception 'Invalid appointment transition' using errcode='23514'; end if;
if new.status='completed' and not private.can_manage_medication(new.patient_id) then raise exception 'Only responsible doctor may complete appointment' using errcode='42501'; end if;
end if;
end if;
end if;
return new; end $$;
drop trigger guard_appointment_completion on public.appointments;
create trigger guard_appointment_completion before insert or update on public.appointments for each row execute function private.guard_appointment_completion();
