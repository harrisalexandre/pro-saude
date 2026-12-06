create function private.valid_medication_schedule(value jsonb) returns boolean language plpgsql immutable set search_path='' as $$
declare item jsonb; seen text[]:=array[]::text[]; clock text;
begin
if value is null or jsonb_typeof(value)<>'array' then return false; end if;
for item in select * from jsonb_array_elements(value) loop
if jsonb_typeof(item)<>'string' then return false; end if;
clock:=item #>> '{}';
if clock !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' or clock=any(seen) then return false; end if;
seen:=array_append(seen,clock);
end loop;
return true;
end $$;
revoke all on function private.valid_medication_schedule(jsonb) from public,anon;
grant execute on function private.valid_medication_schedule(jsonb) to authenticated,service_role;
alter table public.medications add constraint medications_schedule_valid check (private.valid_medication_schedule(schedules));
alter table public.medications add constraint medications_name_nonblank check (length(btrim(name))>0);
