import {confirmAction} from "./ConfirmDialog";
import React,{useEffect,useRef,useState} from "react";
import {supabase} from "../supabase";
const dayFormat = new Intl.DateTimeFormat("pt-BR",{timeZone:"America/Sao_Paulo",dateStyle:"short"});
const format = new Intl.DateTimeFormat("pt-BR",{timeZone:"America/Sao_Paulo",hour:"2-digit",minute:"2-digit"});
export default function ElderlyMedications(){
 const [data,setData]=useState(null),[error,setError]=useState(""),[notice,setNotice]=useState(""),[busy,setBusy]=useState(false);
 const lock=useRef(false), generation=useRef(0);
 async function load(){
  const id=++generation.current;
  try{
   const [m,d]=await Promise.all([supabase.rpc("elderly_medications"),supabase.rpc("elderly_today_doses")]);
   if(id!==generation.current)return;
   if(m.error||d.error)throw Error("Falha na consulta");
   setData({meds:m.data||[],doses:d.data||[]});setError("");
  }catch{if(id===generation.current){setData(null);setError("Não foi possível consultar seus medicamentos. Atualize para tentar novamente.");}}
 }
 useEffect(()=>{load();const refresh=()=>{if(!lock.current&&document.visibilityState==="visible")load()};const timer=setInterval(refresh,30000);document.addEventListener("visibilitychange",refresh);return()=>{clearInterval(timer);document.removeEventListener("visibilitychange",refresh);generation.current++}},[]);
 async function confirm(m,d){
  if(lock.current||!d.can_confirm)return;
  if(dayFormat.format(new Date(d.scheduled_at))!==dayFormat.format(new Date())){await load();return;}
  if(!await confirmAction("Você confirma que tomou "+m.name+" referente ao dia "+dayFormat.format(new Date(d.scheduled_at))+", horário "+format.format(new Date(d.scheduled_at))+"?"))return;
  lock.current=true;setBusy(true);setNotice("");setError("");
  try{
   const r=await supabase.rpc("elderly_confirm_dose",{target_medication:m.id,target_time:d.scheduled_at});
   if(r.error||r.data!==true)throw Error("Falha");
   setNotice("Registro de tomada confirmado.");
   await load();
  }catch{await load();setError("Não foi possível confirmar o registro. Confira a situação atual antes de tentar novamente.");}
  finally{lock.current=false;setBusy(false)}
 }
 return <div>
  <p>Horários de Brasília. Os registros são do dia atual. Confirme somente se você realmente tomou o medicamento. Siga a prescrição da sua equipe de saúde.</p>
  <button className="elderly-action" type="button" disabled={busy} onClick={load}>Atualizar medicamentos</button>
  {notice&&<p role="status">{notice}</p>}{error&&<p role="alert">{error}</p>}
  {!data&&!error&&<p role="status">Carregando medicamentos…</p>}
  {data&&!data.meds.length&&<p>Nenhum medicamento ativo disponível.</p>}
  {data?.meds.map(m=><article className="elderly-content" key={m.id}>
   <h2>{m.name}</h2><p>Dose: {m.dose||"Não informada"}</p>{m.form&&<p>Apresentação: {m.form}</p>}{m.instructions&&<p>Orientações: {m.instructions}</p>}
   <p>Horários prescritos: {m.schedules?.length?m.schedules.join(", "):"Não informados"}</p>
   {data.doses.filter(d=>d.medication_id===m.id).map(d=><div key={d.scheduled_at}>
    <p><strong>{format.format(new Date(d.scheduled_at))}</strong> — {d.recorded_at?"Tomada registrada":d.can_confirm?"Sem registro":"Horário futuro"}</p>
    {d.can_confirm&&!d.recorded_at&&<button className="elderly-action" type="button" disabled={busy} onClick={()=>confirm(m,d)}>Confirmar tomada às {format.format(new Date(d.scheduled_at))}</button>}
   </div>)}
  </article>)}
 </div>
}
