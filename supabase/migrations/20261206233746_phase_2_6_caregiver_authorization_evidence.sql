alter table private.caregiver_links add column authorized_by uuid references public.profiles(id) on delete restrict, add column authorization_basis text check (authorization_basis in ('patient','representative')), add column authorization_reference text check (char_length(btrim(authorization_reference)) between 1 and 200), add column revoked_by uuid references public.profiles(id) on delete restrict;
alter table private.caregiver_links add constraint caregiver_authorization_evidence check ((authorized_at is null and authorized_by is null and authorization_basis is null and authorization_reference is null) or (authorized_at is not null and authorized_by is not null and authorization_basis is not null and authorization_reference is not null)), add constraint caregiver_revocation_actor check ((revoked_at is null) = (revoked_by is null));
create index caregiver_links_authorizer_idx on private.caregiver_links(authorized_by);
create index caregiver_links_revoker_idx on private.caregiver_links(revoked_by);
create function private.guard_caregiver_evidence() returns trigger language plpgsql set search_path='' as $$
begin
if tg_op='UPDATE' then
 if old.authorized_at is not null and (new.authorized_by is distinct from old.authorized_by or new.authorization_basis is distinct from old.authorization_basis or new.authorization_reference is distinct from old.authorization_reference) then raise exception 'Immutable authorization evidence' using errcode='23514'; end if;
end if;
return new;
end $$;
revoke all on function private.guard_caregiver_evidence() from public,anon,authenticated,service_role;
create trigger guard_caregiver_evidence before update on private.caregiver_links for each row execute function private.guard_caregiver_evidence();
