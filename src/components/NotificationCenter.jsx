import React,{useEffect,useRef,useState} from "react";
import {supabase} from "../supabase";
const labels={sos:"Atualização de pedido de ajuda. Consulte a seção SOS.",medication:"Lembrete de medicamento. Consulte seus horários e registros.",appointment:"Lembrete de consulta. Confira sua agenda atual."};
const fmt=new Intl.DateTimeFormat("pt-BR",{timeZone:"America/Sao_Paulo",dateStyle:"short",timeStyle:"short"});
export default function NotificationCenter({elderly=false}){
 const [rows,setRows]=useState(null),[error,setError]=useState(""),[busy,setBusy]=useState(false),[expanded,setExpanded]=useState(false);
 const seq=useRef(0),lock=useRef(false);
 async function load(){const n=++seq.current;try{const r=await supabase.rpc("my_notifications");if(r.error)throw r.error;if(n===seq.current){setRows(r.data||[]);setError("")}}catch{if(n===seq.current){setRows(null);setError("Não foi possível consultar notificações.")}}}
 useEffect(()=>{load();const refresh=()=>{if(document.visibilityState==="visible"&&!lock.current)load()};const timer=setInterval(refresh,30000);document.addEventListener("visibilitychange",refresh);return()=>{seq.current++;clearInterval(timer);document.removeEventListener("visibilitychange",refresh)}},[]);
 async function read(id){if(lock.current)return;lock.current=true;setBusy(true);try{const r=await supabase.rpc("read_notification",{target_notification:id});if(r.error||r.data!==true)throw Error("Falha");await load()}catch{setError("Não foi possível marcar como lida.")}finally{lock.current=false;setBusy(false)}}
 const cls=elderly?"elderly-action":"secondary-btn";
 return <><h2>Notificações</h2><p role="status">{rows?rows.filter(n=>!n.read_at).length+" não lida(s) nas últimas 100 notificações" :error?"Notificações indisponíveis.":"Consultando notificações…"}</p>{error&&<p role="alert">{error}</p>}
 <button type="button" className={cls} aria-expanded={expanded} onClick={()=>setExpanded(v=>!v)}>{expanded?"Ocultar notificações":"Ver notificações"}</button>
 {expanded&&<div className="pp-enter"><p>Registros internos gerados durante a consulta do aplicativo. Confira sempre a situação atual nas seções correspondentes.</p><button type="button" className={cls} disabled={busy} onClick={load}>Atualizar notificações</button>{rows?.length===0&&<p>Nenhuma notificação.</p>}{rows?.map(n=><div key={n.id} className={elderly?"elderly-content":"admin-row"}><div><strong>{labels[n.kind]||"Notificação"}</strong><p>{fmt.format(new Date(n.created_at))} · {n.read_at?"Lida":"Não lida"}</p></div>{!n.read_at&&<button type="button" className={cls} disabled={busy} onClick={()=>read(n.id)}>Marcar como lida</button>}</div>)}</div>}
 </>;
}
