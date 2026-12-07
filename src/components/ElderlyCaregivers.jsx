import React,{useEffect,useRef,useState} from "react";
import {supabase} from "../supabase";
const labels={family:"Familiar",caregiver:"Cuidador"};
export default function ElderlyCaregivers(){
 const [rows,setRows]=useState(null),[error,setError]=useState(""),[loading,setLoading]=useState(true);
 const generation=useRef(0);
 async function load(){
  const id=++generation.current;setLoading(true);setError("");setRows(null);
  try{
   const r=await supabase.rpc("elderly_caregivers");
   if(id!==generation.current)return;
   if(r.error)throw r.error;
   setRows(r.data||[]);
  }catch{if(id===generation.current)setError("Não foi possível consultar seus familiares e cuidadores. Tente atualizar.")}
  finally{if(id===generation.current)setLoading(false)}
 }
 useEffect(()=>{load();const refresh=()=>{if(document.visibilityState==="visible")load()};const timer=setInterval(refresh,30000);document.addEventListener("visibilitychange",refresh);return()=>{clearInterval(timer);document.removeEventListener("visibilitychange",refresh);generation.current++}},[]);
 return <div><p>Aqui estão os familiares e cuidadores com vínculo ativo e autorizado. Para solicitar alterações, procure sua equipe responsável.</p>
 <button className="elderly-action" type="button" disabled={loading} onClick={load}>Atualizar lista</button>
 {loading&&<p role="status">Carregando familiares e cuidadores…</p>}
 {error&&<p role="alert">{error}</p>}
 {!loading&&rows&&(!rows.length?<p>Nenhum familiar ou cuidador autorizado disponível.</p>:rows.map(c=><article className="elderly-content" key={c.id}><h2>{c.full_name}</h2><p>{labels[c.relationship]||"Pessoa autorizada"}</p><p>Vínculo ativo</p></article>))}
 </div>
}
