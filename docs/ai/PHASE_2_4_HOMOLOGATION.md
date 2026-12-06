# Homologação 2.4 — pacientes
Usar exclusivamente contas e registros de teste. Não excluir registros reais. Restaurar status e vínculos originais ao terminar.

## Administrador
- [ ] Cadastro válido e campos opcionais
- [ ] Nome vazio, nascimento futuro, CPF inválido e telefone inválido rejeitados
- [ ] CPF duplicado rejeitado
- [ ] Busca e filtros de ESF, situação e responsável
- [ ] Detalhes e edição
- [ ] Desativação preserva vínculo e cadastro
- [ ] Reativação
- [ ] Transferência para ESF ativa com responsável compatível ou sem responsável
- [ ] Ausência de exclusão permanente

## Gestores A e B
- [ ] Cada gestor vê apenas sua ESF
- [ ] Cadastro e edição na própria ESF
- [ ] Busca, filtros e detalhes
- [ ] Redistribuição dentro da ESF
- [ ] Desativação e reativação
- [ ] Sem transferência entre ESFs ou exclusão

## Doutores A1, A2 e B1
- [ ] Apenas pacientes atribuídos
- [ ] Busca, filtros e detalhes somente leitura
- [ ] Pacientes inativos visíveis quando autorizados
- [ ] Redistribuição retira acesso anterior e concede ao novo responsável após recarregar
- [ ] Ausência de controles de escrita cadastral

## Pendências técnicas
Concorrência entre desativação e escrita clínica não validada; RLS usa snapshot de instrução e não garante serialização. Não declarar aprovação completa. Testes de CPF em PostgreSQL descartável aprovados; testes SQL de RLS no Supabase com rollback aprovados nos cenários registrados. Homologação manual não executada.

### Encerramento 2.4 e início 2.5
CI 47699223134 aprovado (12 cenários concorrentes com migration real em schema reduzido, sem RLS); deploy 47699223146 aprovado. Responsável dispensou 20 verificações manuais; não executadas nem contabilizadas. Encerramento administrativo 2.4 com ressalvas de escopo, não autoriza produção. 2.5.1 iniciada: App sem interface de medicamentos/consultas; regras existentes em BUSINESS_RULES. Definir permissões clínicas, horários, cancelamento e retenção antes de implementar novas regras. Sem mudanças funcionais.
