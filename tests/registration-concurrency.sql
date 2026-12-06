create schema private;
create table private.staff_registration_limits(user_id uuid primary key,window_start timestamptz not null,attempts integer not null check(attempts between 1 and 20));
CREATE OR REPLACE FUNCTION public.consume_staff_registration_limit(actor uuid)
RETURNS boolean LANGUAGE plpgsql SET search_path TO '' AS $function$
declare accepted boolean; t timestamptz:=clock_timestamp();
begin
insert into private.staff_registration_limits as l(user_id,window_start,attempts) values(actor,t,1)
on conflict(user_id) do update set window_start=case when l.window_start<=t-interval '5 minutes' then t else l.window_start end, attempts=case when l.window_start<=t-interval '5 minutes' then 1 else l.attempts+1 end
where l.window_start<=t-interval '5 minutes' or l.attempts<20 returning true into accepted;
return coalesce(accepted,false);
end; $function$;
