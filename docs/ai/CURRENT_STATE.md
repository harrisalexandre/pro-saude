# Por Perto — Estado Atual

**Atualizado em:** 09/11/2026  
**Branch canônica:** main  
**Produto:** ProSaúde / Por Perto  
**Backend:** Supabase  
**Status:** 🟡 **BASE FUNCIONAL EM CONSOLIDAÇÃO**

## 1. Estado do produto

A base atual cobre:

**Landing → Login → Sessão → Perfil → Admin / ESF / Doutor**

O domínio está preparado para:

**Paciente → Medicamentos → Consultas → Experiência do idoso → SOS Familiar**

Autenticação e banco funcionando não significam produto pronto para operação real.

## 2. Consolidado

### Entrada e autenticação
- Landing pública.
- CTA para área autenticada.
- Supabase Auth.
- Sessão persistente.
- Perfil operacional após login.
- Mensagem genérica para credenciais inválidas.
- E-mail normalizado.
- Lockout local após 5 tentativas inválidas por 15 minutos.
- Retorno da tela de login para a landing preservado.

O lockout em LocalStorage é complementar e não substitui rate limiting server-side/CAPTCHA.

### Administração
- Painel Admin.
- Listagem de ESFs, doutores e pacientes.
- Criação de ESF + acesso.
- Criação de doutor vinculada à ESF.
- Criação de paciente.

### Domínio
- profiles
- esfs
- esf_members
- patients
- medications
- appointments

### Edge Functions
- manage-staff-user: fluxo atual para criação de ESF/doutor com validação e tentativa de rollback.
- admin-create-doctor: fluxo alternativo/legado; não evoluir sem decisão explícita.

## 3. Segurança

### Auditoria estrutural — 28/09/2026
- Etapa 1 concluída: schema, RLS, policies, funções e Edge Functions levantados.
- Seis tabelas públicas auditadas com RLS habilitado.
- Foram identificadas 16 ocorrências de policies permissivas sobrepostas pelo Security/Performance Advisor.
- O modelo usa is_admin, can_access_esf e can_access_patient como funções centrais de autorização.

### Matriz de autorização — 28/09/2026
- Etapa 2 concluída.
- Contrato validado:
  - doutor enxerga somente pacientes atribuídos a ele;
  - gestor e doutor não excluem pacientes;
  - gestor pode reatribuir paciente para outro doutor da própria ESF.
- RLS ajustado para refletir essas três decisões.
- can_access_patient() agora trata gestor por vínculo de manager e doutor por patients.doctor_id.
- Reatribuição de paciente exige novo doutor ativo, com perfil doctor e vínculo doctor na mesma ESF.
- Exclusão de paciente permanece somente para admin.

### Etapa 3 — testes de isolamento RLS — 28/09/2026
- Validados cenários com sessão `authenticated`, gestor, admin e anônimo.
- Confirmado que gestor acessa somente sua ESF e não exclui pacientes.
- Confirmado que anônimo não acessa pacientes.
- Encontrada e corrigida recursão de RLS em `can_access_patient()`.
- Teste Doutor A × Doutor B e reatribuição completa permanecem pendentes por ausência de contas Auth de homologação.
- Relatório: `docs/ai/RLS_ISOLATION_TESTS.md`.

### Pendente
- teste real Doutor A × Doutor B;
- teste real de reatribuição gestor → doutor;
- acesso direto via API;
- grants e Edge Functions;
- isolamento ESF → pacientes;
- isolamento doutor → pacientes;
- INSERT/UPDATE/DELETE por papel;
- acesso direto via API;
- recuperação segura de senha;
- rate limiting/CAPTCHA;
- E2E por persona;
- auditoria/governança/LGPD.

## 4. Funcionalidades em fila

1. Fechar auditoria RLS/isolamento por persona.
2. Validar recuperação de senha e login ponta a ponta (SMTP/redirects/deploy).
3. CRUD completo de pacientes.
4. Medicamentos reais e sincronizados.
5. Consultas reais.
6. Definir família/cuidador.
7. SOS real.
8. Experiência idoso consumindo Supabase.
9. Notificações.
10. WhatsApp, se permanecer no escopo.
11. Auditoria/governança/LGPD.

## 5. Critério de pronto

Feature crítica só é concluída quando houver implementação, validação técnica, backend/RLS quando aplicável, validação da persona, estados loading/erro/vazio, fluxo principal e regressão relacionada.

> Build verde sozinho não prova Auth, RLS, UX ou integração.

## 6. Próxima sequência

1. Criar/usar fixtures Auth de homologação e concluir os cenários Doutor A × Doutor B.
2. Fechar CRUD de pacientes respeitando o novo contrato.
3. Definir e implementar fluxos reais de medicamentos e consultas.
4. Definir família/cuidador e SOS antes de integrar notificações/WhatsApp.
## 09/11/2026 — Refinamento CRUD administrativo (validação parcial)

- Implementados no frontend: edição de ESF, criação/edição/exclusão de paciente por admin, criação/edição de paciente por gestor ESF; exclusão de paciente permanece restrita ao admin conforme policies atuais.
- Listagens de admin/ESF agora diferenciam carregamento, erro e vazio; admin lista doutores e pacientes individualmente.
- Validação de vínculo doutor/ESF adicionada no fluxo de gravação de pacientes; campos opcionais vazios são normalizados para null.
- Policies atuais verificadas via leitura SQL: DELETE patients apenas admin; UPDATE patients admin/gestor sob condições; UPDATE esfs admin ou membro com acesso.
- **Ainda pendente:** teste de build/CI, teste autenticado E2E por persona, revisão de Edge Function e fluxo de edição/desativação de doutores e gestão de contas Auth. Nenhuma operação destrutiva foi executada no banco de produção.
- **Atenção:** a validação de vínculo doutor/ESF no frontend não substitui uma restrição no backend para operações administrativas; revisar enforcement no banco antes de considerar CRUD plenamente validado.

- 30/11/2026: painel admin reorganizado com navegação, dashboard derivado de registros existentes, pesquisa, equipe e tema local por usuário. Histórico limitado a cadastros existentes; auditoria completa, edição de perfil, notificações e testes build/E2E pendentes. Sem mudanças de schema ou RLS.

## 06/12/2026 — Fase 1.3 (implementada, validação parcial)

- SEG-001/009: migration `20261206150600_phase_1_3_profile_guard_and_grants` aplicada. Trigger protege identidade e campos administrativos; grants anônimos e TRUNCATE/TRIGGER/REFERENCES autenticados removidos nas seis tabelas; INSERT/DELETE de profiles autenticado removidos. RLS e UPDATE administrativo legítimo preservados.
- SEG-015: manage-staff-user v3 ativa, JWT habilitado, rollback limitado à ESF criada pela própria operação e erros de limpeza verificados. Código versionado no repositório.
- Validação: catálogo de privilégios e trigger conferidos; transação SQL com rollback testou atualização pessoal, bloqueio de role/active para usuário comum e atualização administrativa. Deploy e fonte v3 conferidos.
- Pendente: teste HTTP/E2E de cadastro e falha induzida em homologação, build e regressão por persona. Advisor ainda aponta RPCs SECURITY DEFINER can_access_esf/can_access_patient e proteção de senhas vazadas desabilitada; não alterados nesta etapa para evitar ampliação de escopo.
- Fase 1.4 não iniciada.

