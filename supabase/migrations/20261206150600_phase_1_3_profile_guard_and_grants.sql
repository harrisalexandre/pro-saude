create or replace function private.guard_profile_admin_fields() returns trigger language plpgsql security invoker set search_path = '' as $$
begin
 if current_user in ('authenticated','anon') then
   if new.id is distinct from old.id or new.created_at is distinct from old.created_at then raise exception 'Protected profile identity' using errcode='42501'; end if;
   if (new.role is distinct from old.role or new.active is distinct from old.active) and not private.is_admin() then raise exception 'Administrative profile fields are protected' using errcode='42501'; end if;
 end if;
 return new;
end; $$;
revoke all on function private.guard_profile_admin_fields() from public, anon, authenticated;
create trigger guard_profile_admin_fields before update on public.profiles for each row execute function private.guard_profile_admin_fields();
revoke all on table public.appointments, public.esf_members, public.esfs, public.medications, public.patients, public.profiles from anon, public;
revoke truncate, trigger, references on table public.appointments, public.esf_members, public.esfs, public.medications, public.patients, public.profiles from authenticated;
revoke insert, delete on public.profiles from authenticated;
