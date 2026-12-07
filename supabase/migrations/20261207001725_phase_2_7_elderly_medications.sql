create table private.medication_administrations (
 id uuid primary key default gen_random_uuid(),
 medication_id uuid not null references public.medications(id) on delete restrict,
 patient_id uuid not null references public.patients(id) on delete restrict,
 scheduled_at timestamptz not null,
 recorded_at timestamptz not null default now(),
 recorded_by uuid not null references public.profiles(id) on delete restrict,
 status text not null default 'taken' check(status='taken'),
 unique(medication_id,scheduled_at)
);
alter table private.medication_administrations enable row level security;
revoke all on private.medication_administrations from public,anon,authenticated;
create function private.elderly_medications()
returns table(id uuid,name text,dose text,form text,instructions text,schedules jsonb)
language sql stable security definer set search_path='' as $$
 select m.id,m.name,m.dose,m.form,m.instructions,m.schedules
 from private.elderly_accounts a
 join public.profiles pr on pr.id=a.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=a.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join public.medications m on m.patient_id=p.id and m.active
 where a.profile_id=auth.uid()
 order by m.name,m.id
$$;
create function public.elderly_medications()
returns table(id uuid,name text,dose text,form text,instructions text,schedules jsonb)
language sql stable security invoker set search_path='' as $$
 select * from private.elderly_medications()
$$;
revoke all on function private.elderly_medications() from public,anon,authenticated;
revoke all on function public.elderly_medications() from public,anon,authenticated;
grant execute on function private.elderly_medications() to authenticated;
grant execute on function public.elderly_medications() to authenticated;
