create table private.sos_requests (
 id uuid primary key default gen_random_uuid(),
 patient_id uuid not null references public.patients(id) on delete restrict,
 created_by uuid not null references public.profiles(id) on delete restrict,
 created_at timestamptz not null default now(),
 status text not null default 'pending' check(status in ('pending','acknowledged','resolved')),
 acknowledged_by uuid references public.profiles(id) on delete restrict,
 acknowledged_at timestamptz,
 resolved_by uuid references public.profiles(id) on delete restrict,
 resolved_at timestamptz,
 check ((status='pending' and acknowledged_by is null and acknowledged_at is null and resolved_by is null and resolved_at is null) or (status='acknowledged' and acknowledged_by is not null and acknowledged_at is not null and resolved_by is null and resolved_at is null) or (status='resolved' and acknowledged_by is not null and acknowledged_at is not null and resolved_by is not null and resolved_at is not null)),
 check (acknowledged_at is null or acknowledged_at>=created_at),
 check (resolved_at is null or resolved_at>=acknowledged_at)
);
create unique index sos_one_open_per_patient on private.sos_requests(patient_id) where status in ('pending','acknowledged');
alter table private.sos_requests enable row level security;
revoke all on private.sos_requests from public,anon,authenticated;
create function private.elderly_request_sos()
returns table(id uuid,status text,created_at timestamptz)
language plpgsql security definer set search_path='' as $$
declare pid uuid; uid uuid:=auth.uid();
begin
 if uid is null then raise exception 'Access denied' using errcode='42501'; end if;
 select p.id into pid from private.elderly_accounts ea
 join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=ea.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 where ea.profile_id=uid for share of ea,pr,e for update of p;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 if not exists(select 1 from private.sos_requests s where s.patient_id=pid and s.status in ('pending','acknowledged')) then
 if not exists(select 1 from private.caregiver_links l join public.profiles c on c.id=l.caregiver_id and c.active and c.role='caregiver' where l.patient_id=pid and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null) then raise exception 'No authorized caregiver' using errcode='22023'; end if;
 insert into private.sos_requests(patient_id,created_by) values(pid,uid);
 end if;
 return query select s.id,s.status,s.created_at from private.sos_requests s where s.patient_id=pid and s.status in ('pending','acknowledged');
end $$;
create function public.elderly_request_sos()
returns table(id uuid,status text,created_at timestamptz)
language sql security invoker set search_path='' as $$ select * from private.elderly_request_sos() $$;
revoke all on function private.elderly_request_sos(),public.elderly_request_sos() from public,anon,authenticated;
grant execute on function private.elderly_request_sos(),public.elderly_request_sos() to authenticated;
