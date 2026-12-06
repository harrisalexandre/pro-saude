# Matriz RLS — Persona × Tabela × Operação

**Data:** 28/09/2026  
**Escopo:** contrato de autorização vigente após a validação dos pontos 1, 2 e 3 da Etapa 2.

## Legenda
- **A** = permitido
- **—** = não permitido por RLS
- **D** = permitido por condição de vínculo/escopo
- **F** = operação administrativa feita por Edge Function

> Esta matriz registra o comportamento técnico que foi decidido como válido neste momento. Permissões podem ser ampliadas ou restringidas futuramente por decisão explícita.

## Matriz principal
| Persona | Tabela | SELECT | INSERT | UPDATE | DELETE |
|---|---|---:|---:|---:|---:|
| Admin | profiles | A | F | A | F |
| Admin | esfs | A | A | A | A |
| Admin | esf_members | A | A | A | A |
| Admin | patients | A | A | A | A |
| Admin | medications | A | A | A | A |
| Admin | appointments | A | A | A | A |
| Gestor ESF | profiles | próprio | — | próprio | — |
| Gestor ESF | esfs | D | — | D | — |
| Gestor ESF | esf_members | D | — | — | — |
| Gestor ESF | patients | D — todos da própria ESF | D | D | — |
| Gestor ESF | medications | D — pacientes da própria ESF | D | D | D |
| Gestor ESF | appointments | D — pacientes da própria ESF | D | D | D |
| Doutor | profiles | próprio | — | próprio | — |
| Doutor | esfs | D | — | — | — |
| Doutor | esf_members | próprio | — | — | — |
| Doutor | patients | D — somente atribuídos | D | D — somente atribuídos | — |
| Doutor | medications | D — pacientes atribuídos | D | D | D |
| Doutor | appointments | D — pacientes atribuídos | D | D | D |

## Regras validadas

### 1. Doutor vê somente pacientes atribuídos a ele
O acesso do doutor a patients passa a depender de patients.doctor_id = auth.uid(). Ser membro da mesma ESF, por si só, não concede acesso aos pacientes.

O mesmo escopo se propaga para medications e appointments, pois essas tabelas usam can_access_patient().

### 2. Gestor e doutor não excluem pacientes
A exclusão de patients fica reservada ao admin. Não existe mais policy de DELETE para gestor ou doutor.

Isso trata a exclusão do registro de paciente no domínio. Não confundir com exclusão de uma conta do Supabase Auth, que permanece em fluxo administrativo próprio.

### 3. Gestor pode reatribuir pacientes dentro da própria ESF
O gestor pode alterar doctor_id de pacientes da própria ESF, desde que o novo doutor:
- tenha perfil doctor;
- esteja ativo;
- seja membro da mesma ESF com papel doctor.

O doutor pode atualizar o paciente que já está atribuído a ele, mas não pode transferi-lo para outro doutor.

A alteração de esf_id também continua limitada ao escopo permitido pelo RLS; não foi criada uma permissão para mover pacientes entre ESFs.

## Decisões temporárias
Estas regras são o contrato vigente por enquanto e podem ser revistas posteriormente:
- doutor não enxerga todos os pacientes da ESF;
- gestor não exclui pacientes;
- doutor não exclui pacientes;
- gestor pode reatribuir dentro da própria ESF.

## Impactos nas features
- **Lista de pacientes do doutor:** deve mostrar apenas pacientes atribuídos ao usuário.
- **Detalhes de paciente:** devem respeitar o mesmo escopo.
- **Medicamentos e consultas:** continuam derivados do acesso ao paciente; doutor perde acesso indireto a registros de pacientes não atribuídos.
- **Cadastro/edição de paciente:** reatribuição para outro doutor é operação de gestor/admin e deve refletir essa regra na UI, sem depender dela para segurança.
- **Exclusão de paciente:** botões/ações para gestor e doutor devem ser removidos ou bloqueados; o backend continua sendo a barreira definitiva.

## Próxima etapa
Etapa 3 — testes de isolamento RLS:
1. Admin atravessa todos os escopos.
2. Gestor ESF A não acessa dados da ESF B.
3. Doutor A não acessa paciente atribuído a Doutor B.
4. Gestor A consegue reatribuir paciente dentro da ESF A.
5. Gestor/doutor não conseguem excluir paciente.
6. Usuário autenticado sem vínculo não acessa dados de domínio.
7. Anônimo não acessa dados de saúde.
8. Operações administrativas de Auth permanecem nas Edge Functions.
### 06/12/2026 — Fase 1.4, bloco 2

SEG-002/003/004: migrations 20261206162947_phase_1_4_patient_esf_scope e 20261206163007_phase_1_4_patient_insert_returning aplicadas. Validação de doutor ativo e vínculo na criação/edição inclusive admin; created_by autenticado no INSERT; proteção de escopo para não-admin; UPDATE ESF somente admin/gestor. SELECT de pacientes usa dados da linha para suportar INSERT RETURNING. Doutor pode criar para si na própria ESF, não editar ESF. 20 cenários SQL com rollback passaram após correção de INSERT RETURNING. Pendentes SEG-005/008, regressão integrada, HTTP/UI/build. Fase 1.5 não iniciada.

### 06/12/2026 — Fase 1.4, bloco 3

