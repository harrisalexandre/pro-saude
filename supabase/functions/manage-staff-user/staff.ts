import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
export function handler(legacy = false) { return async (req: Request) => {
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 const json=(x,s=200)=>new Response(JSON.stringify(x),{status:s,headers:{...cors,"Content-Type":"application/json"}});
 if(req.method!=="POST") return json({error:"Método não permitido"},405);
 try{
  const auth=req.headers.get("Authorization"); if(!auth || !/^Bearer\s+\S+$/i.test(auth)) return json({error:"Não autenticado"},401);
  const admin=createClient(Deno.env.get("SUPABASE_URL"),Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"));
  const token=auth.replace(/^Bearer\s+/i,"");
  const {data:{user},error:ue}=await admin.auth.getUser(token);
  if(ue||!user) return json({error:"Sessão inválida"},401);
  const {data:caller,error:profileError}=await admin.from("profiles").select("role,active").eq("id",user.id).single();
  if(profileError && profileError.code!=="PGRST116") return json({error:"Falha ao verificar autorização."},500);
  if(!caller?.active) return json({error:"Usuário inativo"},403);
  if(legacy && caller.role!=="admin") return json({error:"Sem permissão."},403);
  if(!["admin","esf"].includes(caller.role)) return json({error:"Sem permissão."},403);
  const {data:allowed,error:limitError}=await admin.rpc("consume_staff_registration_limit",{actor:user.id});
  if(limitError || typeof allowed!=="boolean") return json({error:"Não foi possível verificar o limite de cadastros."},503);
  if(!allowed) return new Response(JSON.stringify({error:"Limite de cadastros atingido. Tente novamente em cinco minutos."}),{status:429,headers:{...cors,"Content-Type":"application/json","Retry-After":"300"}});
  let body;
  try { body=await req.json(); } catch { return json({error:"JSON inválido."},400); }
  if(!body || typeof body!=="object" || Array.isArray(body)) return json({error:"Dados inválidos."},400);
  for(const field of ["email","password","full_name","esf_name","code","address","phone","esf_id"]) {
   if(body[field]!=null && typeof body[field]!=="string") return json({error:"Campo inválido: "+field},400);
  }
  for(const field of ["email","full_name","esf_name","code","address","phone","esf_id"]) if(typeof body[field]==="string") body[field]=body[field].trim();
  if(!body.email || body.email.length>254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.email) || !body.full_name || body.full_name.length>200 || typeof body.password!=="string" || body.password.length<8 || body.password.length>1024) return json({error:"Nome, e-mail ou senha inválidos. A senha deve ter pelo menos 8 caracteres."},400);
  for(const field of ["esf_name","code","address","phone"]) if(body[field]?.length>500) return json({error:"Campo muito longo: "+field},400);
  const kind=legacy?"doctor":body.kind;
  let esfId=body.esf_id||null;
  if(kind==="admin"){
   if(caller.role!=="admin") return json({error:"Sem permissão para cadastrar administradores."},403);
   esfId=null;
  } else if(kind==="elderly"){
   if(caller.role!=="admin") return json({error:"Apenas o administrador pode cadastrar acesso do idoso."},403);
   if(typeof body.patient_id!=="string"||!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(body.patient_id)) return json({error:"Paciente inválido."},400);
   esfId=null;
  } else if(kind==="caregiver"){
   if(caller.role!=="admin") return json({error:"Apenas o administrador pode cadastrar cuidadores."},403);
   esfId=null;
  } else if(kind==="esf"){
   if(caller.role!=="admin") return json({error:"Apenas o administrador pode cadastrar ESFs."},403);
   if(!body.esf_name) return json({error:"Nome da ESF é obrigatório."},400);
  } else if(kind==="doctor"){
   if(!esfId || !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(esfId)) return json({error:"ESF inválida."},400);
   if(caller.role==="esf"){
    const {data:m,error:membershipError}=await admin.from("esf_members").select("esf_id,role").eq("user_id",user.id).eq("role","manager").eq("esf_id",esfId).maybeSingle();
    if(membershipError) return json({error:"Falha ao verificar vínculo."},500);
    if(!m) return json({error:"Você não pode cadastrar doutor nesta ESF."},403);
   } else if(caller.role!=="admin") return json({error:"Sem permissão para cadastrar doutores."},403);
   const {data:unit,error:unitError}=await admin.from("esfs").select("id,active").eq("id",esfId).maybeSingle();
   if(unitError) return json({error:"Falha ao verificar ESF."},500);
   if(!unit?.active) return json({error:"ESF inexistente ou inativa."},400);
  } else return json({error:"Tipo de usuário inválido."},400);
  const {data:created,error:ce}=await admin.auth.admin.createUser({email:body.email,password:body.password,email_confirm:true,user_metadata:{full_name:body.full_name}});
  if(ce) return json({error:"Não foi possível criar o acesso."},ce.status && ce.status<500?400:500);
  if(!created?.user?.id) return json({error:"Falha ao criar acesso."},500);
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
   }else if(kind==="elderly"){
    const {error:pe}=await admin.rpc("register_elderly_profile",{actor:user.id,new_user:uid,target_patient:body.patient_id});
    if(pe) throw pe;
   }else if(kind==="admin"||kind==="caregiver"){
    const {error:pe}=await admin.from("profiles").insert({id:uid,full_name:body.full_name,role:kind,phone:body.phone||null,active:true});
    if(pe) throw pe;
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
 }catch{console.error("staff registration failed");return json({error:"Não foi possível concluir o cadastro."},500);}
}; }