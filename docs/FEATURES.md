# Por Perto — Features

Memória funcional cumulativa do produto.

- `docs/ai/CURRENT_STATE.md` = estado atual, foco e fila.
- `docs/FEATURES.md` = catálogo funcional.
- `docs/DAILY_WORK.md` = diário operacional.
- Não registrar cada ajuste trivial de CSS/build.

## Status
- `✅` Implementado
- `🟡` Em refinamento/validação
- `⏳` Previsto
- `🚫` Desabilitado/fora do escopo atual

## Entrada e autenticação
- `✅` Landing pública.
- `✅` CTA para área autenticada.
- `✅` Login Supabase.
- `✅` Sessão persistente.
- `✅` Perfil após autenticação.
- `✅` Normalização de e-mail.
- `✅` Mensagem genérica de credenciais inválidas.
- `🟡` Lockout local como camada complementar.
- `✅` Recuperação de senha homologada manualmente (9 cenários).
- `⏳` Rate limiting/CAPTCHA.

## Administração
- `✅` Painel Admin.
- `✅` Listagem de ESFs, doutores e pacientes.
- `✅` Criação de ESF + acesso.
- `🟡` CRUD administrativo completo.

## ESF
- `✅` Área da ESF.
- `✅` ESF vinculada ao gestor.
- `✅` Listagem de doutores e pacientes.
- `✅` Criação de doutor na própria ESF.
- `✅` Criação de paciente.
- `🟡` CRUD completo.

## Doutor
- `✅` Área do doutor.
- `✅` Lista de pacientes vinculados.
- `⏳` Gestão operacional completa.

## Pacientes
- `✅` Modelo de dados.
- `✅` Cadastro e edição por admin/gestor homologados; reatribuição validada.
- `⏳` CRUD completo.
- `⏳` Experiência real da pessoa idosa.

## Medicamentos
- `✅` Modelo de dados.
- `⏳` CRUD.
- `⏳` Registro de tomada.
- `⏳` Lembretes sincronizados.
- `⏳` Histórico.

## Consultas
- `✅` Modelo de dados.
- `⏳` CRUD.
- `⏳` Confirmação.
- `⏳` Histórico.

## SOS
- `🟡` Conceito/UX definidos.
- `⏳` Contatos reais.
- `⏳` Alertas sincronizados.
- `⏳` Comunicação real.
- `⏳` Localização, se aprovada.

## Infraestrutura
- `✅` Supabase Auth.
- `✅` PostgreSQL.
- `✅` RLS nas tabelas públicas atuais.
- `✅` Edge Functions administrativas.
- `🟡` Auditoria de policies.
- `⏳` Push.
- `⏳` WhatsApp.
- `⏳` Governança/LGPD.
- `⏳` Offline/PWA robusto.

## Manutenção

1. Atualizar `CURRENT_STATE.md` quando o estado mudar.
2. Atualizar este catálogo quando uma funcionalidade relevante mudar de estado.
3. Registrar trabalho relevante em `DAILY_WORK.md`.
4. Registrar decisões duradouras em `DECISIONS.md`.
5. Não usar este arquivo como changelog de correções triviais.

- 30/11/2026: painel admin reorganizado com navegação, dashboard derivado de registros existentes, pesquisa, equipe e tema local por usuário. Histórico limitado a cadastros existentes; auditoria completa, edição de perfil, notificações e testes build/E2E pendentes. Sem mudanças de schema ou RLS.

- 06/12/2026: cadastro de doutor pelo admin restaurado e homologado; edição ESF disponível; painel doutor permanece somente leitura; rate limit administrativo implementado. Auditoria Fase 1 encerrada com ressalvas.

### 2.3 — Regras aprovadas e início
Usuário aprovou avanço com ressalvas técnicas 2.2 e regras: ESF inativa bloqueia novas operações, preserva registros; reativação não reativa contas individuais; doutor inativo perde acesso, preserva histórico; transferência exige resolução prévia de pacientes; sem exclusão permanente ESF/doutor; vínculo profissional único por enquanto; gestor edita somente nome/telefone de doutor da própria ESF, sem status/transferência/papel. Implementação dessas regras de autorização ainda pendente. 2.3.1 frontend: métricas ESF, filtro status, busca código/telefone, detalhes e contagem de vínculos, edição cadastral sem alterar status. Sem migration ou alteração de dados. Build e homologação pendentes. Ressalvas 2.2: concorrência, autoria serviço, retenção definitiva antes de dados reais; sem exclusão automática durante homologação.

