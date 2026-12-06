create schema private;
create role anon;
create role authenticated;
create table public.patients(id integer primary key,full_name text,birth_date date,cpf text,phone text);
\i supabase/migrations/20261206201903_phase_2_4_patient_registration_validation.sql
\i supabase/migrations/20261206202624_phase_2_4_patient_phone_validation.sql
insert into patients values(1,' Test patient ',null,null,null);
do $$ begin
if (select full_name from patients where id=1)<>'Test patient' then raise exception 'trim failed'; end if;
begin insert into patients values(2,' ',null,null,null); raise exception 'blank accepted'; exception when check_violation then null; end;
begin insert into patients values(2,'Test',current_date+1,null,null); raise exception 'future accepted'; exception when check_violation then null; end;
begin insert into patients values(2,'Test',null,'11111111111',null); raise exception 'invalid accepted'; exception when check_violation then null; end;
begin insert into patients values(2,'Test',null,null,'123'); raise exception 'short phone accepted'; exception when check_violation then null; end;
insert into patients values(2,'Test',null,'','(00) 00000-0000');
if (select cpf is not null from patients where id=2) then raise exception 'blank CPF not normalized'; end if;
end $$;
select 'PASS: trim, blank name, future date, repeated CPF, short phone, optional CPF and formatted phone';

insert into patients values(3,'Synthetic test',null,'529.982.247-25',null);
do $$ begin
if (select cpf from patients where id=3)<>'52998224725' then raise exception 'CPF normalization failed'; end if;
begin insert into patients values(4,'Synthetic duplicate',null,'52998224725',null); raise exception 'duplicate accepted'; exception when unique_violation then null; end;
begin insert into patients values(4,'Synthetic invalid',null,'52998224726',null); raise exception 'invalid checksum accepted'; exception when check_violation then null; end;
end $$;
select 'PASS CPF normalization, duplicate denial, checksum denial';
