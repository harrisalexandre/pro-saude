import React from "react";
import {createRoot} from "react-dom/client";
let pending=false;
export function confirmAction(message){
 if(pending)return Promise.resolve(false);
 pending=true;
 return new Promise(resolve=>{
  const host=document.createElement("div");document.body.append(host);
  const root=createRoot(host);const previous=document.activeElement;
  function finish(value){root.unmount();host.remove();pending=false;previous?.focus?.({preventScroll:true});resolve(value)}
  function Dialog(){const ref=React.useRef(null);React.useEffect(()=>{ref.current.showModal()},[]);
   return <dialog ref={ref} className="pp-confirm" aria-labelledby="pp-confirm-title" aria-describedby="pp-confirm-message" onCancel={e=>{e.preventDefault();finish(false)}}><h2 id="pp-confirm-title">Confirmar ação</h2><p id="pp-confirm-message">{message}</p><div className="logout-actions"><button type="button" autoFocus className="secondary-btn" onClick={()=>finish(false)}>Cancelar</button><button type="button" className="primary-btn" onClick={()=>finish(true)}>Confirmar</button></div></dialog>
  }
  root.render(<Dialog/>);
 });
}