### 06/12/2026 — Validação complementar Fase 1.3

- SQL transacional com rollback: gestor ESF pode atualizar nome/telefone; role, active e created_at protegidos; atualização de perfil alheio bloqueada; admin pode alterar active. Seis tabelas com RLS ativo, nenhum privilégio de tabela anon ou TRUNCATE/REFERENCES/TRIGGER authenticated; CRUD service_role preservado.
- Edge Function v3: fonte implantada idêntica ao GitHub, JWT ativo. Cinco testes isolados do modelo de compensação passaram (falha de ESF/doutor, falha após criação de ESF, erro retornado e exceção na limpeza); não equivalem a executar a função real ou HTTP E2E.
- Bloqueios: sem perfis doctor cadastrados; sem credenciais de homologação para HTTP autenticado; clone local falhou por DNS, build não executado. Fase 1.3 implementada, validação E2E ainda pendente. Fase 1.4 não iniciada.

### 06/12/2026 — Homologação RLS e correção de reatribuição

- Seis contas de teste e duas ESFs HOMOL-A/B configuradas. Teste inicial falhou na reatribuição legítima: gestor lê vínculo, mas RLS de profiles oculta o doutor.
- Migration 20261206162134_fix_manager_patient_reassignment_rls aplicada: helper privado SECURITY DEFINER com search_path vazio, autorização por vínculo do gestor e doutor ativo da mesma ESF, EXECUTE apenas authenticated entre papéis de API. Sem ampliação de leitura de profiles.
- Reexecução SQL com claims simuladas e rollback: 20 cenários aprovados, incluindo isolamento das seis personas, edição própria, bloqueios de edição/exclusão/reatribuição indevidas, reatribuição legítima, perda/ganho de acesso, exclusão admin, rejeição de doutor inativo e não-doutor, remoção de vínculo e preservação da privacidade de profiles. Zero pacientes transitórios restantes; doutor ativo restaurado. Advisor sem novos alertas.
- Pendentes: login e HTTP E2E da Edge Function com credenciais sob controle do usuário, build/CI e regressão de interface. Fase 1.4 não iniciada.

### 06/12/2026 — Fase 1.4, bloco 2

SEG-002/003/004: migrations 20261206162947_phase_1_4_patient_esf_scope e 20261206163007_phase_1_4_patient_insert_returning aplicadas. Validação de doutor ativo e vínculo na criação/edição inclusive admin; created_by autenticado no INSERT; proteção de escopo para não-admin; UPDATE ESF somente admin/gestor. SELECT de pacientes usa dados da linha para suportar INSERT RETURNING. Doutor pode criar para si na própria ESF, não editar ESF. 20 cenários SQL com rollback passaram após correção de INSERT RETURNING. Pendentes SEG-005/008, regressão integrada, HTTP/UI/build. Fase 1.5 não iniciada.

### 06/12/2026 — Fase 1.4, bloco 3

SEG-005/008: migration 20261206163630_phase_1_4_private_helpers_policy_consolidation aplicada. Helpers can_access_esf/patient movidos para private, search_path vazio, validação de perfil ativo e papel/vínculo; dependências RLS preservadas. Políticas redundantes consolidadas, 22 políticas públicas restantes. Testes SQL transacionais: isolamento das seis personas em patients/medications/appointments, CRUD clínico próprio, bloqueio de INSERT alheio, reatribuição e revogação de acesso indireto, doutor inativo bloqueado. Security Advisor: apenas proteção de senha vazada pendente (fase 1.6). Performance Advisor sem alerta de políticas sobrepostas; quatro FKs sem índice e três índices sem uso registrados, não alterados. Pendentes homologação geral, HTTP/UI/build. Fase 1.5 não iniciada.

### 06/12/2026 — Fase 1.4, homologação final SQL

Regressão transacional aprovada: RLS ativo e grants restritos nas seis tabelas; helpers públicos ausentes; atualização pessoal permitida, escalonamento e alteração de active bloqueados; criação e reatribuição legítimas, bloqueio de vínculo externo, revogação de acesso do doutor anterior, bloqueio de edição ESF por doutor, gestor inativo sem acesso clínico/ESF ou criação de paciente, exclusão admin permitida. Consulta posterior: zero pacientes transitórios e zero vínculos de doutor incompatíveis com ESF/papel. Cadastro normal da Edge Function confirmado pelo usuário. Cinco achados da fase 1.4 implementados e homologados no banco; HTTP/UI/build e rollback HTTP induzido ainda pendentes para validação geral. Fase 1.5 não iniciada.

### 06/12/2026 — Fase 1.5, bloco 2

Edge Functions: validação de método, bearer, JSON, tipos, limites, e-mail, senha, UUID e ESF ativa antes de criar Auth; erros internos não retornados; autorização ativa e vínculo preservados; rollback da fase 1.3 mantido. Endpoint legado mantido exclusivamente admin, força kind doctor e exige ESF, usa mesmo código do principal. JWT habilitado. Deploy realizado; testes HTTP autenticados e regressão pendentes. Fase 1.6 não iniciada.

### 06/12/2026 — Fase 1.5, bloco 3

Homologação simulada do código recuperado do deploy manage-staff-user v4: 34/34 cenários aprovados, com dependências Auth/Postgres/Response simuladas e remoção das anotações TypeScript para execução JS. Cobertura: OPTIONS/GET, token ausente/inválido, perfil inativo, doutor e gestor no legado bloqueados, JSON/tipos/campos inválidos, ESF inválida/inativa/ausente, gestor fora da ESF, falhas de consulta, quatro cadastros legítimos, falhas de Auth/perfil/vínculo/ESF, rollback de nova ESF e falha de limpeza. Verificadas ausência de criação antes de validações, chamadas de limpeza esperadas e não exposição de mensagem interna simulada. Não é teste HTTP real nem typecheck Deno. Tentativa HTTP bloqueada por DNS no ambiente de execução; sem sessões autenticadas de homologação. Pendentes cadastro real nas novas versões, regressão HTTP e build; fase 1.5 implementada e validada em simulação, não integralmente homologada. Fase 1.6 não iniciada.

### Fase 1.6 — Política de novas senhas

Mínimo de 8 caracteres nos formulários de cadastro ESF/doutor e recuperação, e nas duas Edge Functions. Login e senhas existentes preservados. Usuário confirmou alterações parciais no painel sem especificar valores finais; não presumir configurações. Dependências, rate limiting administrativo e homologação real pendentes.

### Fase 1.6 — Limite de cadastro administrativo

Contador atômico por usuário em janela fixa de cinco minutos (20 tentativas), compartilhado entre endpoints, após autenticação e papel, antes de JSON e criação Auth. RPC security invoker exclusiva service_role, tabela privada com RLS. HTTP 429 e Retry-After 300; falha de contador retorna 503 sem cadastro. Teste SQL transacional aprovou 20 permissões, bloqueio da 21ª, isolamento, reinício e grants. HTTP real e concorrência não testados. Sem alterações no painel. Dependências pendentes.

### Fase 1.6 — SEG-013: auditoria CI

Workflow dependency-audit.yml publicado em main (852f5d85fbeee388a1dbc2435a894207dbf082cc), Node 22, permissões contents:read, geração de lockfile quando ausente, npm ci --ignore-scripts, npm audit e npm run check, artefatos por sete dias. Consulta de runs inicialmente vazia; execução, lockfile versionado, diagnóstico e build ainda não confirmados. Nenhuma versão de dependência alterada. Fase 1.6 em andamento.

