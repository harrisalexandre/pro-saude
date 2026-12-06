create function private.validate_patient_registration() returns trigger language plpgsql set search_path='' as $$
declare digits text; s integer; i integer; d integer;
begin
new.full_name=btrim(new.full_name);
if new.full_name is null or char_length(new.full_name) not between 1 and 200 then raise exception 'Nome completo inválido' using errcode='23514'; end if;
if new.birth_date>current_date then raise exception 'Nascimento não pode ser futuro' using errcode='23514'; end if;
if new.cpf is not null then
if btrim(new.cpf)='' then new.cpf=null;
else
if new.cpf !~ '^[0-9. -]+$' then raise exception 'CPF inválido' using errcode='23514'; end if;
digits=regexp_replace(new.cpf,'[^0-9]','','g');
if length(digits)<>11 or digits=repeat(left(digits,1),11) then raise exception 'CPF inválido' using errcode='23514'; end if;
for d in 9..10 loop
s=0;
for i in 1..d loop s=s+substring(digits,i,1)::integer*(d+2-i); end loop;
if ((s*10)%11)%10<>substring(digits,d+1,1)::integer then raise exception 'CPF inválido' using errcode='23514'; end if;
end loop;
new.cpf=digits;
end if;
end if;
return new;
end $$;
revoke all on function private.validate_patient_registration() from public,anon,authenticated;
create trigger validate_patient_registration before insert or update of full_name,birth_date,cpf on public.patients for each row execute function private.validate_patient_registration();
create unique index patients_cpf_unique on public.patients(cpf) where cpf is not null;
