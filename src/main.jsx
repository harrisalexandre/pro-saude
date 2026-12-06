import React from "react";
import {createRoot} from "react-dom/client";
import Entry from "./Entry.jsx";
import {supabase} from "./supabase";
import "./styles.css";
class RenderBoundary extends React.Component {
  state={failed:false,busy:false,message:""};
  static getDerivedStateFromError(){return {failed:true}}
  componentDidCatch(error){console.error("Falha de renderização:",error)}
  logout=async()=>{
    if(this.state.busy)return;
    this.setState({busy:true,message:""});
    try {
      const {error}=await supabase.auth.signOut({scope:"local"});
      if(error)throw error;
      location.replace(location.pathname+"#login");
      location.reload();
    } catch {
      this.setState({busy:false,message:"Não foi possível sair. Verifique sua conexão e tente novamente."});
    }
  };
  render(){return this.state.failed?<div className="auth-page"><div className="auth-card" role="alert"><h1>Não foi possível exibir esta tela</h1><p>Tente novamente ou troque de conta.</p>{this.state.message&&<p>{this.state.message}</p>}<button type="button" className="primary-btn full" disabled={this.state.busy} onClick={()=>location.reload()}>TENTAR NOVAMENTE</button><button type="button" className="secondary-btn full" disabled={this.state.busy} onClick={this.logout}>{this.state.busy?"SAINDO…":"SAIR / TROCAR DE CONTA"}</button></div></div>:this.props.children}
}
createRoot(document.getElementById("root")).render(<React.StrictMode><RenderBoundary><Entry/></RenderBoundary></React.StrictMode>);
