# Etapa 2.5 — Medicamentos e consultas
## Inventário inicial
App.jsx sem interface clínica. BUSINESS_RULES define medicamentos por paciente, dose, forma, instruções e schedules JSONB; consultas por paciente, doutor opcional, data/hora, especialidade, local, observações e estados scheduled/confirmed/completed/cancelled. Não inferir prescrição.
## Plano
- 2.5.1 Revisão clínica e decisões de negócio (em andamento)
- 2.5.2 Medicamentos
- 2.5.3 Horários e frequência
- 2.5.4 Consultas
- 2.5.5 Agenda
- 2.5.6 Segurança e integridade
- 2.5.7 Homologação
## Decisões propostas, não aprovadas
Admin e gestor consultam registros no escopo; doutor responsável gerencia medicamentos; gestor agenda consultas; doutor responsável atualiza estado clínico. Sem exclusão permanente pela interface; desativação de medicamento e cancelamento de consulta preservam histórico. Horários explícitos, fuso definido, sem inferir doses. Validar schema e policies atuais antes de implementar. Não ampliar acesso de familiares/idosos nesta etapa.

### 2.5.1 — Permissões clínicas aprovadas e implementação inicial
Responsável aprovou matriz: admin/gestor leitura medicamentos, doutor responsável cadastro/edição/desativação; todos no escopo agendam/reagendam/confirmam/cancelam consultas, somente doutor responsável registra realização; sem exclusão permanente via cliente. Migration 20261206204641 aplicada: RLS medicamentos, autoria INSERT, identidade imutável UPDATE, bloqueio DELETE ambos, guard status completed. SQL rollback 8 verificações aprovadas gestor/doutor. Pendentes: regressão admin e isolamento, validação doctor_id consulta, transições e concorrência de autorização, interface, horários. Guard também restringe reversão de completed ao doutor; não impede demais edições de consulta concluída. Sem dados permanentes criados.

### 2.5.2 — Interface inicial de medicamentos
MedicationList integrado aos detalhes do paciente nos três painéis. Leitura, filtro ativo/inativo, cadastro, edição e desativação confirmada pelo doutor responsável, retorno de mutação verificado, erro/loading/retry. Sem exclusão, sem alteração de horários existentes, sem inferência de dose. Horários e validação backend adicional na próxima subetapa. Build e homologação pendentes. Sem migration nesta rodada.

### 2.5.3 — Horários diários
Deploy 47700194105 aprovado. Zero medicamentos existentes antes da migration 20261206205330. schedules JSONB array de strings HH:mm únicas, vazio permitido; constraint valida formato e nome não vazio. Oito verificações diretas da função aprovadas; DML autenticado e build novo pendentes. UI adiciona/remove horários explícitos, ordena e valida duplicidade, mostra horários em leitura. Frequência diária apenas, sem inferência, sem lembretes reais, fuso do paciente ainda não definido; não usar para entrega de notificações até definir fuso. Advisor sem novos achados.

### 2.5.4 — Consultas
Deploy horários 47700477705 aprovado. Migration 20261206205501 valida novo vínculo opcional de doutor ativo da ESF do paciente, preserva vínculo histórico inalterado. SQL rollback gestor 3/3 (válido, nulo, externo negado). AppointmentList integrado aos detalhes nos três painéis: agendar, editar/reagendar, confirmar, cancelar, realizar pelo responsável, filtros e erros. UI não edita estados finais; backend ainda não impõe todas transições. Data/hora usa fuso do dispositivo explicitamente, armazena ISO UTC. Lista de doutores limitada aos dados visíveis no painel. Build, DML horários e homologação pendentes. Concorrência de vínculo ainda pendente.

### 2.5.5 — Agenda clínica
Deploy consultas 47700656386 aprovado. ClinicalAgenda integrado ao menu admin e painéis gestor/doutor, consulta RLS sem privilégios extras, filtros hoje/próximas/pendentes/histórico/todas e status, paginação 25, atualização manual, estados de erro/carregamento. Horários no fuso dispositivo. Agenda somente leitura; alterações nos detalhes do paciente. Build e teste REST dos joins pendentes. Sem migration ou dados alterados.

