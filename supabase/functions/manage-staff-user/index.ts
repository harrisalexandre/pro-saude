import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 const json=(x,s=200)=>new Response(JSON.stringify(x),{status:s,headers:{...cors,"Content-Type":"application/json"}});
 try{
  const auth=req.headers.get("Authorization"); if(!auth) return json({error:"Não autenticado"},401);
  const admin=createClient(Deno.env.get("SUPABASE_URL"),Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
  const token=auth.replace(/^Bearer\s+/,"");
  const {data:{user},error:ue}=await admin.auth.getUser(token);
  if(ue||!user) return json({error:"Sessão inválida"},401);
  const {data:caller}=await admin.from("profiles").select("role,active").eq("id",user.id).single();
  if(!caller?.active) return json({error:"Usuário inativo"},403);
  const body=await req.json();
  if(!body.email||!body.password||!body.full_name) return json({error:"Nome, e-mail e senha são obrigatórios."},400);
  const kind=body.kind;
  let esfId=body.esf_id||null;
  if(kind==="esf"){
   if(caller.role!=="admin") return json({error:"Apenas o administrador pode cadastrar ESFs."},403);
   if(!body.esf_name) return json({error:"Nome da ESF é obrigatório."},400);
  } else if(kind==="doctor"){
   if(caller.role==="esf"){
    const {data:m}=await admin.from("esf_members").select("esf_id,role").eq("user_id",user.id).eq("role","manager").eq("esf_id",esfId).maybeSingle();
    if(!m) return json({error:"Você não pode cadastrar doutor nesta ESF."},403);
   } else if(caller.role!=="admin") return json({error:"Sem permissão para cadastrar doutores."},403);
   if(!esfId) return json({error:"ESF é obrigatória."},400);
  } else return json({error:"Tipo de usuário inválido."},400);
  const {data:created,error:ce}=await admin.auth.admin.createUser({email:body.email,password:body.password,email_confirm:true,user_metadata:{full_name:body.full_name}});
  if(ce) return json({error:ce.message},400);
  const uid=created.user.id;
  let createdEsfId: string | null = null;
  try{
   if(kind==="esf"){
    const {data:esf,error:ee}=await admin.from("esfs").insert({name:body.esf_name,code:body.code||null,address:body.address||null,phone:body.phone||null,created_by:user.id}).select("id").single();
    if(ee) throw ee; createdEsfId=esf.id; esfId=createdEsfId;
    const {error:pe}=await admin.from("profiles").insert({id:uid,full_name:body.full_name,role:"esf",phone:body.phone||null,active:true});
    if(pe) throw pe;
    const {error:me}=await admin.from("esf_members").insert({esf_id:esfId,user_id:uid,role:"manager"});
    if(me) throw me;
   }else{
    const {error:pe}=await admin.from("profiles").insert({id:uid,full_name:body.full_name,role:"doctor",phone:body.phone||null,active:true});
    if(pe) throw pe;
    const {error:me}=await admin.from("esf_members").insert({esf_id:esfId,user_id:uid,role:"doctor"});
    if(me) throw me;
   }
   return json({ok:true,user:{id:uid,email:created.user.email},esf_id:esfId});
  }catch(e){
   const failures: string[] = [];
   const cleanup = async (step: string, action: () => PromiseLike<{error: unknown}>) => {
    try { const result = await action(); if(result.error) failures.push(step); }
    catch { failures.push(step); }
   };
   await cleanup("membership", () => admin.from("esf_members").delete().eq("user_id",uid));
   await cleanup("profile", () => admin.from("profiles").delete().eq("id",uid));
   if(createdEsfId) await cleanup("new_esf", () => admin.from("esfs").delete().eq("id",createdEsfId));
   await cleanup("auth_user", () => admin.auth.admin.deleteUser(uid));
   if(failures.length) {
    console.error("manage-staff-user rollback incomplete", {steps: failures});
    return json({error:"Falha no cadastro e na reversão. Contate a administração antes de tentar novamente."},500);
   }
   throw e;
  }
 }catch(e){return json({error:e?.message||"Erro ao cadastrar usuário."},400);}
});