SEG-005/008: migration 20261206163630_phase_1_4_private_helpers_policy_consolidation aplicada. Helpers can_access_esf/patient movidos para private, search_path vazio, validação de perfil ativo e papel/vínculo; dependências RLS preservadas. Políticas redundantes consolidadas, 22 políticas públicas restantes. Testes SQL transacionais: isolamento das seis personas em patients/medications/appointments, CRUD clínico próprio, bloqueio de INSERT alheio, reatribuição e revogação de acesso indireto, doutor inativo bloqueado. Security Advisor: apenas proteção de senha vazada pendente (fase 1.6). Performance Advisor sem alerta de políticas sobrepostas; quatro FKs sem índice e três índices sem uso registrados, não alterados. Pendentes homologação geral, HTTP/UI/build. Fase 1.5 não iniciada.

### Homologação ESF — segundo ajuste de sessão
Usuário confirmou painel Gestor A visível, mas relatou loading ao alternar guias. Deploy 47679953204 aprovado. Removida inicialização concorrente getSession/onAuthStateChange; INITIAL_SESSION como fonte inicial, eventos TOKEN_REFRESHED/USER_UPDATED não remontam painel, deduplicação por identidade e cancelamento de callback pendente. Troca de identidade limpa perfil anterior. Edição de doutores por gestor não autorizada; menu lateral ESF originalmente sem navegação, preservado. Matriz: gestor pode ler perfis de doutores vinculados à própria ESF desde migration 20261206173418, sem UPDATE adicional. Reteste navegador pendente; não confirmado se relato ocorreu com bundle atualizado.

### 2.2.4 — Auditoria de mutações
Migration 20261206185620 aplicada; activity_log com RLS, SELECT apenas admin ativo, sem escrita cliente/service_role, trigger privado registra profiles/esfs/patients/esf_members, metadados mínimos, sem snapshots. Actor auth.uid() nulo em operações de serviço; não atribuir por suposição. UI últimas 100 operações, erro e vazio explícitos. SQL rollback aprovado para status, autoria, bloqueio insert/delete e leitura gestor. Advisor sem novos achados. Sem retroatividade, sem auditoria de leitura ou Auth, atribuição de Edge Functions e retenção pendentes. Deploy anterior 47688040704 aprovado; novo build pendente.

### 2.3.1 — Status ESF
Migrations 20261206191626 e 20261206191807 aplicadas e versionadas. Helpers verificam ESF ativa para gestor/doutor e atribuição de paciente; admin preserva leitura. Guard protege status e campos administrativos contra gestor; DELETE ESF revogado de authenticated. Policies de escrita de medicamentos/consultas exigem ESF ativa inclusive admin. UI admin confirma desativação/reativação e verifica retorno. SQL rollback: 9/9 regressão inicial e 7/7 autorização clínica, isolamento A/B e reativação. Sem alteração permanente de cadastros. Build e homologação manual pendentes. Ainda revisar concorrência, vínculos diretos e exclusão de pacientes na etapa de integração; não declarar proteção universal. Ressalvas 2.2 mantidas.

### 2.3.2 — Doutores
Edição nome/telefone no admin e gestor, filtros status/ESF, detalhes e status no admin. Migration 20261206193633 permite UPDATE de doutor da própria ESF ativa; guard existente protege campos administrativos. SQL rollback 4/4: edição própria, isolamento, status e role bloqueados. Build e homologação pendentes; transferência na 2.3.3.

### 2.3.3 — Transferência
Migrations 20261206195844 e 20261206200057 aplicadas e versionadas: índice único de doutor, FK composta paciente/vínculo, trigger de identidade e destino ativo. Admin transfere via UPDATE único com origem esperada; UI bloqueia doutor com pacientes. SQL rollback confirmou transferência sem pacientes e bloqueio com pacientes (2/2). Auditoria existente registra destino; origem explícita, testes concorrentes, build e homologação ainda pendentes.

### 2.3.3 — Auditoria de transferência
Migration 20261206200257 aplicada e versionada. Histórico administrativo exibe origem e destino por nome (fallback UUID). SQL rollback confirmou gestor sem UPDATE, destino inativo bloqueado e auditoria com ator/origem/destino (3/3; acumulado transferência 5/5). Deploy anterior 47695040870 aprovado. Novo build, concorrência específica e homologação manual pendentes. Histórico anterior não retroativo.

### 2.3.5 — Regressão e otimização
Migration 20261206201120 aplicada e versionada: cinco índices FK e consolidação de quatro políticas profiles em duas, mantendo predicados. Regressão rollback gestor: leitura própria 1, externa 0, edição própria 1, status bloqueado (4/4). Redistribuição efetiva anterior 3/3, total acumulado 37/37 verificações. Performance Advisor sem warnings ou FKs sem índice; seis índices ainda sem uso, preservados. Security Advisor anterior sem erros, proteção de senha vazada pendente e rate limit privado intencional. Preservação clínica com registros não vazios, concorrência e homologação ainda pendentes.

### 2.4.4 — Status e permissões de pacientes
Deploy 47697830419 aprovado. Migration 20261206203030 aplicada e versionada: revoga DELETE de pacientes para anon/authenticated/public, remove política DELETE, restringe INSERT/UPDATE a admin/gestor autorizado, exige paciente ativo para escrita clínica. SELECT preservado. Verificação de grants e ausência de política DELETE aprovada. Frontend substitui exclusão por desativação/reativação confirmada, também disponível ao gestor. Sem alteração de registros. Ressalva: política de atribuição existente exige ESF e doutor ativos para atualização, inclusive mudança de status; tratar casos de vínculo inativo na próxima rodada. Regressão DML, concorrência e build pendentes.
