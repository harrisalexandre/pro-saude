# Fase 2 — Plano funcional e inventário 2.1
Fase 1 encerrada administrativamente com ressalvas aceitas; não autoriza produção/dados reais. Ver SECURITY_VALIDATION_PHASE_1_7.md.
## Inventário verificado
Entry/Landing/App/main: entrada pública, Auth, recuperação, seleção por perfil, error boundary. Admin: dashboard, busca, ESF criar/editar, doutor criar/listar, paciente criar/editar/excluir, histórico parcial, configurações com tema local e equipe somente leitura. Gestor: própria ESF, lista/criação de doutores, lista/criação/edição de pacientes; sem edição de doutores ou exclusão de pacientes. Doutor: lista somente, erro de consulta tratado como vazio e sem loading. App concentra consultas e mutações diretamente; extrair serviços incrementalmente quando necessário, sem reescrita geral.
Banco consultado: seis tabelas públicas profiles, esfs, esf_members, patients, medications, appointments; 23 policies (4 em cada uma das cinco últimas tabelas e 3 em profiles). Medicamentos e consultas têm modelo e policies CRUD, sem interface clínica no App. Nenhuma tabela pública de cuidador, tomada, SOS ou notificação; novos contratos exigem aprovação e RLS. Operações privilegiadas continuam nas Edge Functions. 
## Etapas e critérios
- [x] 2.1 Revisão: código, schema, policies e documentação inventariados; plano registrado.
- [x] 2.2 CRUD administrativo: preservar layout, melhorar estados/erros e edição de perfil; definir gestão de administradores, proteção do último admin, histórico real e operações de desativação antes de implementar; não conceder poderes novos implicitamente.
- [x] 2.3 ESFs/doutores: edição, status, vínculos e filtros; decidir efeitos da desativação/transferência e cardinalidade; gestor não ganha edição de doutor sem decisão explícita.
- [x] 2.4 Pacientes: detalhes, edição, status, atribuição, validações, filtros, estados de consulta; definir exclusão/retensão clínica e manter escopo RLS.
- [x] 2.5 Medicamentos/consultas: CRUD autorizado, horários e estados, sem inferir dados clínicos; validar vínculo de doutor e paciente.
- [ ] 2.6 Família/cuidador: identidade, convite, consentimento, revogação e escopo explícito; novos contratos e migrations aprovados.
- [ ] 2.7 Idoso: acesso simples, próximos medicamentos, tomada, consultas, responsável, acessibilidade; depende de identidade e vínculos.
- [ ] 2.8 SOS/notificações: contatos e alertas reais, estados e entrega, sem promessa de emergência; localização somente se aprovada.
- [ ] 2.9 Integração: regressões por persona, RLS, desktop/mobile, acessibilidade, segurança e requisitos pré-produção.
## Pendências técnicas
DoctorPanel ignora error; métricas ESF podem exibir zero após falha; Admin mapeia apenas primeiro vínculo de doutor; histórico não é auditoria; status ESF não tem controle no formulário de edição; não ampliar permissões nem apagar dados para corrigir. Revisão estática, sem novo teste funcional ou alteração de schema nesta etapa. Checklist deve acompanhar cada resposta de desenvolvimento.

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

### Encerramento 2.5 e início 2.6
Deploy 47715881354 aprovado. Responsável dispensou homologação manual (21 itens), assumida para continuidade, não executada nem contabilizada. 66 verificações técnicas aprovadas. REST autenticado, UPDATE concorrente, vínculo concorrente do doutor indicado e revisão pré-produção permanecem ressalvas não verificadas. Encerramento administrativo, não autorização de produção. 2.6.1 iniciada com propostas em PHASE_2_6_PLAN.md, aguardando aprovação explícita das regras de acesso. Sem alteração funcional ou de banco.

### 2.7 — Identidade e associação de paciente
Deploy 2.6 47718572476 aprovado; implementação demonstrativa encerrada para continuidade, homologação manual pendente. Migration 20261206235132 adiciona role elderly e associação privada 1:1 paciente/perfil, RPC service_role cria perfil e vínculo atomicamente após validar admin ativo, paciente e ESF ativos. Edge cadastro elderly somente admin, legado doctor-only. Nome do perfil vem do paciente. Decisão de implementação: uma conta por paciente, sem autoinscrição ou transferência de vínculo. Sem acesso clínico ou interface nesta rodada; cadastro via UI e testes positivos pendentes. Dados fictícios apenas.
