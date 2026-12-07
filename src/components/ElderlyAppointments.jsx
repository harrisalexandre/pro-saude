import React,{useEffect,useRef,useState} from "react";
import {supabase} from "../supabase";
const format=new Intl.DateTimeFormat("pt-BR",{timeZone:"America/Sao_Paulo",dateStyle:"full",timeStyle:"short"});
const labels={scheduled:"Agendada",confirmed:"Confirmada",completed:"Realizada",cancelled:"Cancelada"};
export default function ElderlyAppointments(){
 const [rows,setRows]=useState(null),[error,setError]=useState(""),[loading,setLoading]=useState(true);
 const generation=useRef(0);
 async function load(){
  const id=++generation.current;setLoading(true);setError("");
  try{
   const r=await supabase.rpc("elderly_appointments");
   if(id!==generation.current)return;
   if(r.error)throw r.error;
   setRows(r.data||[]);
  }catch{if(id===generation.current){setRows(null);setError("Não foi possível consultar seus agendamentos. Tente atualizar.");}}
  finally{if(id===generation.current)setLoading(false)}
 }
 useEffect(()=>{load();return()=>{generation.current++}},[]);
 const upcoming=(rows||[]).filter(a=>["scheduled","confirmed"].includes(a.status)&&Date.parse(a.scheduled_at)>=Date.now());
 const history=(rows||[]).filter(a=>!upcoming.includes(a)).reverse();
 function render(items){return items.map(a=><article className="elderly-content" key={a.id}>
  <h3>{a.specialty||"Consulta"}</h3>
  <p><strong>{format.format(new Date(a.scheduled_at))}</strong></p>
  <p>Local: {a.location||"Não informado"}</p>
  <p>Situação: {labels[a.status]||"Não informada"}</p>
 </article>)}
 return <div><p>Horários de Brasília. Para alterar um agendamento, procure sua equipe de saúde.</p>
 <button className="elderly-action" type="button" disabled={loading} onClick={load}>Atualizar consultas</button>
 {loading&&<p role="status">Carregando consultas…</p>}
 {error&&<p role="alert">{error}</p>}
 {!loading&&rows&&<><h2>Próximas consultas</h2>{upcoming.length?render(upcoming):<p>Nenhuma próxima consulta disponível.</p>}<h2>Histórico de consultas</h2>{history.length?render(history):<p>Nenhuma consulta no histórico.</p>}</>}
 </div>
}
