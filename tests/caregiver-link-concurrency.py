import subprocess,time
def run(sql):
    return subprocess.run(['psql','-X','-At','-v','ON_ERROR_STOP=1','-c',sql],capture_output=True,text=True,timeout=20)
def check(sql):
    r=run(sql)
    assert r.returncode==0,r.stderr
    return r.stdout.strip()
a='00000000-0000-4000-8000-000000000001'
c='00000000-0000-4000-8000-000000000002'
p='00000000-0000-4000-8000-000000000003'
check(f"insert into profiles values('{a}','admin',true),('{c}','caregiver',true); insert into patients values('{p}')")
insert=f"insert into private.caregiver_links(patient_id,caregiver_id,relationship,created_by) values('{p}','{c}','family','{a}')"
for commit in [True,False]:
    proc=subprocess.Popen(['psql','-X','-v','ON_ERROR_STOP=1','-c','begin; '+insert+'; select pg_advisory_xact_lock(91829); select pg_sleep(4); '+('commit' if commit else 'rollback')+';'],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    try:
        for _ in range(100):
            if check("select count(*) from pg_locks where locktype='advisory' and objid=91829 and granted")=='1': break
            time.sleep(.05)
        else: raise AssertionError('first transaction not ready')
        result=run(insert)
        assert proc.wait(timeout=20)==0,proc.communicate()
        assert (result.returncode!=0)==commit,result
        if commit: assert 'caregiver_links_open_pair' in result.stderr,result.stderr
        assert check(f"select count(*) from private.caregiver_links where patient_id='{p}' and status='pending'")=='1'
        check(f"update private.caregiver_links set status='revoked',revoked_at=now() where patient_id='{p}' and status='pending'")
    finally:
        if proc.poll() is None: proc.kill();proc.wait()
print('PASS: concurrent duplicate rejected after commit; accepted after rollback')
