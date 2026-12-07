# Roteiro de demonstração — Por Perto
Ambiente: https://harrisalexandre.github.io/pro-saude/
Somente dados fictícios. Não usar CPF, telefone, prontuário ou senha reais. Não publicar credenciais no GitHub.
## Preparação (pendente de execução)
- [ ] Confirmar deploy verde e abrir site em janela privada.
- [ ] Preparar cinco contas de teste pelos fluxos autorizados; manter credenciais fora do repositório.
- [ ] Criar ESF DEMO, doutor DEMO, paciente DEMO e atribuição válida.
- [ ] Criar cuidador e idoso de teste; autorizar vínculo e aceitar convite.
- [ ] Doutor cadastra medicamento fictício, com horário de hoje já alcançado, e consulta fictícia nas próximas 24h. Não apresentar como recomendação médica.
- [ ] Verificar relógio/fuso do dispositivo (Brasília), internet e sessões separadas.
## Sequência sugerida (10–15 minutos)
| Papel | Ação | Resultado esperado |
|---|---|---|
| Admin | Mostrar ESF, contas e paciente | Cadastros e atribuição |
| ESF | Mostrar pacientes da unidade e agenda | Escopo da unidade |
| Doutor | Mostrar medicamento e consulta | Prescrição fictícia e agendamento |
| Cuidador | Aceitar convite autorizado e consultar paciente | Vínculo e leitura |
| Idoso | Consultar horários, confirmar tomada fictícia e solicitar SOS | Registro e pedido pendente |
| Cuidador | Atualizar SOS, confirmar e encerrar | Histórico |
| Idoso | Atualizar notificações e marcar como lida | Central interna |
## Contingência
Se falhar, atualizar, verificar sessão e conexão; não afirmar sucesso sem resposta do servidor. Se necessário, mostrar telas previamente preparadas com dados fictícios e identificar como exemplo. SOS não chama emergência nem garante atendimento; notificações sob demanda, sem push.
## Encerramento
Sair de todas as sessões; desativar contas de teste quando autorizado; não apagar histórico indiscriminadamente. Registrar resultados reais e pendências. Este roteiro não foi executado e não certifica produção.
