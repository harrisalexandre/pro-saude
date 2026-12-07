# Fase 2.9 — Integração e homologação geral
Escopo: demonstração com dados fictícios. Encerramento administrativo 2.8 aprovado; não equivale a homologação.
## Inventário
| Papel | Fluxos implementados para revisão |
|---|---|
| admin | ESFs, doutores, pacientes, contas de cuidadores e idosos, vínculos, consultas |
| esf | Doutores e pacientes no escopo, vínculos, consultas |
| doctor | Pacientes atribuídos, medicamentos, consultas |
| caregiver | Convites, vínculos, leitura clínica mínima, SOS, notificações |
| elderly | Medicamentos e tomada, consultas, familiares, SOS, notificações |
## Fila de homologação
- 2.2: 32 cenários manuais dispensados anteriormente.
- 2.3: 30 cenários manuais dispensados anteriormente.
- 2.4: 20 cenários manuais dispensados anteriormente.
- 2.5: 21 cenários manuais dispensados anteriormente.
- 2.6: 10 passos pendentes em PHASE_2_6_HOMOLOGATION.md.
- 2.7: 13 cenários pendentes em PHASE_2_7_HOMOLOGATION.md.
- 2.8: 15 cenários pendentes em PHASE_2_8_HOMOLOGATION.md.
Os números são entradas de roteiros, não testes únicos; podem sobrepor-se. Não contabilizar dispensas como aprovação. Priorizar login/troca de conta, isolamento entre ESFs/pacientes, prescrição e tomada, vínculo e SOS completo.
## Sequência
1. Inventário e fila — registrado.
2. Revisão estática dos cinco papéis — realizada; teste funcional pendente.
3. Revisão administrativa.
4. Revisão clínica.
5. Revisão idoso/cuidador.
6. Permissões e isolamento.
7. Acessibilidade e consistência.
8. Ambiente demonstrativo.
9. Documentação e fechamento mediante aprovação.
## Evidência inicial
Deploy 47722962263 aprovado. App contém cinco rotas e fallback restrito. Guard exige perfil ativo explícito; Shell cuidador com key por perfil. Novo build e testes de sessão pendentes.
## Limites
Sem dados reais, push, garantia de atendimento, ou autorização de produção. Pendências de segurança da Fase 1 permanecem.


### 2.9.3–2.9.4 — Revisão administrativa e clínica
Deploy 47723235061 aprovado. Revisão estática App, contrato staff.ts, MedicationList, AppointmentList e ClinicalAgenda. Cadastro admin/ESF exige ok:true e user.id antes de anunciar sucesso; escrita clínica exige perfil e paciente explicitamente ativos, criação desabilitada quando há erro de consulta (atualizar para recuperar). Sem alteração de regras clínicas, schema ou dados. Agenda mantém fuso do dispositivo, enquanto idoso usa Brasília; divergência documentada para revisão de consistência. Testes funcionais e novo build pendentes. Próximo: idoso/cuidador e isolamento.


### 2.9.5–2.9.6 — Idoso, cuidador e isolamento
Deploy 47723389447 aprovado. Revisão estática de CaregiverPanel, CaregiverClinical, ElderlyMedications e SOSPanel. Aceitação/revogação exige retorno UUID do vínculo conforme contrato manage_caregiver_link; falha de vínculo não exibe estado vazio ou painel clínico. Medicamentos do idoso atualizam ao retornar à aba. Catálogo Supabase: 13 tabelas public/private com RLS e sem SELECT anon; seis privadas sem SELECT/INSERT authenticated; 16 RPCs de idoso/cuidador/notificações/vínculos com invoker público, anon negado e authenticated permitido. Revisadas policies públicas e funções can_read_patient_row, can_access_patient, can_manage_medication, manage_caregiver_link. Sem alteração de banco. Isolamento funcional entre contas, concorrência e novo build pendentes; não equivale a auditoria integral. Próximo: acessibilidade e ambiente demonstrativo.


### 2.9.7–2.9.8 — Consistência e preparação demonstrativa
Deploy 47723747478 aprovado. CSS idoso: quebra de texto, espaçamento, padding responsivo e marca flexível. Consultas nos três componentes clínicos/cuidador exibidas em Brasília; filtro Hoje da agenda usa data de Brasília (UTC-03 atual). Formulário mantém entrada no fuso do dispositivo com aviso explícito para preservar contrato de gravação. Roteiro DEMO_RUNBOOK.md criado; nenhuma conta ou dado criado. Testes visuais, de fuso, execução do roteiro e novo build pendentes. Próximo: fechamento mediante aprovação.


### 2.9.9 — Consolidação final
Deploy funcional 47723950554 confirmado success para d383f92. Relatório PHASE_2_FINAL_REPORT.md criado. Nove atividades de revisão/planejamento da 2.9 registradas; fechamento administrativo da 2.9/Fase 2 aguarda aprovação explícita. 141 entradas de roteiros pendentes ou dispensadas (com sobreposições); preparação real da demonstração e homologação pendentes. Sem alteração de código, banco ou contas. Próximo: aprovação e execução do DEMO_RUNBOOK.md com dados fictícios; nenhuma nova fase iniciada.


## Aprovação administrativa da Fase 2
Responsável aprovou explicitamente o encerramento administrativo da Etapa 2.9 e da Fase 2 com as ressalvas do relatório final. Homologação funcional, preparação prática da demonstração e pendências de segurança permanecem abertas. Nenhuma autorização para produção ou dados reais. Próximo: execução do DEMO_RUNBOOK.md; nenhuma nova fase iniciada.
