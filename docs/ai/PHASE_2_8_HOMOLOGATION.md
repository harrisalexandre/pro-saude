# Homologação 2.8 — SOS e notificações

Todos os cenários abaixo estão pendentes de execução funcional com dados fictícios. Build anterior 47722831059 aprovado; 21 verificações de catálogo aprovadas. Build desta revisão pendente.

| ID | Cenário | Resultado esperado |
|---|---|---|
| S01 | Idoso com cuidador ativo solicita ajuda | Pedido pendente registrado |
| S02 | Idoso sem cuidador autorizado | Criação rejeitada |
| S03 | Cliques concorrentes | Somente um pedido aberto |
| S04 | Cuidador vinculado consulta | Pedido próprio do vínculo disponível |
| S05 | Cuidador alheio ou revogado | Consulta e alteração negadas |
| S06 | Confirmação explícita | Estado acknowledged e autoria |
| S07 | Encerramento após confirmação | Estado resolved e histórico |
| S08 | Transição inválida ou concorrente | Rejeição sem corrupção |
| S09 | Idoso atualiza situação | Estado atualizado |
| N01 | Central consulta eventos elegíveis | Registros próprios sem duplicação |
| N02 | Marcação de leitura própria/alheia | Somente própria permitida |
| N03 | Dose vencida hoje não confirmada | Lembrete gerado sob demanda |
| N04 | Consulta futura em 24h | Lembrete gerado sob demanda |
| N05 | Falha de rede | Erro distinto de vazio |
| N06 | Troca de conta, teclado e zoom | Sem dados de sessão anterior; navegação acessível |

Limites: sem push, cron, garantia de atendimento ou captura de todos os estados intermediários. Histórico genérico pode permanecer após revogação. Não utilizar dados reais. Não declarar testes pendentes aprovados.
