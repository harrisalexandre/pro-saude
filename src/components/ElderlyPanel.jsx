import NotificationCenter from "./NotificationCenter";
import {ElderlySOS} from "./SOSPanel";
import ElderlyCaregivers from "./ElderlyCaregivers";
import ElderlyAppointments from "./ElderlyAppointments";
import ElderlyMedications from "./ElderlyMedications";
import React, {useState, useRef, useEffect} from "react";
import "./elderly.css";

const sections = ["Meus medicamentos", "Minhas consultas", "Meus familiares", "Meu perfil"];

export default function ElderlyPanel({profile, sessionActions}) {
  const [section, setSection] = useState("");
  const heading = useRef(null);
  const previous = useRef(false);
  useEffect(() => {
    if (previous.current || section) heading.current?.focus();
    previous.current = Boolean(section);
  }, [section]);
  return (
    <main className="elderly-area">
      <header className="elderly-brand">
        <img src={import.meta.env.BASE_URL + "por-perto-logo.svg"} alt="" />
        <strong>Por Perto</strong>
      </header>
      <h1 ref={heading} tabIndex={-1}>{section || ("Olá, " + (profile.full_name || "seja bem-vindo"))}</h1>
      {section ? (
        <section key={section} className="elderly-content pp-enter">
          {section === "Meus medicamentos" ? <ElderlyMedications/> : section === "Minhas consultas" ? <ElderlyAppointments/> : section === "Meus familiares" ? <ElderlyCaregivers/> : section === "Meu perfil" ? <><p>Nome: {profile.full_name}</p><p>Telefone: {profile.phone || "Não informado"}</p></> :
            <p>Esta função ainda não está disponível.</p>}
          <button className="elderly-action" type="button" onClick={() => setSection("")}>Voltar ao início</button>
        </section>
      ) : (
        <>
          <p>O que você deseja consultar?</p>
          <nav className="elderly-menu" aria-label="Minha área">
            {sections.map(name => <button className="elderly-action" type="button" key={name} onClick={() => setSection(name)}>{name}</button>)}
          </nav>
          <section className="elderly-content">
            <ElderlySOS/>
          </section>
        </>
      )}
      <section className="elderly-content"><NotificationCenter key={profile.id} elderly/></section>
      <footer className="elderly-session">{sessionActions}</footer>
    </main>
  );
}
