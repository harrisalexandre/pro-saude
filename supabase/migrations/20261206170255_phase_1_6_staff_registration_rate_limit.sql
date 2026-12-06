create table private.staff_registration_limits (user_id uuid primary key references auth.users(id) on delete cascade, window_start timestamptz not null, attempts integer not null check(attempts between 1 and 20));
alter table private.staff_registration_limits enable row level security;
revoke all on private.staff_registration_limits from public,anon,authenticated;
grant select,insert,update on private.staff_registration_limits to service_role;
grant usage on schema private to service_role;
create function public.consume_staff_registration_limit(actor uuid) returns boolean language plpgsql security invoker set search_path='' as $$
declare accepted boolean; t timestamptz:=clock_timestamp();
begin
insert into private.staff_registration_limits as l(user_id,window_start,attempts) values(actor,t,1)
on conflict(user_id) do update set window_start=case when l.window_start<=t-interval '5 minutes' then t else l.window_start end, attempts=case when l.window_start<=t-interval '5 minutes' then 1 else l.attempts+1 end
where l.window_start<=t-interval '5 minutes' or l.attempts<20 returning true into accepted;
return coalesce(accepted,false);
end; $$;
revoke all on function public.consume_staff_registration_limit(uuid) from public,anon,authenticated;
grant execute on function public.consume_staff_registration_limit(uuid) to service_role;