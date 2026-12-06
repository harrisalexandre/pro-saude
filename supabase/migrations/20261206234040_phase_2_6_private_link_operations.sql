create function private.manage_caregiver_link(operation text, target_patient uuid default null, target_caregiver uuid default null, target_link uuid default null, relationship_kind text default null, basis text default null, evidence_reference text default null) returns uuid language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); actor_role text; unit_id uuid; patient_active boolean; link private.caregiver_links%rowtype; result_id uuid;
begin
 if actor is null then raise exception 'Authentication required' using errcode='42501'; end if;
 select role into actor_role from public.profiles where id=actor and active for share;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 if operation is null or operation not in ('create','authorize','accept','revoke') then raise exception 'Invalid operation' using errcode='22023'; end if;
 if operation<>'create' then
  select * into link from private.caregiver_links where id=target_link for update;
  if not found then raise exception 'Access denied' using errcode='42501'; end if;
  target_patient:=link.patient_id;
 end if;
 select esf_id,active into unit_id,patient_active from public.patients where id=target_patient for share;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 if operation='accept' or (operation='revoke' and actor_role='caregiver') then
  if actor_role<>'caregiver' or link.caregiver_id<>actor then raise exception 'Access denied' using errcode='42501'; end if;
 else
  if actor_role='esf' then
   perform 1 from public.esf_members where esf_id=unit_id and user_id=actor and role='manager' for share;
   if not found then raise exception 'Access denied' using errcode='42501'; end if;
  elsif actor_role<>'admin' then raise exception 'Access denied' using errcode='42501'; end if;
 end if;
 if operation<>'revoke' then
  if not patient_active then raise exception 'Patient inactive' using errcode='23514'; end if;
  perform 1 from public.esfs where id=unit_id and active for share;
  if not found then raise exception 'Unit inactive' using errcode='23514'; end if;
 end if;
 if operation='create' then
  insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values(target_patient,target_caregiver,relationship_kind,actor) returning id into result_id;
 elsif operation='authorize' then
  update private.caregiver_links set authorized_at=clock_timestamp(),authorized_by=actor,authorization_basis=basis,authorization_reference=btrim(evidence_reference) where id=target_link and status='pending' and authorized_at is null returning id into result_id;
 elsif operation='accept' then
  update private.caregiver_links set accepted_at=clock_timestamp(),status='active' where id=target_link and status='pending' and authorized_at is not null returning id into result_id;
 else
  update private.caregiver_links set revoked_at=clock_timestamp(),revoked_by=actor,status='revoked' where id=target_link and status in ('pending','active') returning id into result_id;
 end if;
 if result_id is null then raise exception 'Invalid link state' using errcode='23514'; end if;
 return result_id;
end $$;
revoke all on function private.manage_caregiver_link(text,uuid,uuid,uuid,text,text,text) from public,anon,authenticated,service_role;
