# Por Perto — Regras de Negócio

Somente regras confirmadas entram aqui. Hipóteses ficam fora até decisão explícita.

## Experiência

1. A pessoa idosa recebe experiência mais simples que a central.
2. Família/cuidador configura e acompanha; pessoa idosa executa ações essenciais.
3. A ação principal deve ser evidente.
4. SOS deve ser fácil de encontrar.
5. Texto grande, contraste, foco e áreas de toque amplas são requisitos.

## Papéis

1. `admin` administra a rede.
2. `esf` representa a gestão de uma ESF.
3. `doctor` representa doutor vinculado a uma ESF.
4. ESF possui membros em `esf_members`.
5. `manager` é o vínculo responsável pela ESF.
6. `doctor` é o vínculo profissional.
7. Papel persistido/backend é fonte de autorização.

## ESF

1. Nome é obrigatório.
2. Código é único quando informado.
3. Apenas admin cadastra ESF.
4. Criar ESF + acesso resulta em Auth + profile + ESF + vínculo manager.
5. Falha parcial deve disparar tentativa de rollback.

## Doutor

1. Nome, e-mail e senha são obrigatórios no fluxo de acesso.
2. Profile usa role `doctor`.
3. Doutor deve estar vinculado a ESF.
4. Admin pode criar doutor.
5. Gestor ESF pode criar doutor somente para sua ESF.
6. Frontend não cria Auth administrativo diretamente.

## Paciente

1. Paciente pertence a uma ESF.
2. Pode possuir doutor responsável.
3. Possui dados cadastrais e contato.
4. Possui estado ativo/inativo.
5. Medicamentos e consultas pertencem ao paciente.
6. Dados obedecem ao escopo de acesso do backend.

## Medicamentos

1. Pertencem a paciente.
2. Podem conter nome, dose, forma, instruções e horários.
3. `schedules` é JSONB.
4. Sistema não altera dose/frequência por inferência.
5. Lembrete não é prescrição.

## Consultas

1. Pertencem a paciente.
2. Podem possuir doutor.
3. Possuem data/hora.
4. Podem possuir especialidade, local e observações.
5. Estados aceitos pelo schema: `scheduled`, `confirmed`, `completed`, `cancelled`.

## SOS

SOS é alerta/comunicação. Até existir backend real, não prometer chamada automática, localização real ou atendimento de emergência.

## Segurança

1. UI não é autorização.
2. RLS/backend é barreira definitiva.
3. Dados sensíveis não devem aparecer em logs desnecessários.
4. `service_role` nunca vai para o frontend.
5. Login não deve revelar se um e-mail existe.
6. Lockout local é complementar, não segurança definitiva.

### 2.3 — Regras aprovadas e início
Usuário aprovou avanço com ressalvas técnicas 2.2 e regras: ESF inativa bloqueia novas operações, preserva registros; reativação não reativa contas individuais; doutor inativo perde acesso, preserva histórico; transferência exige resolução prévia de pacientes; sem exclusão permanente ESF/doutor; vínculo profissional único por enquanto; gestor edita somente nome/telefone de doutor da própria ESF, sem status/transferência/papel. Implementação dessas regras de autorização ainda pendente. 2.3.1 frontend: métricas ESF, filtro status, busca código/telefone, detalhes e contagem de vínculos, edição cadastral sem alterar status. Sem migration ou alteração de dados. Build e homologação pendentes. Ressalvas 2.2: concorrência, autoria serviço, retenção definitiva antes de dados reais; sem exclusão automática durante homologação.

### 2.4.2 — Validação cadastral
Regras 2.4 aprovadas pelo responsável: desativação em vez de exclusão, histórico preservado, admin/gestor editam no escopo, doutor somente leitura cadastral, transferência entre ESFs apenas admin. Migration 20261206201903 aplicada e versionada: nome, CPF opcional normalizado/único e nascimento. Frontend valida os mesmos campos e telefone (10–15 dígitos, pontuação usual); telefone ainda sem validação backend. Teste SQL bloqueado pela ferramenta; build e regressão pendentes. Status, exclusão e permissões ainda não alterados.

### 2.5.1 — Permissões clínicas aprovadas e implementação inicial
Responsável aprovou matriz: admin/gestor leitura medicamentos, doutor responsável cadastro/edição/desativação; todos no escopo agendam/reagendam/confirmam/cancelam consultas, somente doutor responsável registra realização; sem exclusão permanente via cliente. Migration 20261206204641 aplicada: RLS medicamentos, autoria INSERT, identidade imutável UPDATE, bloqueio DELETE ambos, guard status completed. SQL rollback 8 verificações aprovadas gestor/doutor. Pendentes: regressão admin e isolamento, validação doctor_id consulta, transições e concorrência de autorização, interface, horários. Guard também restringe reversão de completed ao doutor; não impede demais edições de consulta concluída. Sem dados permanentes criados.

### 2.6 — Regras aprovadas e fundação
Responsável aprovou papel caregiver, vínculo múltiplo por paciente, convite por admin/gestor no escopo, autorização documentada, aceite verificado, revogação individual, leitura mínima sem CPF/notas e sem edição clínica. Migration 20261206233030 amplia check profiles.role e cria private.caregiver_links com estados pending/active/revoked, timestamps, FKs restrict, índice único parcial para vínculo aberto, RLS sem policies e nenhum grant cliente/service_role. Verificação de catálogo: RLS ativa, grants negados aos três papéis, zero vínculos e zero cuidadores. Advisor novo INFO intencional RLS sem policy; WARN senha vazada preexistente. Nenhuma conta criada, nenhum acesso clínico ampliado. Ainda faltam validação de papel no vínculo, transições, prova de consentimento, convite, APIs restritas, interface e regressão DML. Timestamps não constituem prova de consentimento. Não habilitar cadastro até implementar fluxo completo.
