alter table public.patients add constraint patients_doctor_membership_fk foreign key (esf_id,doctor_id) references public.esf_members(esf_id,user_id) on update restrict on delete restrict;
create function private.guard_doctor_membership() returns trigger language plpgsql security definer set search_path='' as $$ begin
if tg_op='UPDATE' then
 if old.user_id is distinct from new.user_id or old.role is distinct from new.role then raise exception 'Membership identity is immutable' using errcode='42501'; end if;
end if;
if tg_op='INSERT' or tg_op='UPDATE' then
 if not exists(select 1 from public.esfs where id=new.esf_id and active) then raise exception 'Inactive destination ESF' using errcode='23514'; end if;
 if not exists(select 1 from public.profiles where id=new.user_id and role=case when new.role='manager' then 'esf' else 'doctor' end) then raise exception 'Invalid membership role' using errcode='23514'; end if;
end if;
return new;
end $$;
revoke all on function private.guard_doctor_membership() from public,anon,authenticated;
create trigger guard_doctor_membership before insert or update on public.esf_members for each row execute function private.guard_doctor_membership();