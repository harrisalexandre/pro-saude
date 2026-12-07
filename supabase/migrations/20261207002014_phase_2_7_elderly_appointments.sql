create function private.elderly_appointments()
returns table(id uuid,scheduled_at timestamptz,specialty text,location text,status text)
language sql stable security definer set search_path='' as $$
 select a.id,a.scheduled_at,a.specialty,a.location,a.status
 from private.elderly_accounts ea
 join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=ea.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join public.appointments a on a.patient_id=p.id
 where ea.profile_id=auth.uid()
 order by a.scheduled_at,a.id
$$;
create function public.elderly_appointments()
returns table(id uuid,scheduled_at timestamptz,specialty text,location text,status text)
language sql stable security invoker set search_path='' as $$ select * from private.elderly_appointments() $$;
revoke all on function private.elderly_appointments(),public.elderly_appointments() from public,anon,authenticated;
grant execute on function private.elderly_appointments(),public.elderly_appointments() to authenticated;