### Fase 1.6 — Resultado inicial SEG-013

Run 47677438460 aprovado: npm ci, npm audit e build Vite 8.4.1 (2015 módulos). Artefato 15999835189 inspecionado: zero vulnerabilidades em todas as severidades, 60 dependências contabilizadas. Bundle JS 608,62 kB (aviso de tamanho, não falha). Lockfile gerado mas ainda não versionado; workflow passa a exportar JSON do lockfile nos logs para transferência verificável pelo conector. Sem mudança nas versões declaradas. Pendente versionamento e nova validação.

### Fase 1.6 — Lockfile e versões fixas

Run 47677637298 concluído com sucesso (auditoria no limiar high e build); deploy Pages 47677637301 aprovado. Lockfile recuperado integralmente dos logs JSON, versões diretas fixadas exatamente nas versões resolvidas e metadados raiz sincronizados. CI passa a exigir npm ci sem gerar lockfile. Nova execução pendente; testes HTTP reais e configurações finais do painel não confirmados.

### 06/12/2026 — Encerramento técnico da Fase 1.6 (homologação parcial)

SEG-006: mínimo de oito caracteres para novas senhas implementado no cadastro; proteção de senhas vazadas permanece desabilitada (Advisor), valores finais do painel não confirmados individualmente. SEG-007: limite administrativo compartilhado de 20 tentativas por usuário em cinco minutos; regressão SQL com rollback aprovada (20 permissões, 21ª bloqueada, isolamento, reinício e grants). manage-staff-user v6 e admin-create-doctor v5, JWT ativo, quatro arquivos idênticos ao GitHub. Advisor: INFO RLS sem policy na tabela privada intencional; WARN senhas vazadas. SEG-013: sete versões diretas fixadas, lockfile v3 com 61 entradas incluindo raiz, npm ci, audit no limiar high e build aprovados no run 47677826502; deploy Pages 47677826398 aprovado. Não inferir zero vulnerabilidades de todas as severidades apenas pelo exit code do audit. Pendências: HTTP autenticado, concorrência real, regressão de interface, confirmação das configurações Auth e proteção de senhas vazadas antes de uso real. Fase 1.6 encerrada quanto à implementação técnica possível, não homologada integralmente; Fase 1.7 não iniciada.

### 06/12/2026 — Fase 1.7

Regressão integrada SQL aprovada com rollback: seis personas, duas ESFs, pacientes/medicamentos/consultas, reatribuição e revogação de acesso; RLS/grants conferidos. Relatório e roteiro em docs/ai/SECURITY_VALIDATION_PHASE_1_7.md. Homologação HTTP/UI, Auth e definição original SEG-014 pendentes. Não declarar produção pronta.

### Homologação administrativa — 06/12/2026
Usuário confirmou 8/10 testes; cadastro de doutor e senha curta não executados por ausência do botão na aba Doutores. Restaurado botão, formulário com ESF ativa obrigatória e envio via manage-staff-user kind doctor; preservadas validações backend e demais fluxos. Build/deploy e reteste manual pendentes.

### Homologação administrativa — reteste
Usuário confirmou cadastro de doutor e bloqueio de senha de sete caracteres após correção d05f4fbcc7e43dc210311f914937c931361f03c2. Bloco administrativo 10/10 aprovado por relato do usuário; bloqueio na interface não prova rejeição HTTP direta. Próximo bloco: gestores ESF A/B.

### Homologação ESF — correções
Relato de recarga ao trocar guia e tela branca. Auth deduplicado por identidade, callback diferido, estado reiniciado na troca de conta; proteção de renderização e erro explícito de perfil ausente. SQL confirmou vínculos sem perfis visíveis ao gestor; migration 20261206173418 permite leitura somente dos doutores da própria ESF por gestor ativo. Regressão SQL A/B/doutor aprovada, sem ampliar escrita. Build e reteste navegador pendentes.

### Homologação ESF — segundo ajuste de sessão
Usuário confirmou painel Gestor A visível, mas relatou loading ao alternar guias. Deploy 47679953204 aprovado. Removida inicialização concorrente getSession/onAuthStateChange; INITIAL_SESSION como fonte inicial, eventos TOKEN_REFRESHED/USER_UPDATED não remontam painel, deduplicação por identidade e cancelamento de callback pendente. Troca de identidade limpa perfil anterior. Edição de doutores por gestor não autorizada; menu lateral ESF originalmente sem navegação, preservado. Matriz: gestor pode ler perfis de doutores vinculados à própria ESF desde migration 20261206173418, sem UPDATE adicional. Reteste navegador pendente; não confirmado se relato ocorreu com bundle atualizado.

### Correção de regressão de renderização
Identificada expressão profile.full_(name...) introduzida por substituição anterior em Shell; corrigida para profile.full_name com fallback e Row protegido contra nome ausente. Error boundary passa a oferecer logout local via Supabase e retorno ao login, com erro explícito em falha. Build anterior aprovado mas não detectou erro runtime. Novo deploy e reteste pendentes.

### Reteste de interface e sessão
Usuário confirmou funcionamento após commit b376fb1ef55f67a62ab3f6420453a144e34aa3f9. Retomada homologação gestores A/B; confirmação não equivale a teste HTTP ou validação individual de todos os cenários de recuperação de erro.

### Homologação dos gestores ESF — resultado
Usuário confirmou 17/17 testes de interface: Gestor A 10/10, Gestor B 7/7; login, isolamento de equipe e pacientes, cadastro de doutor (A), cadastro e edição de pacientes, reatribuição A1→A2, restrição de seleção de ESF/doutor e ausência de exclusão no gestor A. Total admin + gestores 27/27. Testes HTTP diretos ainda pendentes. Próximo bloco: doutores A1/A2/B1.

### Homologação dos doutores
Usuário confirmou 14/14 testes de interface (A1 5/5, A2 5/5, B1 4/4), incluindo revogação e concessão de acesso após reatribuição, isolamento entre ESFs e ausência de exclusão. Total acumulado 41/41. Próximo bloco: autenticação e recuperação de senha. HTTP direto permanece pendente.

### Homologação de autenticação
Usuário confirmou 16/16 testes manuais: login/sessão 7/7 e recuperação 9/9, incluindo entrega de e-mail, redefinição, rejeição de senha curta e divergente, senha antiga recusada e nova aceita. Total acumulado 57/57. Não equivale a validação HTTP direta ou de todas as configurações Auth. Próximo bloco: API e Edge Functions.

### Bloco 5 — regressão técnica
Dois testes transacionais SQL com rollback concluídos: grants anon, elevação de role, leitura/alteração entre ESFs, alteração de vínculo, exclusão pelo gestor e acesso clínico de doutor inativo bloqueados. Funções implantadas manage-staff-user v6 e admin-create-doctor v5 ativas com JWT obrigatório; revisão de código confirma validações e rollback. Cadastro legítimo da função principal confirmado nos blocos admin/gestor. Tentativa HTTP sem autenticação via curl falhou na resolução DNS (nenhum status HTTP). HTTP direto, token inválido, legado, falhas induzidas e concorrência permanecem pendentes; não declarar homologação integral. Sem mudanças no banco ou código de aplicação.

