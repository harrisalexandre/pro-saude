create table private.notifications (
 id uuid primary key default gen_random_uuid(),
 recipient_id uuid not null references public.profiles(id) on delete restrict,
 kind text not null check(kind in ('sos','medication','appointment')),
 event_key text not null,
 created_at timestamptz not null default now(),
 read_at timestamptz,
 unique(recipient_id,event_key)
);
alter table private.notifications enable row level security;
revoke all on private.notifications from public,anon,authenticated;
create function private.caregiver_change_sos(target_request uuid, operation text)
returns boolean language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); current_status text;
begin
 if uid is null or operation is null or operation not in ('acknowledge','resolve') then raise exception 'Access denied' using errcode='42501'; end if;
 select s.status into current_status from private.sos_requests s
 join public.patients p on p.id=s.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join public.profiles c on c.id=uid and c.active and c.role='caregiver'
 join private.caregiver_links l on l.patient_id=p.id and l.caregiver_id=c.id and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null
 where s.id=target_request for update of s for share of p,e,c,l;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 if operation='acknowledge' and current_status='pending' then
 update private.sos_requests set status='acknowledged',acknowledged_by=uid,acknowledged_at=clock_timestamp() where id=target_request;
 elsif operation='resolve' and current_status='acknowledged' then
 update private.sos_requests set status='resolved',resolved_by=uid,resolved_at=clock_timestamp() where id=target_request;
 else raise exception 'Invalid transition' using errcode='22023';
 end if;
 return true;
end $$;
create function public.caregiver_change_sos(target_request uuid, operation text)
returns boolean language sql security invoker set search_path='' as $$ select private.caregiver_change_sos(target_request,operation) $$;
create function private.caregiver_sos_history()
returns table(id uuid,patient_name text,status text,created_at timestamptz,acknowledged_at timestamptz,resolved_at timestamptz)
language sql stable security definer set search_path='' as $$
select s.id,p.full_name,s.status,s.created_at,s.acknowledged_at,s.resolved_at from private.sos_requests s
join public.patients p on p.id=s.patient_id and p.active
join public.esfs e on e.id=p.esf_id and e.active
join public.profiles c on c.id=auth.uid() and c.active and c.role='caregiver'
where s.status='resolved' and exists(select 1 from private.caregiver_links l where l.patient_id=p.id and l.caregiver_id=c.id and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null)
order by s.created_at desc limit 100
$$;
create function public.caregiver_sos_history()
returns table(id uuid,patient_name text,status text,created_at timestamptz,acknowledged_at timestamptz,resolved_at timestamptz)
language sql stable security invoker set search_path='' as $$ select * from private.caregiver_sos_history() $$;
revoke all on function private.caregiver_change_sos(uuid,text),public.caregiver_change_sos(uuid,text),private.caregiver_sos_history(),public.caregiver_sos_history() from public,anon,authenticated;
grant execute on function private.caregiver_change_sos(uuid,text),public.caregiver_change_sos(uuid,text),private.caregiver_sos_history(),public.caregiver_sos_history() to authenticated;
