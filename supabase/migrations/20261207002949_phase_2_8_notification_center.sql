create function private.sync_my_notifications()
returns void language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid();
begin
 if uid is null then return; end if;
 insert into private.notifications(recipient_id,kind,event_key)
 select uid,'sos','sos:'||s.id||':'||s.status from private.sos_requests s
 join public.patients p on p.id=s.patient_id and p.active
 join public.esfs e on e.id=p.esf_id and e.active
 join public.profiles pr on pr.id=uid and pr.active
 where (pr.role='elderly' and exists(select 1 from private.elderly_accounts a where a.profile_id=uid and a.patient_id=p.id) and s.status in ('acknowledged','resolved'))
 or (pr.role='caregiver' and s.status='pending' and exists(select 1 from private.caregiver_links l where l.patient_id=p.id and l.caregiver_id=uid and l.status='active' and l.authorized_at is not null and l.accepted_at is not null and l.revoked_at is null))
 on conflict(recipient_id,event_key) do nothing;
 insert into private.notifications(recipient_id,kind,event_key)
 select uid,'medication','medication:'||d.medication_id||':'||extract(epoch from d.scheduled_at)::bigint
 from private.elderly_today_doses() d where d.can_confirm
 on conflict(recipient_id,event_key) do nothing;
 insert into private.notifications(recipient_id,kind,event_key)
 select uid,'appointment','appointment:'||a.id||':'||extract(epoch from a.scheduled_at)::bigint
 from private.elderly_appointments() a where a.status in ('scheduled','confirmed') and a.scheduled_at between now() and now()+interval '24 hours'
 on conflict(recipient_id,event_key) do nothing;
end $$;
create function private.my_notifications()
returns table(id uuid,kind text,created_at timestamptz,read_at timestamptz)
language plpgsql security definer set search_path='' as $$
begin
 perform private.sync_my_notifications();
 return query select n.id,n.kind,n.created_at,n.read_at from private.notifications n
 join public.profiles p on p.id=n.recipient_id and p.active and p.role in ('elderly','caregiver')
 where n.recipient_id=auth.uid() order by n.created_at desc,n.id limit 100;
end $$;
create function public.my_notifications()
returns table(id uuid,kind text,created_at timestamptz,read_at timestamptz)
language sql security invoker set search_path='' as $$ select * from private.my_notifications() $$;
create function private.read_notification(target_notification uuid)
returns boolean language plpgsql security definer set search_path='' as $$
begin
 update private.notifications n set read_at=coalesce(n.read_at,now()) where n.id=target_notification and n.recipient_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.active and p.role in ('elderly','caregiver'));
 return found;
end $$;
create function public.read_notification(target_notification uuid)
returns boolean language sql security invoker set search_path='' as $$ select private.read_notification(target_notification) $$;
revoke all on function private.sync_my_notifications(),private.my_notifications(),public.my_notifications(),private.read_notification(uuid),public.read_notification(uuid) from public,anon,authenticated;
grant execute on function private.my_notifications(),public.my_notifications(),private.read_notification(uuid),public.read_notification(uuid) to authenticated;
