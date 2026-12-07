create function private.elderly_caregivers()
returns table(id uuid,full_name text,relationship text)
language sql stable security definer set search_path='' as $$
 select l.id,c.full_name,l.relationship
 from private.elderly_accounts ea
 join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=ea.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join private.caregiver_links l on l.patient_id=p.id and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null
 join public.profiles c on c.id=l.caregiver_id and c.active and c.role='caregiver'
 where ea.profile_id=auth.uid()
 order by c.full_name,l.id
$$;
create function public.elderly_caregivers()
returns table(id uuid,full_name text,relationship text)
language sql stable security invoker set search_path='' as $$ select * from private.elderly_caregivers() $$;
revoke all on function private.elderly_caregivers(),public.elderly_caregivers() from public,anon,authenticated;
grant execute on function private.elderly_caregivers(),public.elderly_caregivers() to authenticated;