### Smoke HTTP automatizado
Workflow api-security-smoke.yml criado para cinco verificações HTTP sem credenciais: duas funções, ausência de token e token inválido, e REST patients sem chave. Apenas payload vazio, sem dados pessoais, sem secrets e sem operações válidas de cadastro. Aceita exclusivamente 401/403; execução pendente. Não cobre sessão autenticada, rollback ou concorrência.

### Evidência HTTP e revisão de segurança
Run 47682191590, job 146185575190: cinco respostas HTTP 401 confirmadas nos logs (duas funções sem token e com token inválido, REST patients sem credenciais). Pages 47682191589 aprovado. Seis tabelas públicas com RLS e sem SELECT anon; RPC de limite sem EXECUTE anon/authenticated, upsert atômico revisado, não equivale a teste concorrente. Advisor: INFO tabela privada sem políticas intencional; WARN proteção de senhas vazadas desabilitada. HTTP com JWT válido e falhas induzidas ainda pendentes; não há sessão de teste disponível pelo conector. Nenhuma alteração funcional ou de dados.

### Regressão automatizada e concorrência
Run 47682680896 aprovado: 15/15 cenários com dependências simuladas, incluindo rollback incompleto; Pages 47682680765 aprovado. Novo workflow Registration concurrency executará 40 chamadas paralelas em PostgreSQL 15 descartável, usando cópia da função SQL revisada no Supabase e tabela mínima sem FK Auth. Esperado 20 aceitas/20 recusadas, isolamento por ator e reinício da janela. Execução pendente; não é teste HTTP autenticado nem integração com produção. Sem alterações de dados ou código funcional.

### Resultado da concorrência e consolidação de evidências
Run 47682909044 aprovado: 40 sessões paralelas PostgreSQL 15 descartável, 20 aceitas e 20 recusadas; contador final 20, ator independente e reinício da janela aprovados. Pages 47682909018 aprovado. Evidências acumuladas: 57 testes manuais, 5 HTTP sem autenticação válida, 15 simulações de handler, regressões SQL e concorrência isolada. SEG-001/009/015 implementados (rollback integrado pendente); SEG-002/003/004/005/008 implementados e SQL/UI validados; SEG-010/011/012 implementados, HTTP anônimo e simulações aprovados, HTTP autenticado negativo pendente; SEG-007 implementado, SQL e concorrência isolada aprovados, HTTP 429 real pendente; SEG-013 CI aprovado; SEG-006 parcial (proteção senha vazada e configuração final não confirmada); SEG-014 parcial (definição original não localizada). Não declarar homologação integral nem autorização para dados reais. Sem alterações funcionais.

### Validação HTTP autenticada — roteiro local
Publicado docs/ai/AUTHENTICATED_HTTP_TESTS.md para execução com sessão existente de doutor e gestor de homologação, sem exportar tokens ou senhas. Payload vazio e RPC restrita; gestor pode consumir uma tentativa. Resultados pendentes; não cobre cadastro cruzado válido ou rollback integrado. Sem mudanças funcionais.

### Homologação HTTP autenticada — resultado
Evidência visual fornecida pelo usuário: Doutor A1 manage-staff-user 403, admin-create-doctor 403, RPC consume_staff_registration_limit 403; Gestor A respectivamente 400, 403, 403. Seis resultados esperados aprovados. Total contabilizado 83/83 (57 interface, 11 HTTP, 15 simulações), além de regressões SQL e concorrência isolada. Fase 1.7: validação de homologação executada com ressalvas; 13/15 achados implementados, SEG-006 e SEG-014 parciais. Permanecem pendentes cadastro cruzado HTTP com payload válido, HTTP 429 integrado, rollback integrado real, revisão final Auth e requisitos pré-produção. Não autoriza uso de dados reais. Recomenda-se encerramento administrativo condicionado à aceitação explícita das ressalvas e retomada do desenvolvimento funcional. Nenhuma alteração funcional.

### Fase 2 — 2.1 concluída
Usuário aprovou encerramento administrativo da Fase 1 com ressalvas e início da Fase 2. Inventário estático de App/Entry/Landing/main, schema e policies realizado. Plano e checklist em docs/ai/PHASE_2_PLAN.md. Próxima etapa 2.2; sem alteração funcional ou de dados. Pendências pré-produção da Fase 1 permanecem.

### 2.2.1 — Edição do próprio perfil
Implementada edição de nome e telefone do admin em Configurações, atualização restrita ao ID próprio e campos permitidos, validação de comprimento, retorno confirmado e sincronização do perfil em memória. Sem alterações de Auth, papéis, RLS ou schema. Build e homologação manual pendentes. Gestão de outros administradores e desativação aguardam definição de regras.

### 2.2.2 — Edição da equipe administrativa
Deploy 47685894317 aprovado para 2.2.1; homologação manual pendente. Usuário aprovou gestão de administradores sem exclusão permanente, com proteção contra autodesativação e último admin. Consulta confirmou sete admins ativos e policy de update admin existente. Implementada edição de nome/telefone de administradores, filtro role=admin, confirmação de retorno, atualização do próprio perfil quando aplicável. Sem mudança de grants, RLS ou Auth. Cadastro e status ainda pendentes; não expor status antes de proteção transacional no banco. Build e testes manuais pendentes.

### 2.2.2 — Cadastro administrativo
Deploy anterior 47686494608 aprovado. Cadastro admin via manage-staff-user, exclusivamente admin ativo, sem vínculo ESF, validação e rollback existentes; legado continua doctor-only. Frontend Configurações + NOVO ADMINISTRADOR. Três cenários mock adicionais. Build, CI e homologação real pendentes. Sem criação de contas nesta rodada. Status e proteção transacional pendentes.

### 2.2.3 — Status administrativo
Migration 20261206185315 aplicada. Trigger preserva guard anterior, bloqueia alteração de papel via cliente e autodesativação; bloqueia linha do admin executor NOWAIT para impedir desativações recíprocas concorrentes. Proteção vale para clientes authenticated/anon, não manutenção privilegiada. SQL rollback aprovado: autodesativação, desativação/reativação de outro, alteração de papel, último admin, gestor. Concorrência real e sessão aberta ainda pendentes. UI com confirmação, sem botão próprio, retorno confirmado. Build pendente. Cadastro anterior CI e deploy aprovados (47686919271/47686919282).

### 2.2.4 — Auditoria de mutações
Migration 20261206185620 aplicada; activity_log com RLS, SELECT apenas admin ativo, sem escrita cliente/service_role, trigger privado registra profiles/esfs/patients/esf_members, metadados mínimos, sem snapshots. Actor auth.uid() nulo em operações de serviço; não atribuir por suposição. UI últimas 100 operações, erro e vazio explícitos. SQL rollback aprovado para status, autoria, bloqueio insert/delete e leitura gestor. Advisor sem novos achados. Sem retroatividade, sem auditoria de leitura ou Auth, atribuição de Edge Functions e retenção pendentes. Deploy anterior 47688040704 aprovado; novo build pendente.

### 2.2.5 — Homologação administrativa
Deploy do histórico 47688353929 aprovado. Revisão encontrou perfil ativo em memória sem atualização em sessão aberta. Adicionada consulta leve de status/papel a cada 15s em aba visível e ao retornar à aba, sem loading global; preserva deduplicação de Auth, ignora resposta de sessão anterior. RLS continua autoridade; não revoga JWT. Build e homologação manual pendentes, inclusive concorrência, atribuição de serviço e retenção. Testar edição própria/alheia, cadastro, senha curta, duplicidade, cancelamento, desativação/reativação, sessão aberta, histórico, regressão ESF/doutor/paciente. Não avançar 2.3 até homologação.

