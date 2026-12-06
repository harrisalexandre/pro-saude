alter table public.activity_log add column previous_related_id uuid;
create or replace function private.record_activity() returns trigger language plpgsql security definer set search_path='' as $$
declare row_data jsonb; event_action text:=tg_op; target uuid; related uuid; previous_related uuid;
begin
 if tg_op='UPDATE' and new is not distinct from old then return new; end if;
 if tg_op='DELETE' then row_data:=to_jsonb(old); else row_data:=to_jsonb(new); end if;
 if tg_table_name='esf_members' then target:=(row_data->>'user_id')::uuid; related:=(row_data->>'esf_id')::uuid;
 if tg_op='UPDATE' then previous_related:=(to_jsonb(old)->>'esf_id')::uuid; end if;
 else target:=(row_data->>'id')::uuid; end if;
 if tg_op='UPDATE' and tg_table_name in ('profiles','esfs','patients') then
 if (to_jsonb(old)->>'active') is distinct from (row_data->>'active') then event_action:=case when row_data->>'active'='true' then 'ACTIVATE' else 'DEACTIVATE' end; end if;
 end if;
 insert into public.activity_log(actor_id,entity,entity_id,related_id,previous_related_id,action) values(auth.uid(),tg_table_name,target,related,previous_related,event_action);
 if tg_op='DELETE' then return old; end if; return new;
end $$;