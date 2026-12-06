import subprocess
import time
A='00000000-0000-4000-8000-000000000001'
B='00000000-0000-4000-8000-000000000002'
D='00000000-0000-4000-8000-000000000003'
P='00000000-0000-4000-8000-000000000004'
def run(sql):
    return subprocess.run(['psql','-X','-At','-v','ON_ERROR_STOP=1','-c',sql],capture_output=True,text=True)
def race(first, second, expected):
    proc=subprocess.Popen(['psql','-X','-v','ON_ERROR_STOP=1','-c','BEGIN; '+first+'; SELECT pg_sleep(2); COMMIT;'],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    time.sleep(.5)
    result=run(second)
    out,err=proc.communicate(timeout=15)
    assert proc.returncode==0,(out,err)
    assert result.returncode!=0 and expected in result.stderr,result
move=f"update esf_members set esf_id='{B}' where user_id='{D}'"
assign=f"insert into patients values('{P}','{A}','{D}')"
race(assign,move,'foreign key constraint')
assert run('select count(*) from patients').stdout.strip()=='1'
assert run(f"delete from patients;").returncode==0
race(move,assign,'foreign key constraint')
assert run('select count(*) from patients').stdout.strip()=='0'
assert run(f"select count(*) from esf_members where esf_id='{B}'").stdout.strip()=='1'
assert run(f"delete from esf_members").returncode==0
race(f"insert into esf_members values('{A}','{D}','doctor')",f"insert into esf_members values('{B}','{D}','doctor')",'unique constraint')
assert run('select count(*) from esf_members').stdout.strip()=='1'
print('PASS: assignment first, transfer first, duplicate membership')
