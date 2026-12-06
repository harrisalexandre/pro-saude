import assert from 'node:assert/strict';
import fs from 'node:fs';
const root='supabase/functions/';
const source=fs.readFileSync(root+'manage-staff-user/staff.ts','utf8');
assert.equal(source,fs.readFileSync(root+'admin-create-doctor/staff.ts','utf8'));
const code=source.replace(/^import .*\n/,'').replace('export function handler','function handler').replace('req: Request','req').replace('createdEsfId: string | null','createdEsfId').replace('failures: string[]','failures').replace('step: string, action: () => PromiseLike<{error: unknown}>','step, action');
const unit='11111111-1111-4111-8111-111111111111';
const body={kind:'doctor',email:'test@example.invalid',password:'Example123!',full_name:'Test',esf_id:unit};
function fixture(o={}){
 const state=new Set(), calls=[];
 const error={message:'injected'};
 const client={auth:{getUser:async()=>({data:{user:{id:'actor'}}}),admin:{createUser:async()=>{state.add('auth');return {data:{user:{id:'new',email:body.email}}}},deleteUser:async()=>{calls.push('auth');state.delete('auth');return {error:null}}}},rpc:async()=>({data:o.allowed??true,error:o.rpcError?error:null}),from(table){
 let op='read';
 const q={select(){return q},eq(){return q},insert(){op='insert';return q},delete(){op='delete';return q},single(){return Promise.resolve(result())},maybeSingle(){return Promise.resolve(result())},then(resolve,reject){return Promise.resolve(result()).then(resolve,reject)}};
 function result(){if(op==='read'){return {data:table==='profiles'?{role:o.role??'admin',active:o.active??true}:table==='esf_members'?(o.member===false?null:{esf_id:unit}):{id:unit,active:o.unitActive??true},error:null}}
 if(op==='insert'){if(o.fail===table)return {error};state.add(table);return {data:{id:unit},error:null}}
 calls.push(table);if(o.cleanupFail===table)return {error};state.delete(table);return {error:null}}
 return q}};
 const handler=new Function('createClient','Deno',code+'\nreturn handler;')(()=>client,{env:{get:()=>''}})(o.legacy??false);
 return {state,calls,run:(b=body)=>handler(new Request('https://example.invalid',{method:'POST',headers:{Authorization:'Bearer mock'},body:JSON.stringify(b)}))};
}
let count=0;
for(const [name,o,b,status] of [
 ['admin creation',{}, {...body,kind:'admin'},200],['manager admin denied',{role:'esf'}, {...body,kind:'admin'},403],['admin rollback',{fail:'profiles'}, {...body,kind:'admin'},500],['doctor denied',{role:'doctor'},body,403],['inactive denied',{active:false},body,403],['manager legacy denied',{role:'esf',legacy:true},body,403],['cross ESF denied',{role:'esf',member:false},body,403],['inactive ESF',{unitActive:false},body,400],['short password',{}, {...body,password:'1234567'},400],['rate limit',{allowed:false},body,429],['rate failure',{rpcError:true},body,503],['valid doctor',{},body,200],['legacy admin',{legacy:true},body,200],['profile rollback',{fail:'profiles'},body,500],['membership rollback',{fail:'esf_members'},body,500],['ESF rollback',{fail:'esf_members'},{...body,kind:'esf',esf_name:'Test'},500],['ESF insert failure',{fail:'esfs'},{...body,kind:'esf',esf_name:'Test'},500],['cleanup failure',{fail:'esf_members',cleanupFail:'profiles'},body,500]
]){const f=fixture(o),r=await f.run(b);assert.equal(r.status,status,name);if(status!==200&&!o.cleanupFail)assert.equal(f.state.size,0,name);if(o.fail)assert.ok(f.calls.includes('auth'),name);if(o.cleanupFail)assert.match((await r.json()).error,/reversão/);console.log('PASS',name);count++}
console.log(count+' scenarios passed (mocked dependencies)');
