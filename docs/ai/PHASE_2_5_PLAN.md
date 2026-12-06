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
