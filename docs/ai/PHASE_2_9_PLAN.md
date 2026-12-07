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
