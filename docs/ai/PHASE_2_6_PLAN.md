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