### 2.3.1 — Status ESF
Migrations 20261206191626 e 20261206191807 aplicadas e versionadas. Helpers verificam ESF ativa para gestor/doutor e atribuição de paciente; admin preserva leitura. Guard protege status e campos administrativos contra gestor; DELETE ESF revogado de authenticated. Policies de escrita de medicamentos/consultas exigem ESF ativa inclusive admin. UI admin confirma desativação/reativação e verifica retorno. SQL rollback: 9/9 regressão inicial e 7/7 autorização clínica, isolamento A/B e reativação. Sem alteração permanente de cadastros. Build e homologação manual pendentes. Ainda revisar concorrência, vínculos diretos e exclusão de pacientes na etapa de integração; não declarar proteção universal. Ressalvas 2.2 mantidas.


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


### 2.8.1–2.8.2 — Fundação SOS
Responsável aprovou fechamento administrativo 2.7 e transferência dos 13 testes manuais pendentes para 2.9; deploy 47722036502 aprovado. Migration 20261207002550 aplicada: tabela privada sos_requests com RLS, estados pending/acknowledged/resolved, restrições de consistência e índice único parcial por paciente aberto. RPC elderly_request_sos deriva paciente de auth.uid, exige perfil/paciente/ESF ativos e cuidador autorizado ativo para nova solicitação, serializa criação por paciente e reutiliza solicitação aberta. Seis verificações técnicas aprovadas; advisor INFO esperado sem policy e WARN preexistente senha vazada. Sem interface, entrega, confirmação ou encerramento ainda. Testes positivos e concorrência pendentes. Dados fictícios apenas; SOS não substitui serviços de emergência.


### 2.8.3–2.8.4 — Interface SOS e recebimento
Migration 20261207002653 aplicada, RPCs elderly_open_sos e caregiver_open_sos com escopo auth.uid e vínculos ativos autorizados. Seis verificações negativas/grants aprovadas. SOSPanel integrado aos painéis, confirmação explícita, bloqueio de duplicidade, atualização a cada 10s em aba visível, aviso de ausência de garantia de atendimento e SAMU 192. Recebimento significa disponibilidade na lista, não confirmação humana. Sem push, confirmação ou encerramento ainda. Testes positivos e build pendentes. Dados fictícios apenas.


### 2.8.5–2.8.6 — Ciclo SOS e base de notificações
Deploy 47722504664 aprovado. Migration 20261207002815 aplicada: caregiver_change_sos valida vínculo ativo e transições pending→acknowledged→resolved com locks, autoria e horários servidor; caregiver_sos_history retorna até 100 encerrados autorizados. SOSPanel integra ações explícitas e histórico. Tabela privada notifications com RLS, destinatário, tipo, chave de evento única por destinatário e leitura. Ainda sem geração, entrega ou central de notificações. Sete verificações técnicas aprovadas; testes positivos, concorrência, advisor e novo build pendentes. Dados fictícios apenas.


### 2.8.7–2.8.8 — Central e lembretes internos
Deploy 47722648518 aprovado. Migration 20261207002949 aplicada: my_notifications sincroniza eventos próprios autorizados e retorna até 100 registros genéricos; read_notification restringe leitura ao destinatário ativo. SOS pendente para cuidador autorizado e estados confirmado/encerrado para idoso; lembretes do idoso para doses de hoje já disponíveis para confirmação e consultas próximas 24h. Geração sob demanda, não cron/push; eventos intermediários podem não ser capturados, registros históricos genéricos permanecem após mudança de vínculo. Central integrada aos dois painéis com contagem, leitura e polling 30s. Cinco verificações técnicas aprovadas; positivos, advisor e build pendentes. Dados fictícios apenas.


## Inventário demonstrativo vigente — Fase 2.9
Implementados, com homologação pendente: gestão administrativa e ESF, pacientes, medicamentos pelo doutor responsável, consultas no escopo, vínculos de cuidadores, área do idoso com confirmação de tomada, SOS interno e notificações sob demanda. Este inventário atualiza os estados históricos acima; não implica aprovação funcional nem produção.


### Ampliação do painel cuidador
Navegação acompanhamento, notificações, perfil somente leitura e configurações com tema local e rede autorizada. RPC caregiver_patient_snapshot valida caregiver_can_read e retorna doses diárias, rede ativa e últimos dez SOS. Migration 20261207131504 aplicada; anon negado, authenticated permitido e ausência de identidade rejeitada. Build e homologação pendentes.


### Perfil e configurações de gestores e doutores
Shell compartilhado inclui navegação para área de trabalho, perfil somente leitura e aparência claro/escuro persistida por conta no dispositivo. Conteúdo clínico existente permanece montado ao navegar. Sem mudanças de banco, Auth ou permissões. Deploy e validação visual pendentes.


### Forma farmacêutica no cadastro clínico
Seletor de formas comuns e opção Outra com texto livre, preservando valores legados na edição. Campo permanece opcional conforme contrato existente; sem mudanças de banco ou permissões. Validação visual pendente.