### 2.2.5 — Resultado da homologação manual
Usuário confirmou 32/32 testes aprovados, zero falhas e zero pendências manuais: edição de perfil 5/5, cadastro administrativo 6/6, status 7/7 (incluindo sessão aberta), histórico 6/6 e regressão 8/8. Nenhuma observação. Permanecem pendências técnicas: teste concorrente de desativação, atribuição de autoria nas operações de serviço e definição de retenção. Etapa 2.2 permanece em fechamento técnico; não avançar 2.3 ainda.

### 2.3 — Regras aprovadas e início
Usuário aprovou avanço com ressalvas técnicas 2.2 e regras: ESF inativa bloqueia novas operações, preserva registros; reativação não reativa contas individuais; doutor inativo perde acesso, preserva histórico; transferência exige resolução prévia de pacientes; sem exclusão permanente ESF/doutor; vínculo profissional único por enquanto; gestor edita somente nome/telefone de doutor da própria ESF, sem status/transferência/papel. Implementação dessas regras de autorização ainda pendente. 2.3.1 frontend: métricas ESF, filtro status, busca código/telefone, detalhes e contagem de vínculos, edição cadastral sem alterar status. Sem migration ou alteração de dados. Build e homologação pendentes. Ressalvas 2.2: concorrência, autoria serviço, retenção definitiva antes de dados reais; sem exclusão automática durante homologação.

### 2.3.1 — Status ESF
Migrations 20261206191626 e 20261206191807 aplicadas e versionadas. Helpers verificam ESF ativa para gestor/doutor e atribuição de paciente; admin preserva leitura. Guard protege status e campos administrativos contra gestor; DELETE ESF revogado de authenticated. Policies de escrita de medicamentos/consultas exigem ESF ativa inclusive admin. UI admin confirma desativação/reativação e verifica retorno. SQL rollback: 9/9 regressão inicial e 7/7 autorização clínica, isolamento A/B e reativação. Sem alteração permanente de cadastros. Build e homologação manual pendentes. Ainda revisar concorrência, vínculos diretos e exclusão de pacientes na etapa de integração; não declarar proteção universal. Ressalvas 2.2 mantidas.

### 2.3.2 — Doutores
Edição nome/telefone no admin e gestor, filtros status/ESF, detalhes e status no admin. Migration 20261206193633 permite UPDATE de doutor da própria ESF ativa; guard existente protege campos administrativos. SQL rollback 4/4: edição própria, isolamento, status e role bloqueados. Build e homologação pendentes; transferência na 2.3.3.

### 2.3.3 — Transferência
Migrations 20261206195844 e 20261206200057 aplicadas e versionadas: índice único de doutor, FK composta paciente/vínculo, trigger de identidade e destino ativo. Admin transfere via UPDATE único com origem esperada; UI bloqueia doutor com pacientes. SQL rollback confirmou transferência sem pacientes e bloqueio com pacientes (2/2). Auditoria existente registra destino; origem explícita, testes concorrentes, build e homologação ainda pendentes.

### 2.3.3 — Auditoria de transferência
Migration 20261206200257 aplicada e versionada. Histórico administrativo exibe origem e destino por nome (fallback UUID). SQL rollback confirmou gestor sem UPDATE, destino inativo bloqueado e auditoria com ator/origem/destino (3/3; acumulado transferência 5/5). Deploy anterior 47695040870 aprovado. Novo build, concorrência específica e homologação manual pendentes. Histórico anterior não retroativo.

### 2.3.4 — Continuidade de atendimento
Admin filtra pacientes sem doutor ou com doutor inativo; ambos painéis exibem responsável e alerta de inatividade. Formulário oferece doutores ativos da unidade, preserva opção atual inativa identificada até substituição explícita; backend existente valida atribuição. Nenhuma redistribuição automática. Deploy anterior 47695260308 aprovado; novo build e testes manuais pendentes.

### 2.3.5 — Regressão e otimização
Migration 20261206201120 aplicada e versionada: cinco índices FK e consolidação de quatro políticas profiles em duas, mantendo predicados. Regressão rollback gestor: leitura própria 1, externa 0, edição própria 1, status bloqueado (4/4). Redistribuição efetiva anterior 3/3, total acumulado 37/37 verificações. Performance Advisor sem warnings ou FKs sem índice; seis índices ainda sem uso, preservados. Security Advisor anterior sem erros, proteção de senha vazada pendente e rate limit privado intencional. Preservação clínica com registros não vazios, concorrência e homologação ainda pendentes.

### 2.3.5 — Validação técnica concluída no escopo testado
41/41 verificações SQL, 3/3 concorrência isolada (run 47696442255), deploy 47696442300 aprovado. Zero registros temporários. Roteiro manual de 30 verificações em docs/ai/PHASE_2_3_HOMOLOGATION.md. 2.3.6 aguardando homologação; corrida com desativação de ESF não coberta.

### Encerramento 2.3 e início 2.4
Por decisão explícita do responsável, os 30 testes manuais 2.3 foram dispensados por falta de tempo; não executados nem contabilizados como evidência. Encerramento administrativo com 44 verificações técnicas aprovadas e ressalvas anteriores. 2.4 iniciada: revisão de App.jsx confirma cadastro/edição/status/atribuição existentes, exclusão admin existente, DoctorPanel somente leitura sem tratamento de erro/loading. Próximos passos: detalhes e filtros, estados de consulta, validação cadastral, regressão. Exclusão/retensão e efeitos do status paciente aguardam decisão explícita; não ampliar permissões. Não autoriza produção.

### 2.4.2 — Validação cadastral
Regras 2.4 aprovadas pelo responsável: desativação em vez de exclusão, histórico preservado, admin/gestor editam no escopo, doutor somente leitura cadastral, transferência entre ESFs apenas admin. Migration 20261206201903 aplicada e versionada: nome, CPF opcional normalizado/único e nascimento. Frontend valida os mesmos campos e telefone (10–15 dígitos, pontuação usual); telefone ainda sem validação backend. Teste SQL bloqueado pela ferramenta; build e regressão pendentes. Status, exclusão e permissões ainda não alterados.

### 2.4.2 — Telefone e CI
Deploy 47697435743 aprovado. Migration 20261206202624 aplicada e versionada, zero telefones incompatíveis antes da alteração. Constraint permite vazio/nulo ou 10–15 dígitos com pontuação usual. CI isolado aplica migrations reais e testa sete verificações básicas, sem dados reais; execução pendente. CPF válido/duplicado e regressão RLS ainda pendentes. Advisor sem novos achados.

### 2.4.3 — Organização dos pacientes
CI Patient validation 47697697238 e deploy 47697697322 aprovados. Sete verificações básicas em PostgreSQL isolado; CPF válido/duplicado e RLS ainda pendentes. Componente PatientDirectory compartilhado admin/gestor: métricas, busca, filtros situação/ESF/responsável e detalhes cadastrais. Admin mantém busca global e exclusão preexistente até 2.4.4; gestor sem exclusão. Sem mudanças de schema ou permissões. Build e teste navegador pendentes.

