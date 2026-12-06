import subprocess,time
def run(sql):
    return subprocess.run(['psql','-X','-At','-v','ON_ERROR_STOP=1','-c',sql],capture_output=True,text=True,timeout=20)
def check(sql):
    r=run(sql)
    assert r.returncode==0,r.stderr
    return r.stdout.strip()
def race(first,second,success):
    p=subprocess.Popen(['psql','-X','-v','ON_ERROR_STOP=1','-c',"begin; "+first+"; select pg_advisory_xact_lock(91828); select pg_sleep(3); commit;"],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    try:
        for _ in range(60):
            if check("select count(*) from pg_locks where locktype='advisory' and objid=91828 and granted")=='1': break
            time.sleep(.05)
        else: raise AssertionError('first transaction not ready')
        r=run(second)
        assert (r.returncode==0)==success,r
        if not success: assert 'Clinical authorization revoked' in r.stderr,r
        assert p.wait(timeout=20)==0,p.communicate()
    finally:
        if p.poll() is None: p.kill();p.wait()
actor="'00000000-0000-4000-8000-000000000002'"
pid="'00000000-0000-4000-8000-000000000001'"
unit="'00000000-0000-4000-8000-000000000003'"
prefix=f"set request.jwt.claim.sub={actor}; set role authenticated; "
def reset():
    check(f"update profiles set active=true; update esfs set active=true; update patients set doctor_id={actor}; insert into esf_members values({unit},{actor},'doctor') on conflict do nothing; delete from medications; delete from appointments")
for table in ['medications','appointments']:
    for revoke in ["update patients set doctor_id=null","update profiles set active=false","update esfs set active=false","delete from esf_members"]:
        reset()
        action=prefix+f"insert into {table}(id,patient_id) values(1,{pid})"
        race(revoke,action,False)
        assert check(f"select count(*) from {table}")=='0'
        reset()
        race(action,revoke,True)
        assert check(f"select count(*) from {table}")=='1'
print('PASS: 16 authorization races (insert, both tables, four revocations, both orders)')
