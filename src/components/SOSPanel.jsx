import {confirmAction} from "./ConfirmDialog";
import React,{useEffect,useRef,useState} from "react";
import {supabase} from "../supabase";
const fmt=new Intl.DateTimeFormat("pt-BR",{timeZone:"America/Sao_Paulo",dateStyle:"short",timeStyle:"short"});
function useSOS(rpc){
 const [rows,setRows]=useState(null),[error,setError]=useState("");
 const seq=useRef(0);
 async function load(){
  const n=++seq.current;
  try{const r=await supabase.rpc(rpc);if(r.error)throw r.error;if(n===seq.current){setRows(r.data||[]);setError("")}}
  catch{if(n===seq.current){setRows(null);setError("Não foi possível consultar os pedidos de ajuda.")}}
 }
 useEffect(()=>{load();const refresh=()=>{if(document.visibilityState==="visible")load()};const timer=setInterval(refresh,10000);document.addEventListener("visibilitychange",refresh);return()=>{seq.current++;clearInterval(timer);document.removeEventListener("visibilitychange",refresh)}},[rpc]);
 return {rows,error,load};
}
const status=s=>s==="acknowledged"?"Recebimento confirmado":"Aguardando confirmação";
export function ElderlySOS(){
 const {rows,error,load}=useSOS("elderly_open_sos");
 const [busy,setBusy]=useState(false),[notice,setNotice]=useState("");
 const lock=useRef(false),open=rows?.[0];
 async function request(){
  if(lock.current||open||!rows)return;
  if(!await confirmAction("Registrar pedido de ajuda para seus cuidadores no aplicativo?"))return;
  lock.current=true;setBusy(true);setNotice("");
  try{const r=await supabase.rpc("elderly_request_sos");if(r.error||!r.data?.length)throw Error("Falha");setNotice("Pedido registrado no aplicativo. Isso não garante atendimento.");}
  catch{setNotice("Não foi possível confirmar o registro. Verifique a situação e seus vínculos antes de tentar novamente.");}
  finally{await load();lock.current=false;setBusy(false)}
 }
 return <><h2>SOS — Pedido de ajuda</h2><p>Este recurso não substitui serviços de emergência. Em emergência médica, ligue 192.</p><p>Os cuidadores precisam consultar o aplicativo. Não há garantia de atendimento.</p>
 {error&&<p role="alert">{error}</p>}{!rows&&!error&&<p role="status">Consultando pedidos…</p>}
 {rows?.length===0&&<p role="status">Nenhum pedido de ajuda aberto.</p>}
 {open&&<p role="status">{status(open.status)} — {fmt.format(new Date(open.created_at))}</p>}
 {notice&&<p role="status">{notice}</p>}
 <button type="button" className="elderly-action" style={{background:"#a71919",color:"#fff"}} disabled={busy||!rows||!!open} onClick={request}>{busy?"Registrando…":"Solicitar ajuda (SOS)"}</button>
 <button type="button" className="elderly-action" disabled={busy} onClick={load}>Atualizar situação</button></>
}
export function CaregiverSOS(){
 const {rows,error,load}=useSOS("caregiver_open_sos");
 const history=useSOS("caregiver_sos_history");
 const [busy,setBusy]=useState(false),[notice,setNotice]=useState("");
 const lock=useRef(false);
 async function change(s,operation){
  if(lock.current||!await confirmAction(operation==="acknowledge"?"Confirmar que você recebeu este pedido?":"Encerrar este pedido de ajuda? O encerramento não comprova atendimento."))return;
  lock.current=true;setBusy(true);setNotice("");
  try{const r=await supabase.rpc("caregiver_change_sos",{target_request:s.id,operation});if(r.error||r.data!==true)throw Error("Falha");setNotice(operation==="acknowledge"?"Recebimento confirmado.":"Pedido encerrado.");}
  catch{setNotice("Não foi possível confirmar a alteração. Confira a situação atual.")}
  finally{await Promise.all([load(),history.load()]);lock.current=false;setBusy(false)}
 }
 return <article className="panel-card"><h2>Pedidos de ajuda (SOS)</h2><p>Alertas internos; não substituem serviços de emergência.</p><button type="button" className="secondary-btn" disabled={busy} onClick={()=>{load();history.load()}}>Atualizar pedidos</button>
 {notice&&<p role="status">{notice}</p>}{error&&<p role="alert">{error}</p>}{!rows&&!error&&<p role="status">Carregando pedidos…</p>}
 {rows&&<p role="status">{rows.length} pedido(s) aberto(s)</p>}
 {rows?.map(s=><div className="admin-row" key={s.id}><div className="list-main"><strong>{s.patient_name}</strong><span>{status(s.status)} — {fmt.format(new Date(s.created_at))}</span></div><button type="button" className="primary-btn" disabled={busy} onClick={()=>change(s,s.status==="pending"?"acknowledge":"resolve")}>{s.status==="pending"?"Confirmar recebimento":"Encerrar pedido"}</button></div>)}
 <h3>Histórico de pedidos encerrados</h3>{history.error&&<p role="alert">{history.error}</p>}{!history.rows&&!history.error&&<p role="status">Carregando histórico…</p>}{history.rows?.length===0&&<p>Nenhum pedido encerrado.</p>}
 {history.rows?.map(s=><div className="admin-row" key={s.id}><div className="list-main"><strong>{s.patient_name}</strong><span>Solicitado: {fmt.format(new Date(s.created_at))}</span><span>Confirmado: {fmt.format(new Date(s.acknowledged_at))}</span><span>Encerrado: {fmt.format(new Date(s.resolved_at))}</span></div></div>)}
 </article>
}