### 2.4.4 — Status e permissões de pacientes
Deploy 47697830419 aprovado. Migration 20261206203030 aplicada e versionada: revoga DELETE de pacientes para anon/authenticated/public, remove política DELETE, restringe INSERT/UPDATE a admin/gestor autorizado, exige paciente ativo para escrita clínica. SELECT preservado. Verificação de grants e ausência de política DELETE aprovada. Frontend substitui exclusão por desativação/reativação confirmada, também disponível ao gestor. Sem alteração de registros. Ressalva: política de atribuição existente exige ESF e doutor ativos para atualização, inclusive mudança de status; tratar casos de vínculo inativo na próxima rodada. Regressão DML, concorrência e build pendentes.

### 2.4.4/2.4.5 — Continuidade e painel médico
Deploy 47698124257 aprovado. Migration 20261206203213 preserva vínculos existentes em atualização, valida alterações de vínculo, protege identidade e impede reativação em ESF inativa. Doutor utiliza diretório compartilhado somente leitura com busca, filtros, detalhes, métricas, carregamento e erro com retry. Sem alteração de registros. Testes DML e build pendentes.

### 2.4.6 — Regressão inicial
Deploy 47698280671 aprovado. SQL com rollback: doutor A1 UPDATE zero; gestor A desativa 2; admin desativa 3; gestor A lê 2 inativos; helper de escrita clínica retorna zero após desativação e 2 após reativação, em comandos separados. CTE UPDATE+helper no mesmo comando observa snapshot anterior e não foi contabilizada como teste de bloqueio. Estado final 3 pacientes ativos, zero vínculos inválidos. Advisor segurança sem novos achados; performance 6 índices sem uso, preservados. Pendentes DML clínico real, INSERT doutor, transferência, vínculo inativo, CPF válido/duplicado, concorrência e homologação navegador.

### 2.4.6 — Regressão adicional
SQL rollback aprovado: INSERT paciente pelo doutor negado; admin desativa paciente com doutor inativo preservando vínculo; admin transfere paciente para ESF ativa sem responsável; gestor não altera esf_id (teste com UUID inexistente, não destino válido); gestor insere medicamento e consulta em paciente ativo, mantém leitura após desativação, INSERT de ambos negado enquanto inativo, UPDATE medicamento após reativação aprovado. Teste CPF sintético válido/duplicado/checksum adicionado ao CI, resultado pendente. Concorrência e homologação pendentes. Sem novas migrations.

### 2.4.6/2.4.7 — Regressão complementar e roteiro
CI 47698659690 aprovado (10 verificações cadastrais); deploy 47698659671 aprovado. SQL rollback: UPDATE/DELETE de medicamentos e consultas inativos bloqueados (4 verificações), transferência gestor para HOMOL-B existente negada. 15/16 itens técnicos verificados; concorrência desativação/escrita clínica permanece pendente, sem garantia de serialização por RLS snapshot. Roteiro PHASE_2_4_HOMOLOGATION.md criado, não executado. Sem mudanças funcionais ou migrations.

### 2.4.6 — Experimento de concorrência
CI Patient concurrency criado em PostgreSQL descartável: protótipo de trigger BEFORE INSERT com SELECT FOR SHARE na linha do paciente, duas ordens de execução, sincronização por lock observável. Não aplicado ao Supabase; não reproduz RLS nem UPDATE/DELETE clínicos. Resultado CI pendente. Após validação, adaptar proteção às duas tabelas e testar permissões e concorrência antes de concluir. Homologação manual pendente.

### 2.4.6 — Proteção transacional
Protótipo CI 47698993593 aprovado. Migration 20261206204111 aplicada e versionada: trigger privado em medicamentos e consultas bloqueia linha do paciente FOR SHARE e exige ativo, incluindo origem/destino em UPDATE, sem alterar RLS. Aplica-se também a manutenção privilegiada; exclusão em cascata pode exigir procedimento específico futuro. SQL rollback gestor: INSERT ambos, UPDATE medicamento, DELETE consulta ativos e INSERT inativo negado, aprovados. Advisor sem novos achados. CI agora aplica migration real em schema mínimo e testa 12 corridas, sem RLS; resultado pendente. Homologação manual pendente.

### Encerramento 2.4 e início 2.5
CI 47699223134 aprovado (12 cenários concorrentes com migration real em schema reduzido, sem RLS); deploy 47699223146 aprovado. Responsável dispensou 20 verificações manuais; não executadas nem contabilizadas. Encerramento administrativo 2.4 com ressalvas de escopo, não autoriza produção. 2.5.1 iniciada: App sem interface de medicamentos/consultas; regras existentes em BUSINESS_RULES. Definir permissões clínicas, horários, cancelamento e retenção antes de implementar novas regras. Sem mudanças funcionais.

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

### 2.6 — Regras aprovadas e fundação
Responsável aprovou papel caregiver, vínculo múltiplo por paciente, convite por admin/gestor no escopo, autorização documentada, aceite verificado, revogação individual, leitura mínima sem CPF/notas e sem edição clínica. Migration 20261206233030 amplia check profiles.role e cria private.caregiver_links com estados pending/active/revoked, timestamps, FKs restrict, índice único parcial para vínculo aberto, RLS sem policies e nenhum grant cliente/service_role. Verificação de catálogo: RLS ativa, grants negados aos três papéis, zero vínculos e zero cuidadores. Advisor novo INFO intencional RLS sem policy; WARN senha vazada preexistente. Nenhuma conta criada, nenhum acesso clínico ampliado. Ainda faltam validação de papel no vínculo, transições, prova de consentimento, convite, APIs restritas, interface e regressão DML. Timestamps não constituem prova de consentimento. Não habilitar cadastro até implementar fluxo completo.

### 2.6.2 — Integridade de vínculos
Migration 20261206233326: trigger exige criação pending por perfil ativo admin/esf, cuidador ativo, identidade e histórico imutáveis, impede reabertura e DELETE, valida cronologia. SQL rollback 2/2 negativos (doutor como cuidador, criação direta active). Total 8 verificações incluindo 6 de catálogo. Sem contas novas. Testes positivos, duplicidade, revogação e concorrência pendentes. Escopo do gestor, identidade do ator, prova de autorização e aceite serão impostos na API; trigger não comprova consentimento. Revogação permitida mesmo se cuidador inativo. Exclusão privilegiada para retenção exigirá procedimento específico.

### 2.6.2 — CI integridade de vínculos
Workflow PostgreSQL 15 descartável aplica ambas migrations reais e testa criação, duplicidade, múltiplos pacientes, ativação sem autorização, cronologia, ativação legítima, reversão, identidade, histórico, revogação com conta inativa, reabertura, exclusão, novo vínculo com conta inativa e nova autorização após revogação. Resultado pendente. Schema mínimo, sem Auth real, sem concorrência ou API. Nenhuma alteração no banco principal.

### 2.6.2 — Concorrência de vínculos
CI 47717105689 e deploy 47717105586 aprovados; 14 cenários de ciclo de vida, total 22 verificações. Adicionados dois cenários concorrentes de criação duplicada, primeiro commit ou rollback, usando migrations reais em schema mínimo. Resultado pendente. Sem Auth real ou API; sincronização por advisory lock e janela de espera, não comprova todos os interleavings. Nenhuma alteração no Supabase principal.

