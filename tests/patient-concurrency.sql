create table patients(id integer primary key,active boolean not null);
create table medications(id integer primary key,patient_id integer references patients);
insert into patients values(1,true);
create function check_active() returns trigger language plpgsql as $$ begin
perform 1 from patients where id=new.patient_id and active for share;
if not found then raise exception 'inactive patient' using errcode='23514'; end if;
return new;
end $$;
create trigger check_active before insert on medications for each row execute function check_active();
