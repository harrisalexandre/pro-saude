create table public.activity_log (
 id bigint generated always as identity primary key,
 occurred_at timestamptz not null default clock_timestamp(),
 actor_id uuid,
 entity text not null check(entity in ('profiles','esfs','patients','esf_members')),
 entity_id uuid not null,
 related_id uuid,
 action text not null check(action in ('INSERT','UPDATE','DELETE','ACTIVATE','DEACTIVATE'))
);
alter table public.activity_log enable row level security;
revoke all on public.activity_log from public,anon,authenticated,service_role;
grant select on public.activity_log to authenticated;
create policy "active admins read activity" on public.activity_log for select to authenticated using (private.is_admin());
create index activity_log_recent_idx on public.activity_log (occurred_at desc,id desc);
create function private.record_activity() returns trigger language plpgsql security definer set search_path='' as $$
declare row_data jsonb; event_action text:=tg_op; target uuid; related uuid;
begin
 if tg_op='UPDATE' and new is not distinct from old then return new; end if;
 if tg_op='DELETE' then row_data:=to_jsonb(old); else row_data:=to_jsonb(new); end if;
 if tg_table_name='esf_members' then target:=(row_data->>'user_id')::uuid; related:=(row_data->>'esf_id')::uuid;
 else target:=(row_data->>'id')::uuid; end if;
 if tg_op='UPDATE' and tg_table_name in ('profiles','esfs','patients') then
  if (to_jsonb(old)->>'active') is distinct from (row_data->>'active') then
   event_action:=case when row_data->>'active'='true' then 'ACTIVATE' else 'DEACTIVATE' end;
  end if;
 end if;
 insert into public.activity_log(actor_id,entity,entity_id,related_id,action) values(auth.uid(),tg_table_name,target,related,event_action);
 if tg_op='DELETE' then return old; end if; return new;
end; $$;
revoke all on function private.record_activity() from public,anon,authenticated,service_role;
create trigger audit_profiles after insert or update or delete on public.profiles for each row execute function private.record_activity();
create trigger audit_esfs after insert or update or delete on public.esfs for each row execute function private.record_activity();
create trigger audit_patients after insert or update or delete on public.patients for each row execute function private.record_activity();
create trigger audit_esf_members after insert or update or delete on public.esf_members for each row execute function private.record_activity();