### 2.5.6 — Integridade de estados
Deploy agenda 47700844152 aprovado. Migration 20261206205858 impõe INSERT scheduled, transições scheduled→confirmed/completed/cancelled, confirmed→completed/cancelled, estados finais somente leitura para authenticated; realização exclusiva doutor responsável. SQL rollback doutor 7/7: horários válidos, duplicidade negada, estado inicial inválido negado, confirmação, reversão negada, realização, edição final negada. Advisor sem novos achados. Decisão: estados finais imutáveis via cliente; manutenção privilegiada não abrangida. Pendentes admin, isolamento, concorrência de autorização, REST agenda e homologação.

### 2.5.6 — Regressão administrativa e isolamento
SQL rollback admin 6/6 (medicamento negado, agendar, confirmar, realização negada, cancelar, reabrir negado). Após migration 20261206210036, doutor A1 cria medicamento e consulta temporários; doutor B1 não vê ambos (2/2). Total acumulado 34 verificações. Performance Advisor dois WARN initplan corrigidos, seis INFO índices preservados. Pendentes isolamento intra-ESF, concorrência e REST agenda; sem homologação manual.

### 2.5.6 — Redistribuição clínica
SQL rollback: A1 cria medicamento e consulta temporários; A2 não vê ambos antes da redistribuição; gestor A redistribui paciente a A2; A1 perde leitura de ambos; A2 passa a visualizar ambos preservados. Seis verificações de leitura aprovadas, total acumulado 40. Teste sequencial, não demonstra concorrência nem revogação de dados já carregados no navegador. Pendentes testes de escrita após redistribuição, concorrência, REST e homologação. Sem alteração funcional ou migration nesta rodada.

### 2.5.6 — Revogação de escrita
SQL rollback 6/6: após redistribuição A1→A2, A1 não atualiza nem insere medicamentos ou consultas; A2 atualiza medicamento e conclui consulta preservada. Total acumulado 46 verificações. Teste sequencial, não comprova concorrência. Pendentes concorrência de autorização, REST agenda e homologação. Sem alteração de schema ou frontend.

### 2.5.6 — Bloqueios de autorização clínica
Migration 20261206231917: trigger existente agora bloqueia FOR SHARE paciente, perfil do ator, ESF e vínculo e revalida autorização usando valores bloqueados, incluindo realização e medicamentos. Mantém checagem paciente ativo para manutenção sem JWT. SQL rollback doutor 4/4 operações legítimas, total 50. Security Advisor sem novos achados. Concorrência em sessões independentes ainda não executada; possíveis deadlocks devem ser testados, vínculo do doutor indicado na consulta não é bloqueado por esta alteração. REST e homologação pendentes.

### 2.5.6 — CI concorrência de autorização
Suíte PostgreSQL 15 descartável aplica as duas migrations reais de bloqueio, schema mínimo e auth.uid simulado; 16 cenários de INSERT, duas tabelas, quatro revogações, duas ordens. Sem RLS real, sem UPDATE concorrente, sem dados reais. Resultado CI pendente. REST e homologação pendentes.

### 2.5.6 — Resultado CI e preparação de homologação
CI 47715662266 e deploy 47715662282 aprovados; 16 corridas INSERT, total 66 verificações. Conferidas FKs reais da agenda, explicitadas no select, corrigidas chaves React duplicadas. Roteiro PHASE_2_5_HOMOLOGATION.md criado. REST autenticado e homologação ainda pendentes; UPDATE concorrente e vínculo do doutor indicado permanecem ressalvas. Novo build pendente.

### Encerramento 2.5 e início 2.6
Deploy 47715881354 aprovado. Responsável dispensou homologação manual (21 itens), assumida para continuidade, não executada nem contabilizada. 66 verificações técnicas aprovadas. REST autenticado, UPDATE concorrente, vínculo concorrente do doutor indicado e revisão pré-produção permanecem ressalvas não verificadas. Encerramento administrativo, não autorização de produção. 2.6.1 iniciada com propostas em PHASE_2_6_PLAN.md, aguardando aprovação explícita das regras de acesso. Sem alteração funcional ou de banco.
