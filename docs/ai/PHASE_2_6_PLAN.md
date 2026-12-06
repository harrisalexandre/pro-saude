# Etapa 2.6 — Familiares e cuidadores

## Propostas aguardando aprovação
Identidade individual, sem compartilhamento de contas. Papel caregiver proposto, vínculo por paciente, múltiplos vínculos permitidos. Admin/gestor no escopo inicia convite após autorização documentada do paciente ou representante legítimo; cuidador aceita com identidade verificada; nenhum acesso antes da ativação. Revogação pelo paciente/representante, cuidador ou equipe autorizada, preservando histórico. Acesso mínimo: nome preferido, medicamentos ativos e horários, consultas pertinentes; sem CPF, endereço, notas clínicas ou edição de prescrição. Registro de tomada separado na etapa 2.7; SOS na 2.8. Sem ampliação de grants antes de aprovação. Definir consentimento, representação, retenção e entrega de convite antes de produção.

## Subetapas
- 2.6.1 Regras e inventário
- 2.6.2 Identidade e modelo de vínculos
- 2.6.3 Convite, aceite e revogação
- 2.6.4 Painel do cuidador
- 2.6.5 Acompanhamento e integração clínica
- 2.6.6 Segurança e isolamento
- 2.6.7 Homologação

### 2.6 — Regras aprovadas e fundação
Responsável aprovou papel caregiver, vínculo múltiplo por paciente, convite por admin/gestor no escopo, autorização documentada, aceite verificado, revogação individual, leitura mínima sem CPF/notas e sem edição clínica. Migration 20261206233030 amplia check profiles.role e cria private.caregiver_links com estados pending/active/revoked, timestamps, FKs restrict, índice único parcial para vínculo aberto, RLS sem policies e nenhum grant cliente/service_role. Verificação de catálogo: RLS ativa, grants negados aos três papéis, zero vínculos e zero cuidadores. Advisor novo INFO intencional RLS sem policy; WARN senha vazada preexistente. Nenhuma conta criada, nenhum acesso clínico ampliado. Ainda faltam validação de papel no vínculo, transições, prova de consentimento, convite, APIs restritas, interface e regressão DML. Timestamps não constituem prova de consentimento. Não habilitar cadastro até implementar fluxo completo.
