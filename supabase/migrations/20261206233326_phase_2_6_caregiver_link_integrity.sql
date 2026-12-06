create function private.guard_caregiver_link() returns trigger language plpgsql set search_path='' as $$
begin
if tg_op='DELETE' then raise exception 'Preserve caregiver link history' using errcode='23514'; end if;
if tg_op='INSERT' then
 if new.status<>'pending' or new.accepted_at is not null or new.revoked_at is not null then raise exception 'Link must start pending' using errcode='23514'; end if;
 if not exists(select 1 from public.profiles where id=new.created_by and role in ('admin','esf') and active) then raise exception 'Invalid link creator' using errcode='23514'; end if;
else
 if old.status='revoked' or new.id is distinct from old.id or new.patient_id is distinct from old.patient_id or new.caregiver_id is distinct from old.caregiver_id or new.created_by is distinct from old.created_by or new.created_at is distinct from old.created_at or new.relationship is distinct from old.relationship then raise exception 'Immutable link history' using errcode='23514'; end if;
 if old.status='active' and new.status not in ('active','revoked') then raise exception 'Invalid link transition' using errcode='23514'; end if;
 if old.authorized_at is not null and new.authorized_at is distinct from old.authorized_at or old.accepted_at is not null and new.accepted_at is distinct from old.accepted_at then raise exception 'Immutable authorization history' using errcode='23514'; end if;
end if;
if new.status<>'revoked' then
 perform 1 from public.profiles where id=new.caregiver_id and role='caregiver' and active for share;
 if not found then raise exception 'Invalid caregiver' using errcode='23514'; end if;
end if;
if new.status='pending' and (new.accepted_at is not null or new.revoked_at is not null) then raise exception 'Invalid pending link' using errcode='23514'; end if;
if new.authorized_at<new.created_at or new.accepted_at<new.authorized_at or new.revoked_at<coalesce(new.accepted_at,new.authorized_at,new.created_at) or (new.accepted_at is not null and new.authorized_at is null) then raise exception 'Invalid link chronology' using errcode='23514'; end if;
return new;
end $$;
revoke all on function private.guard_caregiver_link() from public,anon,authenticated,service_role;
create trigger guard_caregiver_link before insert or update or delete on private.caregiver_links for each row execute function private.guard_caregiver_link();
