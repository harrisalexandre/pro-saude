create function private.elderly_open_sos()
returns table(id uuid,status text,created_at timestamptz)
language sql stable security definer set search_path='' as $$
select s.id,s.status,s.created_at from private.sos_requests s
join private.elderly_accounts ea on ea.patient_id=s.patient_id
join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
join public.patients p on p.id=ea.patient_id and p.active
join public.esfs e on e.id=p.esf_id and e.active
where ea.profile_id=auth.uid() and s.status in ('pending','acknowledged')
$$;
create function public.elderly_open_sos()
returns table(id uuid,status text,created_at timestamptz)
language sql stable security invoker set search_path='' as $$ select * from private.elderly_open_sos() $$;
create function private.caregiver_open_sos()
returns table(id uuid,patient_name text,status text,created_at timestamptz)
language sql stable security definer set search_path='' as $$
select s.id,p.full_name,s.status,s.created_at from private.sos_requests s
join public.patients p on p.id=s.patient_id and p.active
join public.esfs e on e.id=p.esf_id and e.active
join public.profiles c on c.id=auth.uid() and c.active and c.role='caregiver'
where s.status in ('pending','acknowledged') and exists(select 1 from private.caregiver_links l where l.patient_id=p.id and l.caregiver_id=c.id and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null)
order by s.created_at desc
$$;
create function public.caregiver_open_sos()
returns table(id uuid,patient_name text,status text,created_at timestamptz)
language sql stable security invoker set search_path='' as $$ select * from private.caregiver_open_sos() $$;
revoke all on function private.elderly_open_sos(),public.elderly_open_sos(),private.caregiver_open_sos(),public.caregiver_open_sos() from public,anon,authenticated;
grant execute on function private.elderly_open_sos(),public.elderly_open_sos(),private.caregiver_open_sos(),public.caregiver_open_sos() to authenticated;
