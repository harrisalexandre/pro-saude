# Fase 1.7 — Validação geral (06/12/2026)
Status: homologação manual, HTTP negativo autenticado e anônimo, regressões SQL, simulações e concorrência isolada aprovadas; encerramento com ressalvas proposto, integração completa pendente.
## Evidências
- 22 policies públicas, seis tabelas com RLS e grants restritos.
- Regressão SQL com rollback: seis personas, duas ESFs, 18 verificações de contagem de pacientes/medicamentos/consultas, isolamento entre ESFs, reatribuição, bloqueio de exclusão por gestor, revogação do doutor anterior e acesso do novo doutor.
- CI run 47677826502 e Pages 47677826398 aprovados; audit no limiar high, lockfile versionado.
- Edge Functions v6/v5 e JWT conferidos na fase 1.6; simulação anterior v4 não equivale a HTTP atual.
- Performance Advisor: quatro FKs sem índice e três índices sem uso; não alterar sem evidência de carga.
## Matriz de achados
SEG-001/009/015: implementação fase 1.3; rollback HTTP pendente.
SEG-002/003/004/005/008: implementação fase 1.4 e regressão SQL aprovada.
SEG-010/011/012: implementação fase 1.5; HTTP pendente.
SEG-006: parcial, senha vazada desabilitada e painel final não confirmado.
SEG-007: contador administrativo implementado e SQL aprovado; HTTP/concorrência pendentes.
SEG-013: CI aprovado.
SEG-014: relatório e roteiro publicados; definição original do achado não localizada na busca do repositório; não declarar resolução integral.
## Roteiro manual obrigatório (somente dados fictícios)
1. Login/logout e recuperação de senha por conta de teste; verificar redirects e entrega de e-mail.
2. Admin: cadastrar ESF e doutor com senha válida; rejeitar senha de sete caracteres; validar vínculo e ausência de registros parciais.
3. Gestores A/B: listar apenas própria ESF, cadastrar doutor próprio, negar cadastro externo por HTTP; reatribuir paciente A1 para A2.
4. Doutores A1/A2/B1: verificar listas e detalhes antes/depois da reatribuição; negar acesso externo e exclusão de paciente.
5. API: anônimo e token inválido negados; testar limite 429 em ambiente isolado, falha induzida de rollback e concorrência sem afetar usuários reais.
6. UI: loading, erro e vazio distintos; testar desktop e mobile.
7. Antes de dados reais: revisar Auth, SMTP, MFA, proteção de senhas vazadas, backup/restauração, auditoria de acesso, LGPD e resposta a incidentes.
## Fila funcional
CRUD pacientes/equipe, medicamentos, consultas, família/cuidador, experiência idoso, SOS, notificações e governança. Não confundir com conclusão da auditoria.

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
