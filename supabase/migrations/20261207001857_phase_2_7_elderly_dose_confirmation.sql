create function private.elderly_today_doses()
returns table(medication_id uuid, scheduled_at timestamptz, recorded_at timestamptz, can_confirm boolean)
language sql stable security definer set search_path='' as $$
 select m.id, s.at, a.recorded_at, s.at <= now() and a.id is null
 from private.elderly_accounts ea
 join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=ea.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join public.medications m on m.patient_id=p.id and m.active
 cross join lateral jsonb_array_elements_text(m.schedules) h(value)
 cross join lateral (select ((now() at time zone 'America/Sao_Paulo')::date + h.value::time) at time zone 'America/Sao_Paulo' as at) s
 left join private.medication_administrations a on a.medication_id=m.id and a.patient_id=p.id and a.scheduled_at=s.at
 where ea.profile_id=auth.uid()
 order by s.at,m.id
$$;
create function public.elderly_today_doses()
returns table(medication_id uuid, scheduled_at timestamptz, recorded_at timestamptz, can_confirm boolean)
language sql stable security invoker set search_path='' as $$ select * from private.elderly_today_doses() $$;
create function private.elderly_confirm_dose(target_medication uuid, target_time timestamptz)
returns boolean language plpgsql security definer set search_path='' as $$
declare pid uuid; uid uuid := auth.uid(); local_time timestamp;
begin
 if uid is null or target_time is null or target_medication is null then raise exception 'Invalid request' using errcode='42501'; end if;
 select p.id into pid from private.elderly_accounts ea
 join public.profiles pr on pr.id=ea.profile_id and pr.active and pr.role='elderly'
 join public.patients p on p.id=ea.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 where ea.profile_id=uid for share of ea,pr,p,e;
 if not found then raise exception 'Access denied' using errcode='42501'; end if;
 local_time := target_time at time zone 'America/Sao_Paulo';
 if local_time::date <> (now() at time zone 'America/Sao_Paulo')::date or target_time > now() or date_trunc('minute',local_time) <> local_time then raise exception 'Invalid scheduled time' using errcode='22023'; end if;
 perform 1 from public.medications m where m.id=target_medication and m.patient_id=pid and m.active and m.schedules ? to_char(local_time,'HH24:MI') for share;
 if not found then raise exception 'Medication or schedule unavailable' using errcode='42501'; end if;
 insert into private.medication_administrations(medication_id,patient_id,scheduled_at,recorded_by)
 values(target_medication,pid,target_time,uid) on conflict(medication_id,scheduled_at) do nothing;
 return exists(select 1 from private.medication_administrations a where a.medication_id=target_medication and a.patient_id=pid and a.scheduled_at=target_time);
end $$;
create function public.elderly_confirm_dose(target_medication uuid,target_time timestamptz)
returns boolean language sql security invoker set search_path='' as $$ select private.elderly_confirm_dose(target_medication,target_time) $$;
revoke all on function private.elderly_today_doses(),public.elderly_today_doses(),private.elderly_confirm_dose(uuid,timestamptz),public.elderly_confirm_dose(uuid,timestamptz) from public,anon,authenticated;
grant execute on function private.elderly_today_doses(),public.elderly_today_doses(),private.elderly_confirm_dose(uuid,timestamptz),public.elderly_confirm_dose(uuid,timestamptz) to authenticated;
