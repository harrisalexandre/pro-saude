# Relatório final da Fase 2 — Por Perto
## Estado
Implementação demonstrativa e revisão documental concluídas; encerramento administrativo 2.9 e Fase 2 aguardam aprovação explícita. Homologação funcional não concluída. Não autorizado para produção ou dados reais.
## Referência técnica
Branch main; versão funcional de referência d383f92a7a90466acfa5b756723ef08f1d624ad1; workflow 47723950554 concluído com sucesso. Projeto Supabase por-perto-pro-saude (vohmmqexaopbmtgycgdt). Esta rodada não modifica código, banco ou contas.
## Entregas
| Etapa | Estado |
|---|---|
| 2.1 Arquitetura | Encerrada administrativamente |
| 2.2 CRUD administrativo | Encerrada com ressalvas |
| 2.3 ESFs e doutores | Encerrada com ressalvas |
| 2.4 Pacientes | Encerrada com ressalvas |
| 2.5 Medicamentos e consultas | Encerrada com ressalvas |
| 2.6 Familiares e cuidadores | Encerrada para demonstração |
| 2.7 Idoso | Encerrada com ressalvas |
| 2.8 SOS e notificações | Encerrada com ressalvas |
| 2.9 Integração | Revisões e documentação realizadas; aprovação pendente |
## Evidências e limites
Último deploy funcional verde. Revisão anterior verificou 13 tabelas com RLS e sem SELECT anon, seis privadas sem SELECT/INSERT authenticated e 16 RPCs com invoker público e grants esperados. São evidências de catálogo, não testes de isolamento completos. Advisor anterior: seis INFO esperados e um WARN de proteção de senhas comprometidas. Não houve nova auditoria nesta rodada.
141 entradas de roteiros pendentes ou anteriormente dispensadas (possíveis sobreposições), conforme PHASE_2_9_PLAN.md. Não contabilizar dispensas como aprovação. DEMO_RUNBOOK.md preparado, não executado; contas e dados fictícios ainda precisam ser preparados e verificados.
SOS interno sem chamada automática ou garantia de atendimento. Notificações sob demanda, sem push/cron; estados intermediários podem não ser capturados. Formulário de consultas usa fuso do dispositivo, exibição em Brasília; testes de fuso e acessibilidade pendentes.
## Prioridades propostas após demonstração
P0: executar roteiro com dados fictícios, login/troca de conta, isolamento entre ESFs/pacientes, revogação, tomada e SOS completo; corrigir regressões antes de qualquer piloto.
P1: retomar pendências da Fase 1 (MFA, SMTP, senhas comprometidas, sessões, concorrência, auditoria, privacidade e retenção); validar acessibilidade e fuso; definir critérios de produção.
P2: avaliar entrega confiável de notificações e integrações externas somente após decisão de produto, consentimento e revisão de segurança.
Nenhuma nova fase autorizada por este documento. Aprovação administrativa não substitui homologação.


## Aprovação administrativa da Fase 2
Responsável aprovou explicitamente o encerramento administrativo da Etapa 2.9 e da Fase 2 com as ressalvas do relatório final. Homologação funcional, preparação prática da demonstração e pendências de segurança permanecem abertas. Nenhuma autorização para produção ou dados reais. Próximo: execução do DEMO_RUNBOOK.md; nenhuma nova fase iniciada.