### 2.6.3 — Registro de autorização
CI 47717243594 e deploy 47717243547 aprovados, 24 verificações acumuladas; 2.6.2 encerrada no escopo original. Migration 20261206233746 adiciona autor do registro, base paciente/representante, referência documental opaca (1–200 caracteres), autor da revogação, constraints e imutabilidade da evidência. Catálogo confirma constraints, advisor sem novos achados. Não constitui comprovação jurídica do consentimento; não armazenar documento ou dado sensível no campo referência. API, verificação de identidade, DML e atualização da suíte para nova migration pendentes. Nenhum acesso clínico liberado.

### 2.6.3 — Operações privadas
Migration 20261206234040 cria private.manage_caregiver_link com create/authorize/accept/revoke, auth.uid, papel ativo, escopo gestor por membership, aceite/revogação próprios do cuidador, locks de perfil/paciente/vínculo/membership/ESF, datas e atores gerados no servidor. Revogação permitida por gestor vinculado mesmo em ESF inativa para encerrar acesso. Sem grants de execução aos clientes ou service_role; ainda não é API exposta. SQL confirmou rejeição sem identidade e três grants negados. Testes positivos, concorrência, identidade verificada, convite, wrapper/API e atualização da suíte para evidência pendentes. Nenhum acesso clínico ou conta criada. Possíveis deadlocks devem ser testados; referência documental não comprova consentimento.

### 2.6.3 — API e listagem (duas tarefas por commit)
Migration 20261206234304 publica RPCs invoker manage_caregiver_link e list_caregiver_links, helpers privados com execução authenticated, sem grants diretos na tabela. Listagem admin global, gestor ESF ativa, cuidador próprio autorizado pending/active com paciente/ESF ativos; nomes mínimos, sem evidência documental. SQL rejeitou mutação sem identidade e confirmou três grants negados; consulta sem identidade executada mas resultado não retornado pelo conector. Advisor sem novos achados. Total 32 verificações confirmadas. Aceite autenticado ainda não exige confirmação de e-mail explícita; convite/conta, testes positivos e suíte atualizada pendentes. Por solicitação do responsável, agrupar duas tarefas por commit e adiar auditorias extensivas para após demonstração com dados fictícios; manter isolamento básico. Nenhum acesso clínico concedido.

### 2.6.3 — Cadastro e interface administrativa
Cadastro caregiver restrito ao admin, sem membership ESF; gestor cria vínculo por UUID fornecido pelo admin. Interface admin/gestor cria, autoriza e revoga via RPC. Cadastro usa senha inicial e confirmação administrativa de e-mail existente (não verifica posse real); somente demonstração com dados fictícios. Aceite/painel cuidador pendentes. Build e deploy Edge pendentes.

### 2.6.3/2.6.4 — Painel e aceite/revogação
Deploy anterior 47718044087 e regressão 47718044173 aprovados. Rota caregiver usa Shell, lista RPC própria, seleção de vínculos ativos, aceite/recusa de convites autorizados e revogação própria, atualização e estados de erro. Sem acesso clínico. Convites internos, sem entrega por e-mail ou verificação de titularidade; demonstração fictícia. Build e homologação manual do novo painel pendentes. Próximo: RPCs clínicas mínimas e visualização de medicamentos/consultas.

### 2.6.5 — Medicamentos e consultas do cuidador
Deploy anterior 47718256115 aprovado. Migration 20261206234806 adiciona RPCs de leitura mínima, vínculo ativo próprio, perfil/paciente/ESF ativos; medicamentos ativos (nome/dose/forma/horários), consultas scheduled/confirmed (data/especialidade/local/status), sem notas ou escrita. Painel integrado com atualização e erro. Quatro verificações negativas SQL aprovadas (sem identidade e anon); teste positivo com vínculo real e revogação em sessão pendente. Consultas pendentes podem incluir datas passadas; horário exibido no fuso do dispositivo. Dados já exibidos permanecem até atualização, sem push de revogação. Build pendente. Demonstração com dados fictícios.

### 2.6.6/2.6.7 — Integração e roteiro de homologação
Deploy 47718404389 e CI 47718404347 aprovados; CI legado não aplica todas as migrations novas. Revisados contratos de cadastro, rota admin/ESF e painel. Identificador do cuidador selecionado visível antes de criar vínculo; atualização automática a cada 30s em aba visível e ao retornar à aba, sem garantia de revogação instantânea. Roteiro manual de dez passos em PHASE_2_6_HOMOLOGATION.md, não executado. Implementação demonstrativa concluída, homologação positiva pendente; não declarar fase homologada. Sem alterações no banco nesta rodada.

### 2.7 — Identidade e associação de paciente
Deploy 2.6 47718572476 aprovado; implementação demonstrativa encerrada para continuidade, homologação manual pendente. Migration 20261206235132 adiciona role elderly e associação privada 1:1 paciente/perfil, RPC service_role cria perfil e vínculo atomicamente após validar admin ativo, paciente e ESF ativos. Edge cadastro elderly somente admin, legado doctor-only. Nome do perfil vem do paciente. Decisão de implementação: uma conta por paciente, sem autoinscrição ou transferência de vínculo. Sem acesso clínico ou interface nesta rodada; cadastro via UI e testes positivos pendentes. Dados fictícios apenas.


### 2.7 — Painel inicial do idoso
Painel independente, navegação por texto, foco visível, layout responsivo e reutilização da confirmação de saída/troca de conta. Rota elderly após verificação de perfil ativo. Perfil básico disponível; medicamentos, consultas, familiares e SOS explicitamente indisponíveis. Sem alterações de banco ou autorização clínica. Cadastro administrativo, build e homologação manual pendentes.


### 2.7 — Cadastro administrativo do idoso
Deploy do painel 47721032297 aprovado. Interface admin Acesso do idoso seleciona paciente e ESF ativos, identifica paciente pelo ID, envia kind elderly e nome derivado do paciente à função existente. Senha mantida somente em memória e limpa após tentativa. Bloqueio de envio simultâneo e confirmação explícita de sucesso. Associação única validada no backend; interface não consulta vínculos privados. Sem alteração de banco. Testes positivos, duplicidade, rollback, login e build novo pendentes; dados fictícios apenas.


### 2.7 — Consulta de medicamentos e estrutura de administração
Deploy cadastro 47721208201 aprovado. Migration 20261207001725 aplicada: RPC elderly_medications sem argumento de paciente, escopo auth.uid e perfil elderly/paciente/ESF/medicamento ativos; tabela privada medication_administrations com RLS sem policies, sem acesso direto autenticado, unicidade medicamento/horário. Seis verificações de catálogo e ausência de identidade aprovadas. Advisor INFO esperado para tabela privada sem policies e WARN preexistente de proteção de senha vazada. Nenhuma confirmação ou interface clínica nesta rodada. Fuso America/Sao_Paulo proposto para demonstração; validação de horário, consistência paciente/medicamento, registros atrasados e correções devem ser tratados antes de expor escrita. Testes positivos e isolamento pendentes. Dados fictícios apenas.


### 2.7 — Confirmação de tomada e interface
Migration 20261207001857 aplicada; RPCs elderly_today_doses e elderly_confirm_dose, dia atual em America/Sao_Paulo, sem horários futuros, validação de propriedade e horários, locks e unicidade idempotente. Cinco verificações negativas/permissões aprovadas, advisor sem novos achados. Interface Meus medicamentos consulta prescrição e horários, confirmação explícita, atualização após resposta e a cada 30s em aba visível. Sem correção, registros de dias anteriores ou acesso de cuidador; testes positivos, concorrência, isolamento e build pendentes. Deploy anterior 47721457336 aprovado. Dados fictícios apenas.


