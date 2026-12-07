import React, {useRef, useState} from "react";
import {supabase} from "../supabase";

export default function ElderlyRegistration({profile, patients, esfs}) {
  const [patientId, setPatientId] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const lock = useRef(false);
  const eligible = patients.filter(p => p.active === true && esfs.some(e => e.id === p.esf_id && e.active === true));
  const selected = eligible.find(p => p.id === patientId);
  async function submit(event) {
    event.preventDefault();
    if (lock.current || profile.role !== "admin" || profile.active !== true || !selected) return;
    if (password.length < 8 || password.length > 1024) return;
    lock.current = true;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const result = await supabase.functions.invoke("manage-staff-user", {
        body: {kind:"elderly", patient_id:selected.id, full_name:selected.full_name, email:email.trim(), password}
      });
      if (result.error || result.data?.ok !== true || !result.data?.user?.id) {
        setError("Não foi possível confirmar o cadastro. Verifique se o paciente já possui acesso, se o e-mail está disponível e se a unidade está ativa. Em caso de dúvida, consulte a administração antes de repetir.");
        return;
      }
      setNotice("Acesso criado para " + selected.full_name + ".");
      setPatientId("");
      setEmail("");
    } catch {
      setError("Não foi possível confirmar o cadastro. Consulte a administração antes de repetir.");
    } finally {
      setPassword("");
      lock.current = false;
      setBusy(false);
    }
  }
  if (profile.role !== "admin" || profile.active !== true) return null;
  return <article className="panel-card">
    <h2>Acesso do idoso</h2>
    <p>Crie uma conta para um paciente existente. Cada paciente pode ter apenas uma conta. Use somente dados fictícios nesta demonstração.</p>
    {!eligible.length && <p role="status">Nenhum paciente ativo em uma ESF ativa disponível para seleção.</p>}
    <form onSubmit={submit}>
      <fieldset disabled={busy} style={{border:0,padding:0,margin:0,minWidth:0}}>
        <label className="field"><span>Paciente</span><select required value={patientId} onChange={e=>{setPatientId(e.target.value);setNotice("");setError("");}}>
          <option value="">Selecione um paciente</option>
          {eligible.map(p=><option key={p.id} value={p.id}>{p.full_name} — {esfs.find(e=>e.id===p.esf_id)?.name} — {p.id}</option>)}
        </select></label>
        {selected && <p>Paciente selecionado: <strong>{selected.full_name}</strong></p>}
        <label className="field"><span>E-mail de acesso</span><input type="email" required maxLength={254} autoComplete="off" value={email} onChange={e=>setEmail(e.target.value)}/></label>
        <label className="field"><span>Senha inicial (mínimo de 8 caracteres)</span><input type="password" required minLength={8} maxLength={1024} autoComplete="new-password" value={password} onChange={e=>setPassword(e.target.value)}/></label>
        <button type="submit" className="primary-btn" disabled={busy||!selected}>{busy?"Cadastrando…":"Criar acesso do idoso"}</button>
      </fieldset>
    </form>
    {error&&<p role="alert">{error}</p>}
    {notice&&<p role="status">{notice}</p>}
  </article>;
}
