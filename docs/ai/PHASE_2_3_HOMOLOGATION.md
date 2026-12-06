# Homologação funcional — Etapa 2.3
## Evidências técnicas
41 verificações SQL aprovadas, com rollback; zero registros clínicos temporários restantes. Workflow Transfer concurrency 47696442255 concluído com sucesso: três cenários de FK/índice único em PostgreSQL 15 isolado. Deploy 47696442300 aprovado. O teste concorrente não reproduz RLS, triggers ou corrida com desativação da ESF. Performance Advisor sem advertências, seis índices sem uso preservados. Security Advisor anterior: senha vazada desativada e tabela privada de rate limit sem política intencional.
## Roteiro manual
Usar exclusivamente contas e unidades HOMOL-A/B e pacientes fictícios. Anotar aprovado/falhou/não aplicável. Restaurar estados e vínculos originais ao final. Não excluir registros.
### A — Administrador
1. Abrir ESFs e conferir busca.
2. Filtrar unidades ativas/inativas.
3. Abrir detalhes e conferir profissionais.
4. Editar telefone de unidade de teste.
5. Desativar ESF A.
6. Conferir status e histórico.
7. Reativar ESF A.
8. Abrir doutores e filtrar por unidade.
9. Filtrar doutores por status.
10. Editar nome/telefone de doutor de teste.
11. Desativar doutor com paciente.
12. Conferir paciente preservado e alerta de responsável inativo.
13. Filtrar pacientes com doutor inativo.
14. Redistribuir para doutor ativo da mesma ESF.
15. Conferir ausência de doutores inativos como novas opções.
16. Tentar transferir doutor com pacientes: bloqueado.
17. Transferir doutor sem pacientes para unidade ativa.
18. Conferir histórico com origem/destino e responsável.
19. Restaurar vínculo e status originais.
### B — Gestores
20. Gestor A vê somente seus doutores.
21. Editar telefone de doutor da própria unidade.
22. Não dispõe de ação de transferência/desativação.
23. Redistribuir paciente para doutor ativo da própria unidade.
24. Gestor B não vê pacientes/doutores de A.
25. Com ESF A inativa, gestor A não acessa dados da unidade; restaurar após teste.
### C — Doutores
26. Doutor desativado não acessa pacientes.
27. Doutor reativado recupera acesso permitido.
28. Doutor anterior perde acesso após redistribuição.
29. Novo doutor vê paciente redistribuído.
30. Doutor B não vê pacientes da ESF A.
## Encerramento
Aguardar resultados manuais; não avançar 2.4 antes de homologação ou decisão explícita. Corrida com desativação da unidade não coberta; pendências anteriores de Auth e auditoria permanecem.

### Encerramento 2.3 e início 2.4
Por decisão explícita do responsável, os 30 testes manuais 2.3 foram dispensados por falta de tempo; não executados nem contabilizados como evidência. Encerramento administrativo com 44 verificações técnicas aprovadas e ressalvas anteriores. 2.4 iniciada: revisão de App.jsx confirma cadastro/edição/status/atribuição existentes, exclusão admin existente, DoctorPanel somente leitura sem tratamento de erro/loading. Próximos passos: detalhes e filtros, estados de consulta, validação cadastral, regressão. Exclusão/retensão e efeitos do status paciente aguardam decisão explícita; não ampliar permissões. Não autoriza produção.
