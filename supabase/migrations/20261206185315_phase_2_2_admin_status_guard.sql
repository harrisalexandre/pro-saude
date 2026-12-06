create or replace function private.guard_profile_admin_fields() returns trigger language plpgsql set search_path='' as $$
begin
 if current_user in ('authenticated','anon') then
   if new.id is distinct from old.id or new.created_at is distinct from old.created_at then raise exception 'Protected profile identity' using errcode='42501'; end if;
   if (new.role is distinct from old.role or new.active is distinct from old.active) and not private.is_admin() then raise exception 'Administrative profile fields are protected' using errcode='42501'; end if;
   if new.role is distinct from old.role then raise exception 'Role changes require privileged maintenance' using errcode='42501'; end if;
   if old.role='admin' and old.active and new.active is distinct from true then
     if old.id=auth.uid() then raise exception 'Cannot deactivate own administrator account' using errcode='42501'; end if;
     -- Lock the acting administrator against concurrent deactivation. NOWAIT avoids reciprocal deadlocks.
     perform 1 from public.profiles where id=auth.uid() and role='admin' and active for update nowait;
     if not found then raise exception 'Active administrator required' using errcode='42501'; end if;
   end if;
 end if;
 return new;
end; $$;