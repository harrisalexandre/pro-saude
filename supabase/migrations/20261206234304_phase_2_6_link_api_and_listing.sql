create function private.list_caregiver_links() returns table(id uuid,patient_id uuid,caregiver_id uuid,patient_name text,caregiver_name text,relationship text,status text,authorized boolean,created_at timestamptz) language sql stable security definer set search_path='' as $$
select l.id,l.patient_id,l.caregiver_id,coalesce(nullif(p.preferred_name,''),p.full_name),c.full_name,l.relationship,l.status,l.authorized_at is not null,l.created_at
from private.caregiver_links l join public.patients p on p.id=l.patient_id join public.profiles c on c.id=l.caregiver_id join public.profiles actor on actor.id=auth.uid() and actor.active
where actor.role='admin' or (actor.role='esf' and private.is_esf_manager(p.esf_id)) or (actor.role='caregiver' and l.caregiver_id=actor.id and l.authorized_at is not null and l.status in ('pending','active') and p.active and exists(select 1 from public.esfs e where e.id=p.esf_id and e.active))
order by l.created_at desc,l.id
$$;
revoke all on function private.list_caregiver_links() from public,anon,authenticated,service_role;
grant execute on function private.list_caregiver_links() to authenticated;
grant execute on function private.manage_caregiver_link(text,uuid,uuid,uuid,text,text,text) to authenticated;
create function public.manage_caregiver_link(operation text,target_patient uuid default null,target_caregiver uuid default null,target_link uuid default null,relationship_kind text default null,basis text default null,evidence_reference text default null) returns uuid language sql security invoker set search_path='' as $$ select private.manage_caregiver_link(operation,target_patient,target_caregiver,target_link,relationship_kind,basis,evidence_reference) $$;
create function public.list_caregiver_links() returns table(id uuid,patient_id uuid,caregiver_id uuid,patient_name text,caregiver_name text,relationship text,status text,authorized boolean,created_at timestamptz) language sql stable security invoker set search_path='' as $$ select * from private.list_caregiver_links() $$;
revoke all on function public.manage_caregiver_link(text,uuid,uuid,uuid,text,text,text),public.list_caregiver_links() from public,anon,authenticated,service_role;
grant execute on function public.manage_caregiver_link(text,uuid,uuid,uuid,text,text,text),public.list_caregiver_links() to authenticated;