### 2.7 — Consultas do idoso
Deploy medicamentos 47721643328 aprovado. Migration 20261207002014 aplicada: RPC elderly_appointments sem argumento de paciente, somente leitura, auth.uid e perfil/paciente/ESF ativos; retorna data, especialidade, local e status, sem notas internas. Quatro verificações técnicas aprovadas; advisor sem novos achados. Interface Minhas consultas separa próximos agendamentos e histórico, horário de Brasília, atualização manual, mensagens de erro e vazio. Sem alteração de agendamento. Testes positivos, isolamento e novo build pendentes; dados fictícios apenas.


### 2.7 — Familiares e cuidadores do idoso
Deploy consultas 47721776291 aprovado. Migration 20261207002129 aplicada: RPC elderly_caregivers sem argumento de paciente, auth.uid e perfil/paciente/ESF ativos; somente vínculos ativos autorizados, aceitos, não revogados e cuidador ativo. Retorna ID do vínculo, nome e relacionamento; sem evidências administrativas ou contatos. Quatro verificações técnicas aprovadas; advisor sem novos achados. Interface Meus familiares com atualização manual, estados de carregamento, erro e vazio. Sem alteração de vínculo. Testes positivos, revogação, isolamento e novo build pendentes; dados fictícios apenas.


### 2.7 — Revisão integrada e homologação pendente
Deploy familiares 47721912831 aprovado. Revisão estática de rota, cadastro, quatro seções e CSS: confirmação de dose agora mostra data e horário e recarrega se o dia exibido estiver desatualizado; lista de familiares atualiza a cada 30s em aba visível e ao retornar; estado desabilitado visível e padding responsivo. Sem alteração de banco. Roteiro PHASE_2_7_HOMOLOGATION.md criado; testes manuais e positivos não executados. Implementação funcional demonstrativa revisada, fechamento administrativo condicionado à aceitação das pendências. SOS permanece indisponível. Próximo: homologação ou aprovação explícita de adiamento para 2.9.


### 2.8.1–2.8.2 — Fundação SOS
Responsável aprovou fechamento administrativo 2.7 e transferência dos 13 testes manuais pendentes para 2.9; deploy 47722036502 aprovado. Migration 20261207002550 aplicada: tabela privada sos_requests com RLS, estados pending/acknowledged/resolved, restrições de consistência e índice único parcial por paciente aberto. RPC elderly_request_sos deriva paciente de auth.uid, exige perfil/paciente/ESF ativos e cuidador autorizado ativo para nova solicitação, serializa criação por paciente e reutiliza solicitação aberta. Seis verificações técnicas aprovadas; advisor INFO esperado sem policy e WARN preexistente senha vazada. Sem interface, entrega, confirmação ou encerramento ainda. Testes positivos e concorrência pendentes. Dados fictícios apenas; SOS não substitui serviços de emergência.


### 2.8.3–2.8.4 — Interface SOS e recebimento
Migration 20261207002653 aplicada, RPCs elderly_open_sos e caregiver_open_sos com escopo auth.uid e vínculos ativos autorizados. Seis verificações negativas/grants aprovadas. SOSPanel integrado aos painéis, confirmação explícita, bloqueio de duplicidade, atualização a cada 10s em aba visível, aviso de ausência de garantia de atendimento e SAMU 192. Recebimento significa disponibilidade na lista, não confirmação humana. Sem push, confirmação ou encerramento ainda. Testes positivos e build pendentes. Dados fictícios apenas.


### 2.8.5–2.8.6 — Ciclo SOS e base de notificações
Deploy 47722504664 aprovado. Migration 20261207002815 aplicada: caregiver_change_sos valida vínculo ativo e transições pending→acknowledged→resolved com locks, autoria e horários servidor; caregiver_sos_history retorna até 100 encerrados autorizados. SOSPanel integra ações explícitas e histórico. Tabela privada notifications com RLS, destinatário, tipo, chave de evento única por destinatário e leitura. Ainda sem geração, entrega ou central de notificações. Sete verificações técnicas aprovadas; testes positivos, concorrência, advisor e novo build pendentes. Dados fictícios apenas.


### 2.8.7–2.8.8 — Central e lembretes internos
Deploy 47722648518 aprovado. Migration 20261207002949 aplicada: my_notifications sincroniza eventos próprios autorizados e retorna até 100 registros genéricos; read_notification restringe leitura ao destinatário ativo. SOS pendente para cuidador autorizado e estados confirmado/encerrado para idoso; lembretes do idoso para doses de hoje já disponíveis para confirmação e consultas próximas 24h. Geração sob demanda, não cron/push; eventos intermediários podem não ser capturados, registros históricos genéricos permanecem após mudança de vínculo. Central integrada aos dois painéis com contagem, leitura e polling 30s. Cinco verificações técnicas aprovadas; positivos, advisor e build pendentes. Dados fictícios apenas.


### 2.8.9 — Revisão integrada
Deploy 47722831059 aprovado. Revisão estática SOS/central: estado vazio explícito do SOS, falha da central não exibe carregamento indefinido, confirmação de encerramento esclarece que não comprova atendimento. Sete RPCs públicas verificadas: invoker, anon negado e authenticated permitido (21 verificações de catálogo). Advisor: seis INFO esperados em tabelas privadas sem policies e WARN preexistente de senha vazada. Sem alteração de banco. Roteiro PHASE_2_8_HOMOLOGATION.md criado; homologação funcional pendente e fechamento administrativo depende de aprovação. Novo build pendente. Dados fictícios apenas.


### 2.9.1–2.9.2 — Integração geral
Responsável aprovou encerramento administrativo 2.8 e transferência dos 15 cenários para 2.9. Deploy 47722962263 aprovado. Revisão estática App confirma cinco rotas, perfil ausente/inativo e papel desconhecido bloqueados; guard agora exige active===true e Shell caregiver recebe key de identidade como demais painéis. Inventário e fila em PHASE_2_9_PLAN.md. Sem alteração de banco. Testes de sessão e novo build pendentes. Próximo: revisão administrativa e clínica. Dados fictícios apenas.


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


### Correção de sobreposição na troca de conta
LogoutButton renderiza confirmação via portal no body, fora dos contextos de empilhamento dos painéis; animações de entrada não retêm transform após conclusão. Sem mudanças de autenticação ou banco. Build e teste visual a verificar.


### Ampliação do painel cuidador
Navegação acompanhamento, notificações, perfil somente leitura e configurações com tema local e rede autorizada. RPC caregiver_patient_snapshot valida caregiver_can_read e retorna doses diárias, rede ativa e últimos dez SOS. Migration 20261207131504 aplicada; anon negado, authenticated permitido e ausência de identidade rejeitada. Build e homologação pendentes.


### Perfil e configurações de gestores e doutores
Shell compartilhado inclui navegação para área de trabalho, perfil somente leitura e aparência claro/escuro persistida por conta no dispositivo. Conteúdo clínico existente permanece montado ao navegar. Sem mudanças de banco, Auth ou permissões. Deploy e validação visual pendentes.


### Forma farmacêutica no cadastro clínico
Seletor de formas comuns e opção Outra com texto livre, preservando valores legados na edição. Campo permanece opcional conforme contrato existente; sem mudanças de banco ou permissões. Validação visual pendente.
