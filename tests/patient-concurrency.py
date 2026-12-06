import subprocess,time
def run(sql):
    return subprocess.run(['psql','-X','-At','-v','ON_ERROR_STOP=1','-c',sql],capture_output=True,text=True,timeout=15)
def race(first,second,success):
    p=subprocess.Popen(['psql','-X','-v','ON_ERROR_STOP=1','-c',"begin; "+first+"; select pg_advisory_xact_lock(91827); select pg_sleep(4); commit;"],stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    try:
        for _ in range(40):
            r=run("select count(*) from pg_locks where locktype='advisory' and objid=91827 and granted")
            if r.stdout.strip()=='1': break
            time.sleep(.05)
        else: raise AssertionError('first transaction not ready')
        r=run(second)
        assert (r.returncode==0)==success,r
        if not success: assert 'inactive patient' in r.stderr,r
        assert p.wait(timeout=15)==0,p.communicate()
    finally:
        if p.poll() is None: p.kill();p.wait()
race("update patients set active=false where id=1","insert into medications values(1,1)",False)
assert run("select count(*) from medications").stdout.strip()=='0'
assert run("update patients set active=true").returncode==0
race("insert into medications values(1,1)","update patients set active=false where id=1",True)
assert run("select count(*) from medications").stdout.strip()=='1'
assert run("select active from patients").stdout.strip()=='f'
print('PASS: deactivation first and clinical insertion first')
