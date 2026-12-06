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
        if not success: assert 'Clinical write requires active patient' in r.stderr,r
        assert p.wait(timeout=15)==0,p.communicate()
    finally:
        if p.poll() is None: p.kill();p.wait()
pid="'00000000-0000-4000-8000-000000000001'"
for table in ['medications','appointments']:
    for operation in ['insert','update','delete']:
        assert run(f"update patients set active=true; delete from {table}").returncode==0
        if operation!='insert': assert run(f"insert into {table} values(1,{pid})").returncode==0
        action={'insert':f"insert into {table} values(1,{pid})",'update':f"update {table} set id=2 where id=1",'delete':f"delete from {table} where id=1"}[operation]
        race("update patients set active=false",action,False)
        assert run("update patients set active=true").returncode==0
        race(action,"update patients set active=false",True)
        assert run("select active from patients").stdout.strip()=='f'
print('PASS: 12 races across both clinical tables and all write operations')
